import 'dart:io';
import 'package:himtika_mobile_information/features/AdminPanel/data/models/admin_hicode_material_model.dart';
import 'package:himtika_mobile_information/features/AdminPanel/data/models/hicode_chapter_model.dart';
import 'package:himtika_mobile_information/features/AdminPanel/domain/entities/admin_hicode_material.dart';
import 'package:himtika_mobile_information/features/AdminPanel/domain/entities/hicode_chapter.dart';
import 'package:himtika_mobile_information/features/hicode/data/models/hicode_category_model.dart';
import 'package:himtika_mobile_information/features/hicode/domain/entities/hicode_category.dart';
import 'package:himtika_mobile_information/features/AdminPanel/domain/repositories/hicode_management_repository.dart';
import 'package:himtika_mobile_information/features/AdminPanel/data/datasources/hicode_management_remote_datasource.dart';

class HiCodeManagementRepositoryImpl implements HiCodeManagementRepository {
  final HiCodeManagementRemoteDatasource remoteDatasource;

  HiCodeManagementRepositoryImpl({required this.remoteDatasource});

  @override
  Future<List<HiCodeCategory>> getCategories() async {
    final data = await remoteDatasource.getCategories();
    return data.map((map) => HiCodeCategoryModel.fromMap(map)).toList();
  }

  @override
  Future<void> createCategory({
    required String name,
    File? iconFile,
    String description = '',
    String borderColor = '#0175C8',
    String? shortName,
    int? order,
  }) async {
    String iconUrl = '';
    if (iconFile != null) {
      iconUrl = await remoteDatasource.uploadIcon(iconFile: iconFile);
    }
    try {
      await remoteDatasource.createCategory(
        name: name,
        iconUrl: iconUrl,
        description: description,
        borderColor: borderColor,
        shortName: shortName,
        order: order,
      );
    } catch (_) {
      if (iconUrl.isNotEmpty) {
        await remoteDatasource.deleteStorageAssetIfOwned(iconUrl);
      }
      rethrow;
    }
  }

  @override
  Future<void> updateCategory({
    required String id,
    required String name,
    File? iconFile,
    String? description,
    String? borderColor,
    String? shortName,
    int? order,
  }) async {
    String? newIconUrl;
    if (iconFile != null) {
      newIconUrl = await remoteDatasource.uploadIcon(iconFile: iconFile);
    }
    try {
      await remoteDatasource.updateCategory(
        id: id,
        name: name,
        iconUrl: newIconUrl,
        description: description,
        borderColor: borderColor,
        shortName: shortName,
        order: order,
      );
    } catch (_) {
      if (newIconUrl != null && newIconUrl.isNotEmpty) {
        await remoteDatasource.deleteStorageAssetIfOwned(newIconUrl);
      }
      rethrow;
    }
  }

  @override
  Future<void> deleteCategory({required String id}) {
    return remoteDatasource.deleteCategory(id: id);
  }

  @override
  Future<List<AdminHiCodeMaterial>> getAdminMaterials({
    String? categoryId,
  }) async {
    final data =
        await remoteDatasource.getAdminMaterials(categoryId: categoryId);
    return data.map((map) => AdminHiCodeMaterialModel.fromMap(map)).toList();
  }

  @override
  Future<void> createMaterial({
    required String categoryId,
    required String title,
    required String description,
    File? imageFile,
    required String borderColor,
    int? order,
  }) async {
    String imageUrl = '';
    if (imageFile != null) {
      imageUrl = await remoteDatasource.uploadMaterialImage(
        imageFile: imageFile,
      );
    }
    try {
      await remoteDatasource.createMaterial(
        categoryId: categoryId,
        title: title,
        description: description,
        imageUrl: imageUrl,
        borderColor: borderColor,
        order: order,
      );
    } catch (_) {
      if (imageUrl.isNotEmpty) {
        await remoteDatasource.deleteStorageAssetIfOwned(imageUrl);
      }
      rethrow;
    }
  }

  @override
  Future<void> updateMaterial({
    required String id,
    required String categoryId,
    required String title,
    required String description,
    File? imageFile,
    required String borderColor,
    int? order,
  }) async {
    String? newImageUrl;
    if (imageFile != null) {
      newImageUrl = await remoteDatasource.uploadMaterialImage(
        imageFile: imageFile,
      );
    }
    try {
      await remoteDatasource.updateMaterial(
        id: id,
        categoryId: categoryId,
        title: title,
        description: description,
        imageUrl: newImageUrl,
        borderColor: borderColor,
        order: order,
      );
    } catch (_) {
      if (newImageUrl != null && newImageUrl.isNotEmpty) {
        await remoteDatasource.deleteStorageAssetIfOwned(newImageUrl);
      }
      rethrow;
    }
  }

  @override
  Future<void> deleteMaterial({required String id}) {
    return remoteDatasource.deleteMaterial(id: id);
  }

  @override
  Future<List<HiCodeChapter>> getChaptersByMaterial(String materialId) async {
    final data = await remoteDatasource.getChaptersByMaterial(materialId);
    return data.map((map) => HiCodeChapterModel.fromMap(map)).toList();
  }

  @override
  Future<void> createChapter({
    required String materialId,
    required String title,
    required List<dynamic> content,
    int? estimatedReadTime,
    required int order,
    required bool isQuizless,
  }) {
    return remoteDatasource.createChapter(
      materialId: materialId,
      title: title,
      content: content,
      estimatedReadTime: estimatedReadTime,
      order: order,
      isQuizless: isQuizless,
    );
  }

  @override
  Future<void> updateChapter({
    required String id,
    String? title,
    List<dynamic>? content,
    int? estimatedReadTime,
    int? order,
    bool? isQuizless,
  }) {
    return remoteDatasource.updateChapter(
      id: id,
      title: title,
      content: content,
      estimatedReadTime: estimatedReadTime,
      order: order,
      isQuizless: isQuizless,
    );
  }

  @override
  Future<void> deleteChapter(String id) {
    return remoteDatasource.deleteChapter(id);
  }

  @override
  Future<void> reorderChapters(String materialId, List<String> chapterIds) {
    return remoteDatasource.reorderChapters(materialId, chapterIds);
  }
}
