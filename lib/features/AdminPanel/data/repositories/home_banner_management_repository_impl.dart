import 'dart:io';
import 'package:himtika_mobile_information/features/home/domain/entities/home_banner.dart';
import '../../domain/repositories/home_banner_management_repository.dart';
import '../datasources/home_banner_management_remote_datasource.dart';

class HomeBannerManagementRepositoryImpl
    implements HomeBannerManagementRepository {
  final HomeBannerManagementRemoteDatasource remoteDatasource;

  HomeBannerManagementRepositoryImpl({required this.remoteDatasource});

  @override
  Future<List<HomeBanner>> getBanners() {
    return remoteDatasource.getBanners();
  }

  @override
  Future<void> createBanner({
    required File imageFile,
    required String title,
    required int order,
    String? subtitle,
    String? linkUrl,
  }) async {
    final imageUrl = await remoteDatasource.uploadBannerImage(imageFile);
    try {
      await remoteDatasource.createBanner(
        title: title,
        subtitle: subtitle,
        imageUrl: imageUrl,
        linkUrl: linkUrl,
        order: order,
      );
    } catch (_) {
      // Rollback file storage agar tidak terjadi file yatim saat insert DB gagal
      await remoteDatasource.deleteStorageImageIfOwned(imageUrl);
      rethrow;
    }
  }

  @override
  Future<void> updateBanner({
    required HomeBanner banner,
    File? newImageFile,
  }) async {
    String finalImageUrl = banner.imageUrl;
    String? oldImageUrlToDelete;
    String? newlyUploadedUrl;

    if (newImageFile != null) {
      oldImageUrlToDelete = banner.imageUrl;
      newlyUploadedUrl = await remoteDatasource.uploadBannerImage(newImageFile);
      finalImageUrl = newlyUploadedUrl;
    }

    try {
      await remoteDatasource.updateBanner(
        id: banner.id,
        title: banner.title,
        subtitle: banner.subtitle,
        imageUrl: finalImageUrl,
        linkUrl: banner.linkUrl,
        order: banner.order,
      );
    } catch (_) {
      if (newlyUploadedUrl != null) {
        await remoteDatasource.deleteStorageImageIfOwned(newlyUploadedUrl);
      }
      rethrow;
    }

    if (oldImageUrlToDelete != null && oldImageUrlToDelete.isNotEmpty) {
      await remoteDatasource.deleteStorageImageIfOwned(oldImageUrlToDelete);
    }
  }

  @override
  Future<void> deleteBanner(HomeBanner banner) {
    return remoteDatasource.deleteBanner(
      banner.id,
      imageUrl: banner.imageUrl,
    );
  }

  @override
  Future<void> reorderBanners(List<HomeBanner> orderedBanners) {
    return remoteDatasource.reorderBanners(orderedBanners);
  }
}
