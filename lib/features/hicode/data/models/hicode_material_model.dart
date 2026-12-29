import '../../domain/entities/hicode_material.dart';

class HiCodeMaterialModel extends HiCodeMaterial {
  const HiCodeMaterialModel({
    required super.id,
    super.categoryId,
    required super.title,
    super.shortTitle = '',
    super.description = '',
    super.imageUrl,
    super.borderColor,
    super.order = 0,
    required super.totalChapters,
    required super.completedChapters,
    super.finalPracticeCount = 0,
    super.isCompleted = false,
  });

  factory HiCodeMaterialModel.fromMap(Map<String, dynamic> map) {
    final title = (map['title'] as String?) ?? '';
    return HiCodeMaterialModel(
      id: (map['id'] as String?) ?? '',
      categoryId: map['category_id'] as String?,
      title: title,
      shortTitle: (map['short_title'] as String?) ?? title,
      description: (map['description'] as String?) ?? '',
      imageUrl: map['image_url'] as String?,
      borderColor: map['border_color'] as String?,
      order: (map['mat_order'] as num?)?.toInt() ??
          (map['order'] as num?)?.toInt() ??
          0,
      totalChapters: (map['total_chapters'] as num?)?.toInt() ?? 0,
      completedChapters: (map['completed_chapters'] as num?)?.toInt() ?? 0,
      finalPracticeCount: (map['final_practice_count'] as num?)?.toInt() ?? 0,
      isCompleted: (map['is_completed'] as bool?) ?? false,
    );
  }
}
