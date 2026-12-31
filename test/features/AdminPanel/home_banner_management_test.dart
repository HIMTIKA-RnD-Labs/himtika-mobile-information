import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:himtika_mobile_information/core/injection_container.dart';
import 'package:himtika_mobile_information/features/AdminPanel/domain/repositories/home_banner_management_repository.dart';
import 'package:himtika_mobile_information/features/AdminPanel/presentation/bloc/home_banner_management/home_banner_management_bloc.dart';
import 'package:himtika_mobile_information/features/AdminPanel/presentation/pages/home_banner/home_banner_management_screen.dart';
import 'package:himtika_mobile_information/features/home/domain/entities/home_banner.dart';

class _InMemoryBannerRepo implements HomeBannerManagementRepository {
  List<HomeBanner> items;

  _InMemoryBannerRepo([List<HomeBanner>? initial])
      : items = List<HomeBanner>.from(initial ?? const []);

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
      imageUrl: 'https://example.com/${items.length + 1}.webp',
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
    if (idx != -1) {
      items[idx] = banner;
    }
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

class _OfflineHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) => _OfflineHttpClient();
}

class _OfflineHttpClient implements HttpClient {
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
  late _InMemoryBannerRepo repo;

  setUp(() async {
    HttpOverrides.global = _OfflineHttpOverrides();
    await sl.reset();
  });

  tearDown(() async {
    await sl.reset();
  });

  void registerBloc(_InMemoryBannerRepo repository) {
    sl.registerFactory(
      () => HomeBannerManagementBloc(repository: repository),
    );
  }

  testWidgets('empty state shows fallback notice and validates add form',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    repo = _InMemoryBannerRepo();
    registerBloc(repo);

    await tester.pumpWidget(
      const MaterialApp(home: HomeBannerManagementScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Kelola Banner Beranda'), findsOneWidget);
    expect(find.text('Belum ada banner tambahan'), findsOneWidget);

    // Buka form tambah banner
    await tester.tap(find.text('Tambah Banner Pertama'));
    await tester.pumpAndSettle();

    expect(find.text('Tambah Banner Beranda'), findsOneWidget);

    // Uji validasi URL tidak valid
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Tautan Saat Diklik (Opsional)'),
      'ftp://invalid-link',
    );
    final submitFinder = find.text('Unggah & Simpan Banner');
    await tester.ensureVisible(submitFinder);
    await tester.tap(submitFinder);
    await tester.pumpAndSettle();
    expect(find.text('URL harus diawali http:// atau https://'), findsOneWidget);

    // Kosongkan URL -> uji validasi gambar wajib dipilih
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Tautan Saat Diklik (Opsional)'),
      '',
    );
    await tester.ensureVisible(submitFinder);
    await tester.tap(submitFinder);
    await tester.pumpAndSettle();
    expect(find.text('Pilih gambar banner terlebih dahulu.'), findsOneWidget);
  });

  testWidgets('supports edit, reorder, and delete flows end-to-end',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    repo = _InMemoryBannerRepo([
      const HomeBanner(
        id: '1',
        title: 'HIMFO — Ruang Digital',
        imageUrl: 'https://example.com/1.webp',
        order: 0,
      ),
      const HomeBanner(
        id: '2',
        title: 'Ramaikan Senin PDH',
        imageUrl: 'https://example.com/2.webp',
        order: 1,
      ),
    ]);
    registerBloc(repo);

    await tester.pumpWidget(
      const MaterialApp(home: HomeBannerManagementScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Slide #2'), findsOneWidget);
    expect(find.text('Slide #3'), findsOneWidget);
    expect(find.text('HIMFO — Ruang Digital'), findsOneWidget);
    expect(find.text('Ramaikan Senin PDH'), findsOneWidget);

    // 1. Edit banner pertama
    await tester.tap(find.text('Edit').first);
    await tester.pumpAndSettle();
    expect(find.text('Edit Banner Beranda'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Judul Banner (Opsional)'),
      'HIMFO Official',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Tautan Saat Diklik (Opsional)'),
      'https://himtika.cs.unsika.ac.id',
    );
    await tester.tap(find.text('Simpan Perubahan'));
    await tester.pumpAndSettle();

    expect(find.text('HIMFO Official'), findsOneWidget);
    expect(find.text('https://himtika.cs.unsika.ac.id'), findsOneWidget);
    expect(find.text('Banner berhasil diperbarui.'), findsOneWidget);

    // 2. Reorder: geser banner ke-1 ke bawah -> Senin PDH jadi index 0
    await tester.tap(find.byTooltip('Geser ke bawah').first);
    await tester.pumpAndSettle();
    expect(repo.items.first.title, 'Ramaikan Senin PDH');
    expect(repo.items.first.order, 0);
    expect(repo.items[1].title, 'HIMFO Official');
    expect(repo.items[1].order, 1);

    // 3. Hapus banner pertama (Senin PDH)
    await tester.tap(find.byTooltip('Hapus banner').first);
    await tester.pumpAndSettle();
    expect(find.text('Hapus Banner?'), findsOneWidget);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Hapus'));
    await tester.pumpAndSettle();

    expect(repo.items.length, 1);
    expect(find.text('Ramaikan Senin PDH'), findsNothing);
    expect(find.text('HIMFO Official'), findsOneWidget);
    expect(find.text('Banner berhasil dihapus.'), findsOneWidget);
  });
}
