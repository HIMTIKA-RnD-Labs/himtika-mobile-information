import 'package:equatable/equatable.dart';

class HiCodeCategory extends Equatable {
  final String id;
  final String name;
  final String iconUrl;
  final String shortName;
  final String description;
  final String borderColor;
  final int order;
  final int totalMaterials;
  final int completedMaterials;
  final int totalChapters;
  final int completedChapters;
  final int totalPracticeQuestions;

  const HiCodeCategory({
    required this.id,
    required this.name,
    required this.iconUrl,
    this.shortName = '',
    this.description = '',
    this.borderColor = '#0175C8',
    this.order = 0,
    this.totalMaterials = 0,
    this.completedMaterials = 0,
    this.totalChapters = 0,
    this.completedChapters = 0,
    this.totalPracticeQuestions = 0,
  });

  String get displayShortName => shortName.isNotEmpty ? shortName : name;

  @override
  List<Object?> get props => [
        id,
        name,
        iconUrl,
        shortName,
        description,
        borderColor,
        order,
        totalMaterials,
        completedMaterials,
        totalChapters,
        completedChapters,
        totalPracticeQuestions,
      ];
}
