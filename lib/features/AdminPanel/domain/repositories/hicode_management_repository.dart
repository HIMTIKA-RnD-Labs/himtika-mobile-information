import 'dart:io';
import 'package:himtika_mobile_information/features/hicode/domain/entities/hicode_category.dart';
import 'package:himtika_mobile_information/features/AdminPanel/domain/entities/admin_hicode_material.dart';
import 'package:himtika_mobile_information/features/AdminPanel/domain/entities/hicode_chapter.dart';

abstract class HiCodeManagementRepository {
  Future<List<HiCodeCategory>> getCategories();
  Future<void> createCategory({
    required String name,
    File? iconFile,
    String description = '',
    String borderColor = '#0175C8',
    String? shortName,
    int? order,
  });
  Future<void> updateCategory({
    required String id,
    required String name,
    File? iconFile,
    String? description,
    String? borderColor,
    String? shortName,
    int? order,
  });
  Future<void> deleteCategory({required String id});

  // --- Materi ---
  Future<List<AdminHiCodeMaterial>> getAdminMaterials({String? categoryId});
  Future<void> createMaterial({
    required String categoryId,
    required String title,
    required String description,
    File? imageFile,
    required String borderColor,
    int? order,
  });
  Future<void> updateMaterial({
    required String id,
    required String categoryId,
    required String title,
    required String description,
    File? imageFile,
    required String borderColor,
    int? order,
  });
  Future<void> deleteMaterial({required String id});

  // --- Chapter ---
  Future<List<HiCodeChapter>> getChaptersByMaterial(String materialId);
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
}
