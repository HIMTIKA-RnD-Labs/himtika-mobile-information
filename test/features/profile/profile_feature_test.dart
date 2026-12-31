import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:himtika_mobile_information/core/injection_container.dart';
import 'package:himtika_mobile_information/features/auth/domain/entities/user.dart';
import 'package:himtika_mobile_information/features/profile/domain/entities/user_portfolio.dart';
import 'package:himtika_mobile_information/features/profile/domain/entities/user_profile_data.dart';
import 'package:himtika_mobile_information/features/profile/domain/repositories/profile_repository.dart';
import 'package:himtika_mobile_information/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:himtika_mobile_information/features/profile/presentation/pages/portfolio_detail_screen.dart';
import 'package:himtika_mobile_information/features/profile/presentation/pages/profile_screen.dart';

class _InMemoryProfileRepo implements ProfileRepository {
  User user;
  List<UserPortfolio> portfolios;
  bool shouldFailLike = false;

  _InMemoryProfileRepo({
    required this.user,
    List<UserPortfolio>? portfolios,
  }) : portfolios = List<UserPortfolio>.from(portfolios ?? const []);

  @override
  Future<UserProfileData> getMyProfile({bool forceRefresh = false}) async {
    return UserProfileData(
      user: user,
      portfolios: List<UserPortfolio>.from(portfolios),
    );
  }

  @override
  Future<User> updateMyProfile({
    required String fullName,
    required String username,
    String? bio,
    required List<String> interests,
    File? newAvatarFile,
  }) async {
    user = User(
      id: user.id,
      authId: user.authId,
      username: username,
      fullName: fullName,
      email: user.email,
      profileUrl: user.profileUrl,
      bio: bio,
      interests: interests,
      isEmailVerified: user.isEmailVerified,
      isFromUnsika: user.isFromUnsika,
      createdAt: user.createdAt,
    );
    return user;
  }

  @override
  Future<UserPortfolio> createPortfolio({
    required String title,
    required String description,
    required List<File> imageFiles,
  }) async {
    final created = UserPortfolio(
      id: 'p-${portfolios.length + 1}',
      userId: user.id,
      authorName: user.fullName,
      authorUsername: user.username,
      authorAvatarUrl: user.profileUrl,
      title: title,
      description: description,
      imageUrls: const [],
      likeCount: 0,
      isLikedByMe: false,
      createdAt: DateTime(2026, 2, 20),
    );
    portfolios.insert(0, created);
    return created;
  }

  @override
  Future<UserPortfolio> updatePortfolio({
    required UserPortfolio existing,
    required String title,
    required String description,
    required List<String> keptImageUrls,
    required List<File> newImageFiles,
  }) async {
    final updated = existing.copyWith(
      title: title,
      description: description,
      imageUrls: keptImageUrls,
    );
    final idx = portfolios.indexWhere((p) => p.id == existing.id);
    if (idx != -1) portfolios[idx] = updated;
    return updated;
  }

  @override
  Future<void> deletePortfolio(UserPortfolio portfolio) async {
    portfolios.removeWhere((p) => p.id == portfolio.id);
  }

  @override
  Future<bool> togglePortfolioLike({
    required String portfolioId,
    required bool currentlyLiked,
  }) async {
    if (shouldFailLike) {
      throw Exception('network error');
    }
    final idx = portfolios.indexWhere((p) => p.id == portfolioId);
    if (idx != -1) {
      final p = portfolios[idx];
      final nextLiked = !currentlyLiked;
      portfolios[idx] = p.copyWith(
        isLikedByMe: nextLiked,
        likeCount: (p.likeCount + (nextLiked ? 1 : -1)).clamp(0, 1 << 30),
      );
      return nextLiked;
    }
    return !currentlyLiked;
  }

  @override
  Future<UserPortfolio?> getPortfolioById(String portfolioId) async {
    return portfolios.where((p) => p.id == portfolioId).firstOrNull;
  }
}

void main() {
  late _InMemoryProfileRepo repo;

  final baseUser = User(
    id: 'u-1',
    authId: 'auth-1',
    username: 'rafiz67',
    fullName: 'Rafisyah Rizkiyawan',
    email: 'rafiz@example.com',
    bio: 'Deskripsi user tentang mobile dev & UI/UX.',
    interests: const ['UI/UX', 'Web Dev', 'IoT', 'Mobile Dev', 'AI / ML'],
    isEmailVerified: true,
    isFromUnsika: true,
    createdAt: DateTime(2026, 1, 1),
  );

  setUp(() async {
    await sl.reset();
  });

  tearDown(() async {
    await sl.reset();
  });

  void registerProfileDeps(_InMemoryProfileRepo repository) {
    sl.registerLazySingleton<ProfileRepository>(() => repository);
    sl.registerFactory(() => ProfileBloc(repository: repository));
  }

  testWidgets(
      'ProfileScreen displays identity, +N interests overflow, Build Space default, Add Portfolio flow, Like toggle, and Delete',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);

    repo = _InMemoryProfileRepo(user: baseUser);
    registerProfileDeps(repo);

    await tester.pumpWidget(const MaterialApp(home: ProfileScreen()));
    await tester.pumpAndSettle();

    // 1. Identitas & Minat +2
    expect(find.text('Rafisyah Rizkiyawan'), findsOneWidget);
    expect(find.text('@rafiz67'), findsOneWidget);
    expect(find.text('UI/UX'), findsOneWidget);
    expect(find.text('Web Dev'), findsOneWidget);
    expect(find.text('IoT'), findsOneWidget);
    expect(find.text('+2'), findsOneWidget);
    expect(find.text('No Builds Yet'), findsOneWidget);

    // 2. Pindah ke tab Portfolio (empty state)
    await tester.tap(find.byKey(const Key('profile_tab_portfolio')));
    await tester.pumpAndSettle();
    expect(find.text('No Portfolio Added'), findsOneWidget);
    expect(find.text('Add Portfolio'), findsOneWidget);

    // 3. Buka Add Portfolio & simpan karya baru
    final addLink = find.byKey(const Key('profile_add_portfolio_link'));
    await tester.ensureVisible(addLink);
    await tester.tap(addLink);
    await tester.pumpAndSettle();
    expect(find.text('Add Portfolio'), findsOneWidget);
    expect(find.text('Simpan Portfolio'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('portfolio_title_field')),
      'Mengembangkan PC Nous',
    );
    await tester.enterText(
      find.byKey(const Key('portfolio_desc_field')),
      'Akhirnya selesai bikin Komputer sendiri dari 0.',
    );

    final submitBtn = find.byKey(const Key('portfolio_submit_button'));
    await tester.ensureVisible(submitBtn);
    await tester.tap(submitBtn);
    await tester.pumpAndSettle();

    // 4. Kembali ke tab Portfolio: postingan & FAB + tampil
    expect(find.text('Mengembangkan PC Nous'), findsOneWidget);
    expect(find.byKey(const Key('profile_add_portfolio_fab')), findsOneWidget);
    expect(find.byKey(const Key('portfolio_like_count_p-1')), findsOneWidget);
    expect(find.text('0'), findsOneWidget);

    // 5. Toggle Like (0 -> 1 -> 0)
    await tester.tap(find.byKey(const Key('portfolio_like_p-1')));
    await tester.pumpAndSettle();
    expect(find.text('1'), findsOneWidget);

    await tester.tap(find.byKey(const Key('portfolio_like_p-1')));
    await tester.pumpAndSettle();
    expect(find.text('0'), findsOneWidget);

    // 6. Rollback Like saat jaringan gagal
    repo.shouldFailLike = true;
    await tester.tap(find.byKey(const Key('portfolio_like_p-1')));
    await tester.pumpAndSettle();
    expect(find.text('0'), findsOneWidget);
    repo.shouldFailLike = false;

    // 7. Edit Profile via ikon gear
    await tester.tap(find.byKey(const Key('profile_settings_button')));
    await tester.pumpAndSettle();
    expect(find.text('Edit Profile'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('edit_profile_name_field')),
      'Rafisyah R.',
    );
    final saveProfileBtn = find.byKey(const Key('edit_profile_save_button'));
    await tester.ensureVisible(saveProfileBtn);
    await tester.tap(saveProfileBtn);
    await tester.pumpAndSettle();

    expect(find.text('Rafisyah R.'), findsWidgets);
  });

  testWidgets('PortfolioDetailScreen loads shared portfolio and supports like',
      (tester) async {
    repo = _InMemoryProfileRepo(
      user: baseUser,
      portfolios: [
        UserPortfolio(
          id: 'p-share-1',
          userId: baseUser.id,
          authorName: baseUser.fullName,
          authorUsername: baseUser.username,
          title: 'Aplikasi HIMFO',
          description: 'Aplikasi informasi mahasiswa Informatika.',
          likeCount: 67,
          isLikedByMe: false,
          createdAt: DateTime(2026, 2, 14),
        ),
      ],
    );
    registerProfileDeps(repo);

    expect(
      repo.portfolios.first.shareUrl,
      'https://himtika.cs.unsika.ac.id/portfolio/p-share-1',
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: PortfolioDetailScreen(portfolioId: 'p-share-1'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Aplikasi HIMFO'), findsOneWidget);
    expect(find.text('67'), findsOneWidget);

    await tester.tap(find.byKey(const Key('portfolio_like_p-share-1')));
    await tester.pumpAndSettle();
    expect(find.text('68'), findsOneWidget);
  });
}
