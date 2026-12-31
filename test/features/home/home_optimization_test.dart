import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:himtika_mobile_information/core/blocs/connectivity_bloc.dart';
import 'package:himtika_mobile_information/core/injection_container.dart';
import 'package:himtika_mobile_information/features/auth/domain/entities/user.dart';
import 'package:himtika_mobile_information/features/auth/domain/repositories/auth_repository.dart';
import 'package:himtika_mobile_information/features/auth/domain/usecases/get_current_user.dart';
import 'package:himtika_mobile_information/features/calendar/domain/entities/invitation.dart';
import 'package:himtika_mobile_information/features/calendar/domain/repositories/calendar_repository.dart';
import 'package:himtika_mobile_information/features/calendar/domain/usecases/accept_invitation_by_id.dart';
import 'package:himtika_mobile_information/features/calendar/domain/usecases/accept_invitation_by_token.dart';
import 'package:himtika_mobile_information/features/calendar/domain/usecases/decline_invitation.dart';
import 'package:himtika_mobile_information/features/calendar/domain/usecases/get_my_invitations.dart';
import 'package:himtika_mobile_information/features/calendar/presentation/bloc/invitation/invitation_bloc.dart';
import 'package:himtika_mobile_information/features/hicode/data/datasources/hicode_resume_storage.dart';
import 'package:himtika_mobile_information/features/hicode/domain/entities/hicode_resume_data.dart';
import 'package:himtika_mobile_information/features/home/data/models/home_banner_model.dart';
import 'package:himtika_mobile_information/features/home/domain/entities/division.dart';
import 'package:himtika_mobile_information/features/home/domain/entities/home_banner.dart';
import 'package:himtika_mobile_information/features/home/domain/repositories/home_repository.dart';
import 'package:himtika_mobile_information/features/home/domain/usecases/get_home_content.dart';
import 'package:himtika_mobile_information/features/home/presentation/bloc/home_bloc.dart';
import 'package:himtika_mobile_information/features/home/presentation/bloc/home_event.dart';
import 'package:himtika_mobile_information/features/AdminPanel/domain/repositories/home_banner_management_repository.dart';
import 'package:himtika_mobile_information/features/AdminPanel/presentation/bloc/home_banner_management/home_banner_management_bloc.dart';
import 'package:himtika_mobile_information/features/AdminPanel/presentation/bloc/home_banner_management/home_banner_management_event.dart';
import 'package:himtika_mobile_information/features/AdminPanel/presentation/bloc/home_banner_management/home_banner_management_state.dart';
import 'package:himtika_mobile_information/features/home/presentation/widgets/home_banner_section.dart';
import 'package:himtika_mobile_information/features/home/presentation/widgets/home_hicode_card.dart';
import 'package:himtika_mobile_information/features/home/presentation/pages/home.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:himtika_mobile_information/features/roles/domain/entities/role.dart';
import 'package:himtika_mobile_information/features/roles/domain/repositories/roles_repository.dart';
import 'package:himtika_mobile_information/features/roles/domain/usecases/get_my_roles.dart';

class _FakeAuthRepo implements AuthRepository {
  User? user;
  bool shouldFail = false;
  int calls = 0;

  @override
  Future<User?> getCurrentUser() async {
    calls++;
    if (shouldFail) throw Exception('network error');
    return user;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _FakeRolesRepo implements RolesRepository {
  List<Role> roles = const [];
  bool shouldFail = false;

  @override
  Future<List<Role>> getRolesByUser(String userId) async {
    if (shouldFail) throw Exception('roles error');
    return roles;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _FakeHomeRepo implements HomeRepository {
  List<HomeBanner> banners = const [];
  List<Division> divisions = const [];
  HiCodeResumeData? hiCodeResume;
  bool shouldFail = false;
  int fetchCount = 0;

  @override
  Future<List<HomeBanner>> getHomeBanners() async {
    fetchCount++;
    if (shouldFail) throw Exception('banners offline');
    return banners;
  }

  @override
  Future<List<Division>> getDivisions() async {
    if (shouldFail) throw Exception('divisions offline');
    return divisions;
  }

  @override
  Future<HiCodeResumeData?> getLatestHiCodeResume(String userId) async {
    return hiCodeResume;
  }
}

class _FakeCalendarRepo implements CalendarRepository {
  @override
  Future<List<Invitation>> getMyInvitations() async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _FakeBannerManagementRepo implements HomeBannerManagementRepository {
  List<HomeBanner> items = [];

  @override
  Future<List<HomeBanner>> getBanners() async => List<HomeBanner>.from(items);

  @override
  Future<void> createBanner({
    required File imageFile,
    required String title,
    required int order,
    String? subtitle,
    String? linkUrl,
  }) async {
    items.add(HomeBanner(
      id: 'b-${items.length + 1}',
      title: title,
      subtitle: subtitle,
      imageUrl: 'https://example.com/${items.length + 1}.png',
      linkUrl: linkUrl,
      order: order,
    ));
  }

  @override
  Future<void> updateBanner({
    required HomeBanner banner,
    File? newImageFile,
  }) async {
    final idx = items.indexWhere((b) => b.id == banner.id);
    if (idx != -1) items[idx] = banner;
  }

  @override
  Future<void> deleteBanner(HomeBanner banner) async {
    items.removeWhere((b) => b.id == banner.id);
  }

  @override
  Future<void> reorderBanners(List<HomeBanner> orderedBanners) async {
    items = List<HomeBanner>.from(orderedBanners);
  }
}

class _FailingHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) => _ErrorHttpClient();
}

class _ErrorHttpClient implements HttpClient {
  @override
  bool autoUncompress = true;

  @override
  Future<HttpClientRequest> getUrl(Uri url) async =>
      throw const SocketException('offline');

  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async =>
      throw const SocketException('offline');

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  final testUser = User(
    id: 'u-1',
    authId: 'a-1',
    fullName: 'Fajar Tester',
    username: 'fajartest',
    email: 'fajar@example.com',
    isEmailVerified: true,
    isFromUnsika: true,
    createdAt: DateTime(2026, 1, 1),
  );
  const adminRole = Role(id: 'r-1', name: 'Ketua', groupName: 'Pengurus');
  const testBanner = HomeBanner(
    id: 'b-1',
    title: 'Event HIMTIKA',
    imageUrl: 'https://example.com/banner.png',
    order: 1,
  );
  const testDivision = Division(
    id: 'd-1',
    name: 'Divisi RnD',
    logoUrl: 'https://example.com/rnd.png',
    order: 1,
    isCustom: true,
  );

  group('HomeBannerModel null safety', () {
    test('handles null/missing columns gracefully without throwing', () {
      final model = HomeBannerModel.fromMap({'id': null, 'title': null});
      expect(model.id, '');
      expect(model.title, '');
      expect(model.imageUrl, '');
      expect(model.order, 0);
    });
  });

  group('HomeBloc resilience & Completer refresh', () {
    test('preserves previous user, admin status, banners, and divisions when refresh fails', () async {
      final authRepo = _FakeAuthRepo()..user = testUser;
      final rolesRepo = _FakeRolesRepo()..roles = [adminRole];
      final homeRepo = _FakeHomeRepo()
        ..banners = [testBanner]
        ..divisions = [testDivision];

      final getUser = GetCurrentUser(authRepo);
      final bloc = HomeBloc(
        getCurrentUser: getUser,
        getMyRoles: GetMyRoles(rolesRepository: rolesRepo, getCurrentUser: getUser),
        getHomeContent: GetHomeContent(homeRepo),
      );

      final c1 = Completer<void>();
      bloc.add(LoadHomeData(completer: c1));
      await c1.future;

      expect(bloc.state.currentUser?.fullName, 'Fajar Tester');
      expect(bloc.state.isPengurus, isTrue);
      expect(bloc.state.banners.length, 1);
      expect(bloc.state.divisions.length, 1);
      expect(bloc.state.errorMessage, isNull);

      // Simulate offline refresh failure across all sources
      authRepo.shouldFail = true;
      rolesRepo.shouldFail = true;
      homeRepo.shouldFail = true;

      final c2 = Completer<void>();
      bloc.add(LoadHomeData(completer: c2));
      await c2.future;

      // Data & admin role MUST remain intact!
      expect(bloc.state.currentUser?.fullName, 'Fajar Tester');
      expect(bloc.state.isPengurus, isTrue);
      expect(bloc.state.banners.length, 1);
      expect(bloc.state.divisions.length, 1);
      expect(bloc.state.errorMessage, isNotNull);

      await bloc.close();
    });
  });

  group('HomePage widget resilience', () {
    late ConnectivityBloc connectivityBloc;
    late _FakeHomeRepo homeRepo;

    setUp(() async {
      HttpOverrides.global = _FailingHttpOverrides();
      await sl.reset();

      connectivityBloc = ConnectivityBloc();
      connectivityBloc.add(const ConnectivityChanged(ConnectivityResult.wifi));
      await connectivityBloc.stream.firstWhere((s) => s.isOnline);

      final authRepo = _FakeAuthRepo()..user = testUser;
      final rolesRepo = _FakeRolesRepo()..roles = [adminRole];
      homeRepo = _FakeHomeRepo()
        ..banners = [testBanner]
        ..divisions = [testDivision];
      final calRepo = _FakeCalendarRepo();

      final getUser = GetCurrentUser(authRepo);
      sl.registerFactory(() => HomeBloc(
            getCurrentUser: getUser,
            getMyRoles: GetMyRoles(rolesRepository: rolesRepo, getCurrentUser: getUser),
            getHomeContent: GetHomeContent(homeRepo),
          ));
      sl.registerFactory(() => InvitationBloc(
            getMyInvitations: GetMyInvitations(calRepo),
            acceptInvitationById: AcceptInvitationById(calRepo),
            acceptInvitationByToken: AcceptInvitationByToken(calRepo),
            declineInvitation: DeclineInvitation(calRepo),
            connectivityBloc: connectivityBloc,
          ));
    });

    tearDown(() async {
      await connectivityBloc.close();
      await sl.reset();
    });

    testWidgets('handles offline -> online reconnect without ProviderNotFoundException and renders image fallbacks', (tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);

      final localConnBloc = ConnectivityBloc();
      addTearDown(localConnBloc.close);
      localConnBloc.add(const ConnectivityChanged(ConnectivityResult.wifi));
      await tester.pump();

      await tester.pumpWidget(
        BlocProvider<ConnectivityBloc>.value(
          value: localConnBloc,
          child: const MaterialApp(home: HomePage()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Fajar Tester'), findsOneWidget);
      expect(find.byKey(const Key('home_banner_carousel')), findsOneWidget);
      expect(find.text('Divisi'), findsOneWidget);
      expect(find.text('Divisi RnD'), findsWidgets);

      final initialFetches = homeRepo.fetchCount;

      // Simulate losing internet then coming back online
      localConnBloc.add(const ConnectivityChanged(ConnectivityResult.none));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Koneksi internet terputus.'), findsOneWidget);

      localConnBloc.add(const ConnectivityChanged(ConnectivityResult.wifi));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Kembali online! Menyegarkan data...'), findsOneWidget);
      expect(homeRepo.fetchCount, greaterThan(initialFetches));
    });

    testWidgets('always displays main HIMFO banner first and navigates via arrows and dots only', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: HomeBannerSection(banners: []),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Hanya 1 banner (main banner): tidak tampil panah maupun indikator
      expect(find.byKey(const Key('home_banner_carousel')), findsOneWidget);
      expect(find.byKey(const Key('home_banner_prev_button')), findsNothing);
      expect(find.byKey(const Key('home_banner_next_button')), findsNothing);
      expect(find.byKey(const Key('home_banner_indicators')), findsNothing);
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Image &&
              w.image is ResizeImage &&
              ((w.image as ResizeImage).imageProvider as AssetImage).assetName ==
                  'src/features/home/images/banner_himfo.webp',
        ),
        findsOneWidget,
      );

      // Dengan banner tambahan dari admin: tampil panah kiri/kanan & indikator bulat
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: HomeBannerSection(
              banners: [
                HomeBanner(
                  id: 'b-pdh',
                  title: 'Ramaikan Senin PDH',
                  imageUrl: 'https://example.com/pdh.webp',
                  order: 0,
                ),
                HomeBanner(
                  id: 'b-linkedin',
                  title: 'Ikuti LinkedIn HIMTIKA',
                  imageUrl: 'https://example.com/linkedin.webp',
                  order: 1,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('home_banner_prev_button')), findsOneWidget);
      expect(find.byKey(const Key('home_banner_next_button')), findsOneWidget);
      expect(find.byKey(const Key('home_banner_indicators')), findsOneWidget);
      expect(find.byKey(const Key('home_banner_dot_0')), findsOneWidget);
      expect(find.byKey(const Key('home_banner_dot_1')), findsOneWidget);
      expect(find.byKey(const Key('home_banner_dot_2')), findsOneWidget);

      // Swipe manual tidak memindahkan slide (NeverScrollableScrollPhysics)
      final pageView =
          tester.widget<PageView>(find.byKey(const Key('home_banner_carousel')));
      expect(pageView.physics, isA<NeverScrollableScrollPhysics>());
      expect(pageView.controller?.page?.round(), 0);

      // Klik panah kanan -> pindah ke slide #2 (index 1)
      await tester.tap(find.byKey(const Key('home_banner_next_button')));
      await tester.pumpAndSettle();
      expect(pageView.controller?.page?.round(), 1);

      // Klik indikator dot ke-3 -> pindah ke index 2
      await tester.tap(find.byKey(const Key('home_banner_dot_2')));
      await tester.pumpAndSettle();
      expect(pageView.controller?.page?.round(), 2);

      // Klik panah kanan lagi -> loop kembali ke main banner (index 0)
      await tester.tap(find.byKey(const Key('home_banner_next_button')));
      await tester.pumpAndSettle();
      expect(pageView.controller?.page?.round(), 0);

      // Klik panah kiri dari index 0 -> loop ke slide terakhir (index 2)
      await tester.tap(find.byKey(const Key('home_banner_prev_button')));
      await tester.pumpAndSettle();
      expect(pageView.controller?.page?.round(), 2);
    });

    testWidgets('HomeHicodeCard switches between Mulai Belajar and Lanjutkan based on progress', (tester) async {
      int startCalls = 0;
      int continueCalls = 0;

      // 1. Belum ada progres -> tampil "Mulai Belajar"
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HomeHicodeCard(
              resumeData: null,
              onStartLearning: () => startCalls++,
              onContinueLearning: () => continueCalls++,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Mulai Belajar di HiCode'), findsOneWidget);
      expect(find.text('Mulai Belajar'), findsOneWidget);
      expect(find.text('Lanjutkan'), findsNothing);

      await tester.tap(find.byKey(const Key('home_hicode_cta_button')));
      await tester.pumpAndSettle();
      expect(startCalls, 1);
      expect(continueCalls, 0);

      // 2. Sudah ada progres -> tampil "Lanjutkan" + info materi & slide
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HomeHicodeCard(
              resumeData: HiCodeResumeData(
                chapterId: 'ch-html-2',
                materialId: 'mat-html',
                materialTitle: 'HTML Dasar',
                chapterTitle: 'Elemen & Atribut',
                slideIndex: 2,
                totalSlides: 5,
                updatedAt: DateTime(2026, 12, 31),
              ),
              onStartLearning: () => startCalls++,
              onContinueLearning: () => continueCalls++,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Lanjutkan Belajar di HiCode'), findsOneWidget);
      expect(find.text('Lanjutkan'), findsOneWidget);
      expect(find.text('HTML Dasar'), findsOneWidget);
      expect(find.text('Elemen & Atribut (Slide 3/5)'), findsOneWidget);

      await tester.tap(find.byKey(const Key('home_hicode_cta_button')));
      await tester.pumpAndSettle();
      expect(startCalls, 1);
      expect(continueCalls, 1);
    });

    testWidgets('floating WhatsApp button hides when HomeSupportCard scrolls into view and reappears when scrolled up', (tester) async {
      // Layar HP standar (360x720) -> HomeSupportCard berada di bawah fold
      tester.view.physicalSize = const Size(1080, 2160);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);

      final localConnBloc = ConnectivityBloc();
      addTearDown(localConnBloc.close);
      localConnBloc.add(const ConnectivityChanged(ConnectivityResult.wifi));
      await tester.pump();

      await tester.pumpWidget(
        BlocProvider<ConnectivityBloc>.value(
          value: localConnBloc,
          child: const MaterialApp(home: HomePage()),
        ),
      );
      await tester.pumpAndSettle();

      // Awal (paling atas): card WA belum terlihat -> FAB WA tampil
      var opacityWidget = tester.widget<AnimatedOpacity>(
        find.byKey(const Key('home_whatsapp_fab_opacity')),
      );
      expect(opacityWidget.opacity, 1.0);

      // Scroll ke bawah sampai HomeSupportCard terlihat
      await tester.drag(
        find.byKey(const Key('home_scroll_view')),
        const Offset(0, -600),
      );
      await tester.pumpAndSettle();

      opacityWidget = tester.widget<AnimatedOpacity>(
        find.byKey(const Key('home_whatsapp_fab_opacity')),
      );
      expect(opacityWidget.opacity, 0.0);

      // Scroll kembali ke paling atas -> FAB WA muncul lagi
      await tester.drag(
        find.byKey(const Key('home_scroll_view')),
        const Offset(0, 600),
      );
      await tester.pumpAndSettle();

      opacityWidget = tester.widget<AnimatedOpacity>(
        find.byKey(const Key('home_whatsapp_fab_opacity')),
      );
      expect(opacityWidget.opacity, 1.0);
    });
  });

  group('HiCodeResumeStorage per-user persistence', () {
    test('saves and loads resume data scoped by userId safely', () async {
      SharedPreferences.setMockInitialValues({});
      final storage = HiCodeResumeStorage();
      final data = HiCodeResumeData(
        chapterId: 'ch-py-1',
        materialId: 'mat-py',
        materialTitle: 'Python Basic',
        chapterTitle: 'Variabel & Tipe Data',
        slideIndex: 3,
        totalSlides: 6,
        updatedAt: DateTime(2026, 12, 31, 19, 0),
      );

      await storage.save('user-a', data);
      final loadedA = await storage.load('user-a');
      final loadedB = await storage.load('user-b');

      expect(loadedA, equals(data));
      expect(loadedB, isNull);
    });
  });

  group('HomeBannerManagementBloc CRUD & reorder', () {
    test('creates, reorders, and deletes banners cleanly', () async {
      final repo = _FakeBannerManagementRepo();
      final bloc = HomeBannerManagementBloc(repository: repo);

      bloc.add(const FetchHomeBanners());
      await bloc.stream.firstWhere(
        (s) => s.status == HomeBannerManagementStatus.loaded,
      );
      expect(bloc.state.banners, isEmpty);

      bloc.add(CreateHomeBannerEvent(
        imageFile: File('dummy_1.png'),
        title: 'Banner Pertama',
      ));
      await bloc.stream.firstWhere(
        (s) =>
            s.status == HomeBannerManagementStatus.loaded &&
            s.banners.length == 1,
      );
      expect(bloc.state.banners.first.title, 'Banner Pertama');

      bloc.add(CreateHomeBannerEvent(
        imageFile: File('dummy_2.png'),
        title: 'Banner Kedua',
      ));
      await bloc.stream.firstWhere(
        (s) =>
            s.status == HomeBannerManagementStatus.loaded &&
            s.banners.length == 2,
      );

      bloc.add(const MoveHomeBannerEvent(oldIndex: 1, newIndex: 0));
      await bloc.stream.firstWhere(
        (s) =>
            s.status == HomeBannerManagementStatus.loaded &&
            s.banners.first.title == 'Banner Kedua',
      );
      expect(bloc.state.banners[0].order, 0);
      expect(bloc.state.banners[1].order, 1);

      bloc.add(DeleteHomeBannerEvent(bloc.state.banners.first));
      await bloc.stream.firstWhere(
        (s) =>
            s.status == HomeBannerManagementStatus.loaded &&
            s.banners.length == 1,
      );
      expect(bloc.state.banners.single.title, 'Banner Pertama');

      await bloc.close();
    });
  });
}
