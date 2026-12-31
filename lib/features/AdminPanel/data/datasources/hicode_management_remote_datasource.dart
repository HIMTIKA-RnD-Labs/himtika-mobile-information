import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:path/path.dart';

abstract class HiCodeManagementRemoteDatasource {
  // Operasi CRUD Kategori (Bidang)
  Future<List<Map<String, dynamic>>> getCategories();
  Future<void> createCategory({
    required String name,
    required String iconUrl,
    String description = '',
    String borderColor = '#0175C8',
    String? shortName,
    int? order,
  });
  Future<void> updateCategory({
    required String id,
    required String name,
    String? iconUrl,
    String? description,
    String? borderColor,
    String? shortName,
    int? order,
  });
  Future<void> deleteCategory({required String id});
  Future<String> uploadIcon({required File iconFile});

  // Operasi CRUD Materi
  Future<List<Map<String, dynamic>>> getAdminMaterials({String? categoryId});
  Future<void> createMaterial({
    required String categoryId,
    required String title,
    required String description,
    required String imageUrl,
    required String borderColor,
    int? order,
  });
  Future<void> updateMaterial({
    required String id,
    required String categoryId,
    required String title,
    required String description,
    String? imageUrl,
    required String borderColor,
    int? order,
  });
  Future<void> deleteMaterial({required String id});
  Future<String> uploadMaterialImage({required File imageFile});

  // Operasi CRUD Chapter
  Future<List<Map<String, dynamic>>> getChaptersByMaterial(String materialId);
  Future<void> createChapter({
    required String materialId,
    required String title,
    required List<dynamic> content,
    int? estimatedReadTime,
    required int order,
    required bool isQuizless,
  });
  Future<void> updateChapter({
    required String id,
    String? title,
    List<dynamic>? content,
    int? estimatedReadTime,
    int? order,
    bool? isQuizless,
  });
  Future<void> deleteChapter(String id);
  Future<void> reorderChapters(String materialId, List<String> chapterIds);
  Future<void> deleteStorageAssetIfOwned(String publicUrl);
}

class HiCodeManagementRemoteDatasourceImpl
    implements HiCodeManagementRemoteDatasource {
  static const String _bucketName = 'hicode_assets';
  static const String _publicBucketSegment =
      '/storage/v1/object/public/$_bucketName/';
  static int _uploadSeq = 0;

  final SupabaseClient client;
  HiCodeManagementRemoteDatasourceImpl({required this.client});

  String _safeFileName(String path) {
    final raw = basename(path).replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    return '${DateTime.now().microsecondsSinceEpoch}_${++_uploadSeq}_$raw';
  }

  @override
  Future<List<Map<String, dynamic>>> getCategories() async {
    final data = await client.rpc('get_hicode_categories');
    if (data is! List) return [];
    return data
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  @override
  Future<void> createCategory({
    required String name,
    required String iconUrl,
    String description = '',
    String borderColor = '#0175C8',
    String? shortName,
    int? order,
  }) async {
    final params = <String, dynamic>{
      'p_name': name.trim(),
      'p_icon_url': iconUrl,
      'p_description': description.trim(),
      'p_border_color': borderColor.trim(),
      'p_short_name':
          (shortName != null && shortName.trim().isNotEmpty)
              ? shortName.trim()
              : name.trim(),
      'p_order': order,
    };
    await client.rpc('create_hicode_category', params: params);
  }

  @override
  Future<void> updateCategory({
    required String id,
    required String name,
    String? iconUrl,
    String? description,
    String? borderColor,
    String? shortName,
    int? order,
  }) async {
    final params = <String, dynamic>{
      'p_id': id,
      'p_name': name.trim(),
      'p_icon_url': iconUrl,
      'p_description': description?.trim(),
      'p_border_color': borderColor?.trim(),
      'p_short_name': shortName?.trim(),
      'p_order': order,
    };
    await client.rpc('update_hicode_category', params: params);
  }

  @override
  Future<void> deleteCategory({required String id}) async {
    await client.rpc('delete_hicode_category', params: {'p_id': id});
  }

  @override
  Future<String> uploadIcon({required File iconFile}) async {
    try {
      final fileName = _safeFileName(iconFile.path);
      final filePath = 'icon/$fileName';

      await client.storage.from(_bucketName).upload(filePath, iconFile);
      return client.storage.from(_bucketName).getPublicUrl(filePath);
    } catch (e) {
      throw Exception('Gagal mengunggah ikon: $e');
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getAdminMaterials({
    String? categoryId,
  }) async {
    final params = <String, dynamic>{};
    if (categoryId != null && categoryId.isNotEmpty) {
      params['p_category_id'] = categoryId;
    }
    final data = await client.rpc(
      'get_admin_hicode_materials',
      params: params.isEmpty ? null : params,
    );
    if (data is! List) return [];
    return data
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  @override
  Future<void> createMaterial({
    required String categoryId,
    required String title,
    required String description,
    required String imageUrl,
    required String borderColor,
    int? order,
  }) async {
    await client.rpc('create_hicode_material', params: {
      'p_category_id': categoryId,
      'p_title': title.trim(),
      'p_description': description.trim(),
      'p_image_url': imageUrl,
      'p_border_color': borderColor.trim(),
      'p_order': order,
    });
  }

  @override
  Future<String> uploadMaterialImage({required File imageFile}) async {
    try {
      final fileName = _safeFileName(imageFile.path);
      final filePath = 'images/$fileName';

      await client.storage.from(_bucketName).upload(filePath, imageFile);
      return client.storage.from(_bucketName).getPublicUrl(filePath);
    } catch (e) {
      throw Exception('Gagal mengunggah gambar materi: $e');
    }
  }

  @override
  Future<void> updateMaterial({
    required String id,
    required String categoryId,
    required String title,
    required String description,
    String? imageUrl,
    required String borderColor,
    int? order,
  }) async {
    await client.rpc('update_hicode_material', params: {
      'p_id': id,
      'p_category_id': categoryId,
      'p_title': title.trim(),
      'p_description': description.trim(),
      'p_image_url': imageUrl,
      'p_border_color': borderColor.trim(),
      'p_order': order,
    });
  }

  @override
  Future<void> deleteMaterial({required String id}) async {
    await client.rpc('delete_hicode_material', params: {'p_id': id});
  }

  @override
  Future<List<Map<String, dynamic>>> getChaptersByMaterial(
      String materialId) async {
    final response = await client
        .from('hicode_chapters')
        .select(
          'id, material_id, title, content, estimated_read_time, order, created_at, is_quizless',
        )
        .eq('material_id', materialId)
        .order('order');
    return List<Map<String, dynamic>>.from(response);
  }

  @override
  Future<void> createChapter({
    required String materialId,
    required String title,
    required List<dynamic> content,
    int? estimatedReadTime,
    required int order,
    required bool isQuizless,
  }) async {
    await client.from('hicode_chapters').insert({
      'material_id': materialId,
      'title': title,
      'content': content,
      'estimated_read_time': estimatedReadTime,
      'order': order,
      'is_quizless': isQuizless,
    });
  }

  @override
  Future<void> updateChapter({
    required String id,
    String? title,
    List<dynamic>? content,
    int? estimatedReadTime,
    int? order,
    bool? isQuizless,
  }) async {
    final updates = <String, dynamic>{};
    if (title != null) updates['title'] = title;
    if (content != null) updates['content'] = content;
    if (estimatedReadTime != null) {
      updates['estimated_read_time'] = estimatedReadTime;
    }
    if (order != null) updates['order'] = order;
    if (isQuizless != null) updates['is_quizless'] = isQuizless;

    if (updates.isNotEmpty) {
      await client.from('hicode_chapters').update(updates).eq('id', id);
    }
  }

  @override
  Future<void> deleteChapter(String id) async {
    await client.from('hicode_chapters').delete().eq('id', id);
  }

  @override
  Future<void> reorderChapters(
      String materialId, List<String> chapterIds) async {
    await Future.wait([
      for (int i = 0; i < chapterIds.length; i++)
        client
            .from('hicode_chapters')
            .update({'order': i + 1})
            .eq('id', chapterIds[i]),
    ]);
  }

  @override
  Future<void> deleteStorageAssetIfOwned(String publicUrl) async {
    final parsedPath = Uri.tryParse(publicUrl)?.path ?? publicUrl;
    final idx = parsedPath.indexOf(_publicBucketSegment);
    if (idx == -1) return;
    final storagePath =
        Uri.decodeFull(parsedPath.substring(idx + _publicBucketSegment.length));
    if (storagePath.isEmpty) return;
    try {
      await client.storage.from(_bucketName).remove([storagePath]);
    } catch (_) {
      // Best-effort rollback cleanup
    }
  }
}
