import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:himtika_mobile_information/features/home/data/models/home_banner_model.dart';
import 'package:himtika_mobile_information/features/home/domain/entities/home_banner.dart';

abstract class HomeBannerManagementRemoteDatasource {
  Future<List<HomeBannerModel>> getBanners();
  Future<String> uploadBannerImage(File imageFile);
  Future<void> createBanner({
    required String title,
    required String imageUrl,
    required int order,
    String? subtitle,
    String? linkUrl,
  });
  Future<void> updateBanner({
    required String id,
    required String title,
    required String imageUrl,
    required int order,
    String? subtitle,
    String? linkUrl,
  });
  Future<void> deleteBanner(String id, {String? imageUrl});
  Future<void> reorderBanners(List<HomeBanner> orderedBanners);
  Future<void> deleteStorageImageIfOwned(String imageUrl);
}

class HomeBannerManagementRemoteDatasourceImpl
    implements HomeBannerManagementRemoteDatasource {
  static const String bucketName = 'home-banners';
  static const String _publicBucketSegment =
      '/storage/v1/object/public/$bucketName/';

  final SupabaseClient client;

  HomeBannerManagementRemoteDatasourceImpl({required this.client});

  @override
  Future<List<HomeBannerModel>> getBanners() async {
    final response = await client
        .from('home_banners')
        .select('id, title, subtitle, image_url, link_url, order')
        .order('order', ascending: true);

    final list = List<Map<String, dynamic>>.from(response);
    return list.map(HomeBannerModel.fromMap).toList();
  }

  @override
  Future<String> uploadBannerImage(File imageFile) async {
    final rawName = imageFile.path.split(RegExp(r'[/\\]')).last;
    final sanitizedName = rawName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final filePath =
        'banners/${DateTime.now().millisecondsSinceEpoch}_$sanitizedName';

    final bytes = await imageFile.readAsBytes();
    final contentType = _detectContentType(sanitizedName);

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
  Future<void> createBanner({
    required String title,
    required String imageUrl,
    required int order,
    String? subtitle,
    String? linkUrl,
  }) async {
    await client.from('home_banners').insert({
      'title': title.trim(),
      'subtitle': _nullIfEmpty(subtitle),
      'image_url': imageUrl.trim(),
      'link_url': _nullIfEmpty(linkUrl),
      'order': order,
    });
  }

  @override
  Future<void> updateBanner({
    required String id,
    required String title,
    required String imageUrl,
    required int order,
    String? subtitle,
    String? linkUrl,
  }) async {
    await client.from('home_banners').update({
      'title': title.trim(),
      'subtitle': _nullIfEmpty(subtitle),
      'image_url': imageUrl.trim(),
      'link_url': _nullIfEmpty(linkUrl),
      'order': order,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }).eq('id', id);
  }

  @override
  Future<void> deleteBanner(String id, {String? imageUrl}) async {
    await client.from('home_banners').delete().eq('id', id);
    if (imageUrl != null && imageUrl.isNotEmpty) {
      await deleteStorageImageIfOwned(imageUrl);
    }
  }

  @override
  Future<void> reorderBanners(List<HomeBanner> orderedBanners) async {
    for (int i = 0; i < orderedBanners.length; i++) {
      final banner = orderedBanners[i];
      await client
          .from('home_banners')
          .update({'order': i})
          .eq('id', banner.id);
    }
  }

  @override
  Future<void> deleteStorageImageIfOwned(String imageUrl) async {
    final parsedPath = Uri.tryParse(imageUrl)?.path ?? imageUrl;
    final idx = parsedPath.indexOf(_publicBucketSegment);
    if (idx == -1) return;

    final storagePath =
        Uri.decodeFull(parsedPath.substring(idx + _publicBucketSegment.length));
    if (storagePath.isEmpty) return;

    try {
      await client.storage.from(bucketName).remove([storagePath]);
    } catch (_) {
      // Best-effort cleanup; jangan gagalkan operasi database
    }
  }

  String? _nullIfEmpty(String? value) {
    final trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  String _detectContentType(String filename) {
    final lower = filename.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    if (lower.endsWith('.gif')) return 'image/gif';
    return 'image/jpeg';
  }
}
