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

  HomeRepositoryImpl({
    required this.remoteDatasource,
    this.himtikaRepository,
  });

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
}