import 'package:equatable/equatable.dart';

class HiCodeMaterial extends Equatable {
  final String id;
  final String? categoryId;
  final String title;
  final String shortTitle;
  final String description;
  final String? imageUrl;
  final String? borderColor;
  final int order;
  final int totalChapters;
  final int completedChapters;
  final int finalPracticeCount;
  final bool isCompleted;

  const HiCodeMaterial({
    required this.id,
    this.categoryId,
    required this.title,
    this.shortTitle = '',
    this.description = '',
    this.imageUrl,
    this.borderColor,
    this.order = 0,
    required this.totalChapters,
    required this.completedChapters,
    this.finalPracticeCount = 0,
    this.isCompleted = false,
  });

  String get displayShortTitle => shortTitle.isNotEmpty ? shortTitle : title;

  @override
  List<Object?> get props => [
        id,
        categoryId,
        title,
        shortTitle,
        description,
        imageUrl,
        borderColor,
        order,
        totalChapters,
        completedChapters,
        finalPracticeCount,
        isCompleted,
      ];
}
