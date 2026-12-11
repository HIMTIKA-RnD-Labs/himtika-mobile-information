import 'package:equatable/equatable.dart';

class AdminHiCodeMaterial extends Equatable {
  final String id;
  final String? categoryId;
  final String title;
  final String? categoryName;
  final int order;
  final int chapterCount;

  const AdminHiCodeMaterial({
    required this.id,
    this.categoryId,
    required this.title,
    this.categoryName,
    this.order = 0,
    required this.chapterCount,
  });

  @override
  List<Object?> get props =>
      [id, categoryId, title, categoryName, order, chapterCount];
}
