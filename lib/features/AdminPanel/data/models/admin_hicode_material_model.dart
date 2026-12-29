import '../../domain/entities/admin_hicode_material.dart';

class AdminHiCodeMaterialModel extends AdminHiCodeMaterial {
  const AdminHiCodeMaterialModel({
    required super.id,
    super.categoryId,
    required super.title,
    super.categoryName,
    super.order = 0,
    required super.chapterCount,
  });

  factory AdminHiCodeMaterialModel.fromMap(Map<String, dynamic> map) {
    return AdminHiCodeMaterialModel(
      id: (map['id'] as String?) ?? '',
      categoryId: map['category_id'] as String?,
      title: (map['title'] as String?) ?? '',
      categoryName: map['category_name'] as String?,
      order: (map['order'] as num?)?.toInt() ?? 0,
      chapterCount: (map['chapter_count'] as num?)?.toInt() ?? 0,
    );
  }
}
