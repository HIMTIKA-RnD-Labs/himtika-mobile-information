import 'dart:io';
import 'package:himtika_mobile_information/features/home/domain/entities/home_banner.dart';

abstract class HomeBannerManagementRepository {
  Future<List<HomeBanner>> getBanners();

  Future<void> createBanner({
    required File imageFile,
    required String title,
    required int order,
    String? subtitle,
    String? linkUrl,
  });

  Future<void> updateBanner({
    required HomeBanner banner,
    File? newImageFile,
  });

  Future<void> deleteBanner(HomeBanner banner);

  Future<void> reorderBanners(List<HomeBanner> orderedBanners);
}
