import '../../domain/entities/hicode_category.dart';

class HiCodeCategoryModel extends HiCodeCategory {
  const HiCodeCategoryModel({
    required super.id,
    required super.name,
    required super.iconUrl,
    super.shortName = '',
    super.description = '',
    super.borderColor = '#0175C8',
    super.order = 0,
    super.totalMaterials = 0,
    super.completedMaterials = 0,
    super.totalChapters = 0,
    super.completedChapters = 0,
    super.totalPracticeQuestions = 0,
  });

  factory HiCodeCategoryModel.fromMap(Map<String, dynamic> map) {
    final name = (map['name'] as String?) ?? '';
    return HiCodeCategoryModel(
      id: (map['id'] as String?) ?? '',
      name: name,
      iconUrl: (map['icon_url'] as String?) ?? '',
      shortName: (map['short_name'] as String?) ?? name,
      description: (map['description'] as String?) ?? '',
      borderColor: (map['border_color'] as String?) ?? '#0175C8',
      order: (map['cat_order'] as num?)?.toInt() ??
          (map['order'] as num?)?.toInt() ??
          0,
      totalMaterials: (map['total_materials'] as num?)?.toInt() ?? 0,
      completedMaterials: (map['completed_materials'] as num?)?.toInt() ?? 0,
      totalChapters: (map['total_chapters'] as num?)?.toInt() ?? 0,
      completedChapters: (map['completed_chapters'] as num?)?.toInt() ?? 0,
      totalPracticeQuestions:
          (map['total_practice_questions'] as num?)?.toInt() ?? 0,
    );
  }
}
