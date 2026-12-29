import 'package:equatable/equatable.dart';
import 'hicode_material.dart';

class HiCodeCategoryDetail extends Equatable {
  final String id;
  final String name;
  final String shortName;
  final String description;
  final String iconUrl;
  final String borderColor;
  final List<HiCodeMaterial> materials;
  final bool allMaterialsComplete;
  final bool canTakeExamToday;
  final DateTime? nextExamAvailableAt;
  final int examQuestionCount;

  const HiCodeCategoryDetail({
    required this.id,
    required this.name,
    this.shortName = '',
    this.description = '',
    this.iconUrl = '',
    this.borderColor = '#0175C8',
    this.materials = const [],
    this.allMaterialsComplete = false,
    this.canTakeExamToday = false,
    this.nextExamAvailableAt,
    this.examQuestionCount = 0,
  });

  String get displayShortName => shortName.isNotEmpty ? shortName : name;

  @override
  List<Object?> get props => [
        id,
        name,
        shortName,
        description,
        iconUrl,
        borderColor,
        materials,
        allMaterialsComplete,
        canTakeExamToday,
        nextExamAvailableAt,
        examQuestionCount,
      ];
}
