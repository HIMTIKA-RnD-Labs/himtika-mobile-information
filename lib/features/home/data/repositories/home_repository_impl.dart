import 'package:himtika_mobile_information/features/hicode/data/datasources/hicode_resume_storage.dart';
import 'package:himtika_mobile_information/features/hicode/domain/entities/hicode_resume_data.dart';
import '../../domain/entities/home_banner.dart';
import '../../domain/entities/division.dart';
import '../../domain/repositories/home_repository.dart';
import '../datasources/home_remote_datasource.dart';
import '../models/division_model.dart';
import '../models/home_banner_model.dart';
import 'package:himtika_mobile_information/features/himtika/domain/repositories/himtika_repository.dart';
import 'package:himtika_mobile_information/features/himtika/data/datasources/himtika_default_structure.dart';

class HomeRepositoryImpl implements HomeRepository {
  final HomeRemoteDatasource remoteDatasource;
  final HimtikaRepository? himtikaRepository;
  final HiCodeResumeStorage resumeStorage;

  HomeRepositoryImpl({
    required this.remoteDatasource,
    this.himtikaRepository,
    HiCodeResumeStorage? resumeStorage,
  }) : resumeStorage = resumeStorage ?? HiCodeResumeStorage();

  @override
  Future<List<HomeBanner>> getHomeBanners() async {
    final data = await remoteDatasource.getBanners();
    final banners = <HomeBanner>[];
    for (final map in data) {
      try {
        final banner = HomeBannerModel.fromMap(map);
        if (banner.imageUrl.isNotEmpty) {
          banners.add(banner);
        }
      } catch (_) {
        // Lewati baris banner yang rusak agar tidak menghilangkan banner lain
      }
    }
    return banners;
  }

  @override
  Future<List<Division>> getDivisions() async {
    List<DivisionModel> remoteDivisions = [];
    try {
      final rawList = await remoteDatasource.getDivisions();
      remoteDivisions = rawList.map(DivisionModel.fromMap).toList();
    } catch (_) {
      // Fallback ke struktur divisi bawaan saat offline/gagal query
    }

    return HimtikaDefaultStructure.defaultDivisions.map((defDiv) {
      final cleanTarget =
          defDiv.name.toLowerCase().replaceAll('divisi ', '').trim();

      final match = remoteDivisions.where((d) {
        final cleanD = d.name.toLowerCase().replaceAll('divisi ', '').trim();
        return cleanD == cleanTarget;
      }).firstOrNull;

      final customUrl = match?.logoUrl;
      final hasCustom = customUrl != null &&
          (customUrl.startsWith('http://') ||
              customUrl.startsWith('https://'));

      return Division(
        id: (match != null && match.id.isNotEmpty) ? match.id : defDiv.name,
        name: defDiv.name,
        logoUrl: hasCustom ? customUrl : defDiv.defaultCardAsset,
        order: defDiv.urutan,
        isCustom: hasCustom,
      );
    }).toList();
  }

  @override
  Future<HiCodeResumeData?> getLatestHiCodeResume(String userId) async {
    final local = await resumeStorage.load(userId);
    if (local != null) return local;

    try {
      final raw = await remoteDatasource.getLatestHiCodeProgress(userId);
      if (raw == null) return null;

      final chapterId = raw['chapter_id']?.toString() ?? '';
      if (chapterId.isEmpty) return null;

      final chapterMap = raw['hicode_chapters'] is Map
          ? Map<String, dynamic>.from(raw['hicode_chapters'] as Map)
          : null;
      final materialMap = chapterMap?['hicode_materials'] is Map
          ? Map<String, dynamic>.from(chapterMap!['hicode_materials'] as Map)
          : null;

      final rawPos = (raw['last_scroll_position'] as num?)?.toDouble() ?? 0.0;
      final slideIndex = rawPos >= 0 && rawPos == rawPos.roundToDouble()
          ? rawPos.round()
          : 0;
      final completedAt = raw['completed_at']?.toString();

      final remoteResume = HiCodeResumeData(
        chapterId: chapterId,
        materialId: chapterMap?['material_id']?.toString() ??
            materialMap?['id']?.toString(),
        materialTitle: materialMap?['title']?.toString(),
        chapterTitle: chapterMap?['title']?.toString(),
        slideIndex: slideIndex,
        totalSlides: 0,
        updatedAt:
            (completedAt != null ? DateTime.tryParse(completedAt) : null) ??
                DateTime.now(),
      );

      await resumeStorage.save(userId, remoteResume);
      return remoteResume;
    } catch (_) {
      return null;
    }
  }
}