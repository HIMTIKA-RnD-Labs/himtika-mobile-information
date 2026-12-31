import 'dart:io';
import 'package:himtika_mobile_information/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:himtika_mobile_information/features/auth/domain/entities/user.dart';
import 'package:himtika_mobile_information/features/auth/domain/repositories/auth_repository.dart';
import '../../domain/entities/user_portfolio.dart';
import '../../domain/entities/user_profile_data.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_remote_datasource.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  static const int maxPortfolioImages = 5;
  static const Duration _cacheTtl = Duration(seconds: 60);

  final ProfileRemoteDatasource remoteDatasource;
  final AuthRepository? authRepository;

  User? _cachedUser;
  List<UserPortfolio>? _cachedPortfolios;
  DateTime? _cachedAt;
  Future<UserProfileData>? _inFlightProfile;

  ProfileRepositoryImpl({
    required this.remoteDatasource,
    this.authRepository,
  });

  void _invalidateAuthCache() {
    final repo = authRepository;
    if (repo is AuthRepositoryImpl) {
      repo.invalidateUserCache();
    }
  }

  void _clearLocalCache() {
    _cachedUser = null;
    _cachedPortfolios = null;
    _cachedAt = null;
  }

  void _syncCacheWithActiveSession() {
    final activeAuthId = remoteDatasource.currentAuthUserId;
    if (activeAuthId == null ||
        (_cachedUser != null && _cachedUser!.authId != activeAuthId)) {
      _clearLocalCache();
    }
  }

  Future<User> _resolveCurrentUser({bool forceRemote = false}) async {
    _syncCacheWithActiveSession();
    final activeAuthId = remoteDatasource.currentAuthUserId;
    if (activeAuthId == null) {
      throw Exception('Sesi login tidak ditemukan. Silakan login ulang.');
    }

    if (!forceRemote && _cachedUser != null) {
      return _cachedUser!;
    }
    if (!forceRemote && authRepository != null) {
      try {
        final authCached = await authRepository!.getCurrentUser();
        if (authCached != null && authCached.authId == activeAuthId) {
          _cachedUser = authCached;
          return authCached;
        }
      } catch (_) {
        // Lanjut ambil langsung dari remoteDatasource
      }
    }
    final fresh = await remoteDatasource.getCurrentUserProfile();
    _cachedUser = fresh;
    return fresh;
  }

  @override
  Future<UserProfileData> getMyProfile({bool forceRefresh = false}) async {
    _syncCacheWithActiveSession();
    final activeAuthId = remoteDatasource.currentAuthUserId;
    if (activeAuthId == null) {
      throw Exception('Sesi login tidak ditemukan. Silakan login ulang.');
    }

    final now = DateTime.now();
    if (!forceRefresh &&
        _cachedUser != null &&
        _cachedUser!.authId == activeAuthId &&
        _cachedPortfolios != null &&
        _cachedAt != null &&
        now.difference(_cachedAt!) < _cacheTtl) {
      return UserProfileData(
        user: _cachedUser!,
        portfolios: List<UserPortfolio>.from(_cachedPortfolios!),
      );
    }

    if (!forceRefresh && _inFlightProfile != null) {
      return _inFlightProfile!;
    }

    final future = () async {
      final user = await _resolveCurrentUser(forceRemote: forceRefresh);
      final portfolios = await remoteDatasource.getPortfoliosByUser(
        user.id,
        currentUserId: user.id,
        fallbackAuthorName: user.fullName,
        fallbackAuthorUsername: user.username,
        fallbackAuthorAvatarUrl: user.profileUrl,
      );
      _cachedUser = user;
      _cachedPortfolios = List<UserPortfolio>.from(portfolios);
      _cachedAt = DateTime.now();
      return UserProfileData(user: user, portfolios: portfolios);
    }();

    _inFlightProfile = future;
    try {
      return await future;
    } finally {
      if (identical(_inFlightProfile, future)) {
        _inFlightProfile = null;
      }
    }
  }

  @override
  Future<User> updateMyProfile({
    required String fullName,
    required String username,
    String? bio,
    required List<String> interests,
    File? newAvatarFile,
  }) async {
    final current = await _resolveCurrentUser();
    final cleanedUsername = username.trim();

    if (cleanedUsername.toLowerCase() != current.username.toLowerCase()) {
      final taken = await remoteDatasource.isUsernameTaken(
        cleanedUsername,
        excludeUserId: current.id,
      );
      if (taken) {
        throw Exception('Username "@$cleanedUsername" sudah digunakan.');
      }
    }

    String? uploadedAvatarUrl;
    if (newAvatarFile != null) {
      uploadedAvatarUrl = await remoteDatasource.uploadProfileAsset(
        newAvatarFile,
        folder: 'avatars/${current.id}',
      );
    }

    try {
      final updated = await remoteDatasource.updateUserProfile(
        userId: current.id,
        fullName: fullName,
        username: cleanedUsername,
        bio: bio,
        interests: interests,
        profileUrl: uploadedAvatarUrl,
      );

      if (uploadedAvatarUrl != null &&
          current.profileUrl != null &&
          current.profileUrl!.isNotEmpty) {
        await remoteDatasource.deleteStorageAssetIfOwned(current.profileUrl!);
      }

      _cachedUser = updated;
      if (_cachedPortfolios != null) {
        _cachedPortfolios = _cachedPortfolios!
            .map((p) => p.copyWith(
                  authorName: updated.fullName,
                  authorUsername: updated.username,
                  authorAvatarUrl: updated.profileUrl,
                ))
            .toList();
      }
      _cachedAt = DateTime.now();
      _invalidateAuthCache();
      return updated;
    } catch (_) {
      if (uploadedAvatarUrl != null) {
        await remoteDatasource.deleteStorageAssetIfOwned(uploadedAvatarUrl);
      }
      rethrow;
    }
  }

  Future<List<String>> _uploadFilesParallel(
    List<File> files, {
    required String folder,
  }) async {
    if (files.isEmpty) return const [];
    final uploaded = <String>[];
    try {
      final results = await Future.wait(
        files.map((f) async {
          final url = await remoteDatasource.uploadProfileAsset(
            f,
            folder: folder,
          );
          uploaded.add(url);
          return url;
        }),
      );
      return results;
    } catch (_) {
      await Future.wait(
        uploaded.map((url) => remoteDatasource.deleteStorageAssetIfOwned(url)),
      );
      rethrow;
    }
  }

  @override
  Future<UserPortfolio> createPortfolio({
    required String title,
    required String description,
    required List<File> imageFiles,
  }) async {
    if (imageFiles.length > maxPortfolioImages) {
      throw Exception('Maksimal $maxPortfolioImages gambar per portfolio.');
    }

    final current = await _resolveCurrentUser();
    final uploadedUrls = await _uploadFilesParallel(
      imageFiles,
      folder: 'portfolios/${current.id}',
    );

    try {
      final created = await remoteDatasource.createPortfolio(
        userId: current.id,
        title: title,
        description: description,
        imageUrls: uploadedUrls,
      );
      if (_cachedPortfolios != null) {
        _cachedPortfolios = [created, ..._cachedPortfolios!];
        _cachedAt = DateTime.now();
      }
      return created;
    } catch (_) {
      await Future.wait(
        uploadedUrls
            .map((url) => remoteDatasource.deleteStorageAssetIfOwned(url)),
      );
      rethrow;
    }
  }

  @override
  Future<UserPortfolio> updatePortfolio({
    required UserPortfolio existing,
    required String title,
    required String description,
    required List<String> keptImageUrls,
    required List<File> newImageFiles,
  }) async {
    if (keptImageUrls.length + newImageFiles.length > maxPortfolioImages) {
      throw Exception('Maksimal $maxPortfolioImages gambar per portfolio.');
    }

    final current = await _resolveCurrentUser();
    final newlyUploaded = await _uploadFilesParallel(
      newImageFiles,
      folder: 'portfolios/${current.id}',
    );

    try {
      final finalImages = [...keptImageUrls, ...newlyUploaded];
      final updated = await remoteDatasource.updatePortfolio(
        portfolioId: existing.id,
        currentUserId: current.id,
        title: title,
        description: description,
        imageUrls: finalImages,
      );

      final removedUrls = existing.imageUrls
          .where((url) => !keptImageUrls.contains(url))
          .toList();
      if (removedUrls.isNotEmpty) {
        await Future.wait(
          removedUrls
              .map((url) => remoteDatasource.deleteStorageAssetIfOwned(url)),
        );
      }

      if (_cachedPortfolios != null) {
        _cachedPortfolios = _cachedPortfolios!
            .map((p) => p.id == updated.id ? updated : p)
            .toList();
        _cachedAt = DateTime.now();
      }
      return updated;
    } catch (_) {
      await Future.wait(
        newlyUploaded
            .map((url) => remoteDatasource.deleteStorageAssetIfOwned(url)),
      );
      rethrow;
    }
  }

  @override
  Future<void> deletePortfolio(UserPortfolio portfolio) async {
    await remoteDatasource.deletePortfolio(portfolio.id);
    if (_cachedPortfolios != null) {
      _cachedPortfolios =
          _cachedPortfolios!.where((p) => p.id != portfolio.id).toList();
      _cachedAt = DateTime.now();
    }
    if (portfolio.imageUrls.isNotEmpty) {
      await Future.wait(
        portfolio.imageUrls
            .map((url) => remoteDatasource.deleteStorageAssetIfOwned(url)),
      );
    }
  }

  @override
  Future<bool> togglePortfolioLike({
    required String portfolioId,
    required bool currentlyLiked,
  }) async {
    final current = await _resolveCurrentUser();
    final nextLiked = !currentlyLiked;
    if (currentlyLiked) {
      await remoteDatasource.unlikePortfolio(
        portfolioId: portfolioId,
        userId: current.id,
      );
    } else {
      await remoteDatasource.likePortfolio(
        portfolioId: portfolioId,
        userId: current.id,
      );
    }

    if (_cachedPortfolios != null) {
      _cachedPortfolios = _cachedPortfolios!.map((p) {
        if (p.id != portfolioId) return p;
        return p.copyWith(
          isLikedByMe: nextLiked,
          likeCount: (p.likeCount + (nextLiked ? 1 : -1)).clamp(0, 1 << 30),
        );
      }).toList();
    }
    return nextLiked;
  }

  @override
  Future<UserPortfolio?> getPortfolioById(String portfolioId) async {
    String? currentUserId;
    try {
      final current = await _resolveCurrentUser();
      currentUserId = current.id;
    } catch (_) {
      // Tetap bisa baca portfolio publik walau user belum tercache
    }
    return remoteDatasource.getPortfolioById(
      portfolioId,
      currentUserId: currentUserId,
    );
  }
}
