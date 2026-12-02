import '../../domain/entities/hicode_category_detail.dart';
import 'hicode_material_model.dart';

class HiCodeCategoryDetailModel extends HiCodeCategoryDetail {
  const HiCodeCategoryDetailModel({
    required super.id,
    required super.name,
    super.shortName = '',
    super.description = '',
    super.iconUrl = '',
    super.borderColor = '#0175C8',
    super.materials = const [],
    super.allMaterialsComplete = false,
    super.canTakeExamToday = false,
    super.nextExamAvailableAt,
    super.examQuestionCount = 0,
  });

  factory HiCodeCategoryDetailModel.fromMap(Map<String, dynamic> map) {
    final name = (map['name'] as String?) ?? '';
    final nextExamAtString = map['next_exam_available_at'] as String?;

    final materials = (map['materials'] as List? ?? [])
        .whereType<Map>()
        .map((item) =>
            HiCodeMaterialModel.fromMap(Map<String, dynamic>.from(item)))
        .toList();

    return HiCodeCategoryDetailModel(
      id: (map['id'] as String?) ?? '',
      name: name,
      shortName: (map['short_name'] as String?) ?? name,
      description: (map['description'] as String?) ?? '',
      iconUrl: (map['icon_url'] as String?) ?? '',
      borderColor: (map['border_color'] as String?) ?? '#0175C8',
      materials: materials,
      allMaterialsComplete: (map['all_materials_complete'] as bool?) ?? false,
      canTakeExamToday: (map['can_take_exam_today'] as bool?) ?? false,
      nextExamAvailableAt: nextExamAtString != null
          ? DateTime.tryParse(nextExamAtString)
          : null,
      examQuestionCount: (map['exam_question_count'] as num?)?.toInt() ?? 0,
    );
  }
}
