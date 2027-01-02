import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:himtika_mobile_information/features/auth/data/models/user_model.dart';
import '../models/user_portfolio_model.dart';

abstract class ProfileRemoteDatasource {
  String? get currentAuthUserId;
  Future<UserModel> getCurrentUserProfile();
  Future<bool> isUsernameTaken(String username, {required String excludeUserId});
  Future<UserModel> updateUserProfile({
    required String userId,
    required String fullName,
    required String username,
    String? bio,
    required List<String> interests,
    String? profileUrl,
  });
  Future<List<UserPortfolioModel>> getPortfoliosByUser(
    String userId, {
    required String currentUserId,
    String? fallbackAuthorName,
    String? fallbackAuthorUsername,
    String? fallbackAuthorAvatarUrl,
  });
  Future<UserPortfolioModel?> getPortfolioById(
    String portfolioId, {
    String? currentUserId,
  });
  Future<UserPortfolioModel> createPortfolio({
    required String userId,
    required String title,
    required String description,
    required List<String> imageUrls,
  });
  Future<UserPortfolioModel> updatePortfolio({
    required String portfolioId,
    required String currentUserId,
    required String title,
    required String description,
    required List<String> imageUrls,
  });
  Future<void> deletePortfolio(String portfolioId);
  Future<void> likePortfolio({
    required String portfolioId,
    required String userId,
  });
  Future<void> unlikePortfolio({
    required String portfolioId,
    required String userId,
  });
  Future<String> uploadProfileAsset(File file, {required String folder});
  Future<void> deleteStorageAssetIfOwned(String imageUrl);
}

class ProfileRemoteDatasourceImpl implements ProfileRemoteDatasource {
  static const String bucketName = 'profile-assets';
  static const String _publicBucketSegment =
      '/storage/v1/object/public/$bucketName/';

  static const String _portfolioWithAuthorSelect =
      'id, user_id, title, description, image_urls, created_at, updated_at, '
      'users(full_name, username, profile_url), '
      'user_portfolio_likes(user_id)';

  static const String _portfolioListSelect =
      'id, user_id, title, description, image_urls, created_at, updated_at, '
      'user_portfolio_likes(user_id)';

  static const String _userProfileColumns =
      'id, auth_id, username, full_name, email, phone_number, date_of_birth, '
      'profile_url, bio, interests, npm, nomor_mahasiswa, is_email_verified, '
      'is_from_unsika, created_at, verified_at';

  final SupabaseClient client;
  int _uploadSeq = 0;

  ProfileRemoteDatasourceImpl({required this.client});

  @override
  String? get currentAuthUserId => client.auth.currentUser?.id;

  @override
  Future<UserModel> getCurrentUserProfile() async {
    final authUser = client.auth.currentUser;
    if (authUser == null) {
      throw Exception('Sesi login tidak ditemukan. Silakan login ulang.');
    }

    final row = await client
        .from('users')
        .select(_userProfileColumns)
        .eq('auth_id', authUser.id)
        .maybeSingle();

    if (row == null) {
      throw Exception('Data profil pengguna tidak ditemukan.');
    }
    return UserModel.fromMap(Map<String, dynamic>.from(row));
  }

  @override
  Future<bool> isUsernameTaken(
    String username, {
    required String excludeUserId,
  }) async {
    final escaped = username
        .trim()
        .replaceAll(r'\', r'\\')
        .replaceAll('%', r'\%')
        .replaceAll('_', r'\_');
    final rows = await client
        .from('users')
        .select('id')
        .ilike('username', escaped)
        .neq('id', excludeUserId)
        .limit(1);
    return (rows as List).isNotEmpty;
  }

  @override
  Future<UserModel> updateUserProfile({
    required String userId,
    required String fullName,
    required String username,
    String? bio,
    required List<String> interests,
    String? profileUrl,
  }) async {
    final payload = <String, dynamic>{
      'full_name': fullName.trim(),
      'username': username.trim(),
      'bio': (bio == null || bio.trim().isEmpty) ? null : bio.trim(),
      'interests': interests
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toSet()
          .toList(),
    };
    if (profileUrl != null) {
      payload['profile_url'] = profileUrl;
    }

    final updated = await client
        .from('users')
        .update(payload)
        .eq('id', userId)
        .select(_userProfileColumns)
        .single();

    return UserModel.fromMap(Map<String, dynamic>.from(updated));
  }

  @override
  Future<List<UserPortfolioModel>> getPortfoliosByUser(
    String userId, {
    required String currentUserId,
    String? fallbackAuthorName,
    String? fallbackAuthorUsername,
    String? fallbackAuthorAvatarUrl,
  }) async {
    final response = await client
        .from('user_portfolios')
        .select(_portfolioListSelect)
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    final list = List<Map<String, dynamic>>.from(response);
    return list
        .map(
          (row) => UserPortfolioModel.fromMap(
            row,
            currentUserId: currentUserId,
            fallbackAuthorName: fallbackAuthorName,
            fallbackAuthorUsername: fallbackAuthorUsername,
            fallbackAuthorAvatarUrl: fallbackAuthorAvatarUrl,
          ),
        )
        .toList();
  }

  @override
  Future<UserPortfolioModel?> getPortfolioById(
    String portfolioId, {
    String? currentUserId,
  }) async {
    final row = await client
        .from('user_portfolios')
        .select(_portfolioWithAuthorSelect)
        .eq('id', portfolioId)
        .maybeSingle();

    if (row == null) return null;
    return UserPortfolioModel.fromMap(
      Map<String, dynamic>.from(row),
      currentUserId: currentUserId,
    );
  }

  @override
  Future<UserPortfolioModel> createPortfolio({
    required String userId,
    required String title,
    required String description,
    required List<String> imageUrls,
  }) async {
    final inserted = await client
        .from('user_portfolios')
        .insert({
          'user_id': userId,
          'title': title.trim(),
          'description': description.trim(),
          'image_urls': imageUrls,
        })
        .select(_portfolioWithAuthorSelect)
        .single();

    return UserPortfolioModel.fromMap(
      Map<String, dynamic>.from(inserted),
      currentUserId: userId,
    );
  }

  @override
  Future<UserPortfolioModel> updatePortfolio({
    required String portfolioId,
    required String currentUserId,
    required String title,
    required String description,
    required List<String> imageUrls,
  }) async {
    final updated = await client
        .from('user_portfolios')
        .update({
          'title': title.trim(),
          'description': description.trim(),
          'image_urls': imageUrls,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', portfolioId)
        .select(_portfolioWithAuthorSelect)
        .single();

    return UserPortfolioModel.fromMap(
      Map<String, dynamic>.from(updated),
      currentUserId: currentUserId,
    );
  }

  @override
  Future<void> deletePortfolio(String portfolioId) async {
    await client.from('user_portfolios').delete().eq('id', portfolioId);
  }

  @override
  Future<void> likePortfolio({
    required String portfolioId,
    required String userId,
  }) async {
    await client.from('user_portfolio_likes').upsert(
      {
        'portfolio_id': portfolioId,
        'user_id': userId,
      },
      onConflict: 'portfolio_id,user_id',
      ignoreDuplicates: true,
    );
  }

  @override
  Future<void> unlikePortfolio({
    required String portfolioId,
    required String userId,
  }) async {
    await client
        .from('user_portfolio_likes')
        .delete()
        .eq('portfolio_id', portfolioId)
        .eq('user_id', userId);
  }

  @override
  Future<String> uploadProfileAsset(File file, {required String folder}) async {
    final rawName = file.path.split(RegExp(r'[/\\]')).last;
    final baseClean = rawName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');

    Uint8List bytes;
    String contentType = _detectContentType(baseClean);
    String finalName = baseClean;

    try {
      final compressed = await FlutterImageCompress.compressWithFile(
        file.absolute.path,
        minWidth: 1280,
        minHeight: 1280,
        quality: 82,
        format: CompressFormat.jpeg,
      );
      if (compressed != null && compressed.isNotEmpty) {
        bytes = compressed;
        contentType = 'image/jpeg';
        final stem = baseClean.contains('.')
            ? baseClean.substring(0, baseClean.lastIndexOf('.'))
            : baseClean;
        finalName = '$stem.jpg';
      } else {
        bytes = await file.readAsBytes();
      }
    } catch (_) {
      bytes = await file.readAsBytes();
    }

    final filePath =
        '$folder/${DateTime.now().microsecondsSinceEpoch}_${++_uploadSeq}_$finalName';

    await client.storage.from(bucketName).uploadBinary(
          filePath,
          bytes,
          fileOptions: FileOptions(
            upsert: true,
            contentType: contentType,
          ),
        );

    return client.storage.from(bucketName).getPublicUrl(filePath);
  }

  @override
  Future<void> deleteStorageAssetIfOwned(String imageUrl) async {
    final parsedPath = Uri.tryParse(imageUrl)?.path ?? imageUrl;
    final idx = parsedPath.indexOf(_publicBucketSegment);
    if (idx == -1) return;

    final storagePath =
        Uri.decodeFull(parsedPath.substring(idx + _publicBucketSegment.length));
    if (storagePath.isEmpty) return;

    try {
      await client.storage.from(bucketName).remove([storagePath]);
    } catch (_) {
      // Best-effort cleanup
    }
  }

  String _detectContentType(String filename) {
    final lower = filename.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    if (lower.endsWith('.gif')) return 'image/gif';
    return 'image/jpeg';
  }
}
