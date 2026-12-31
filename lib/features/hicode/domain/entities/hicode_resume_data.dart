import 'package:equatable/equatable.dart';

class HiCodeResumeData extends Equatable {
  final String chapterId;
  final String? materialId;
  final String? materialTitle;
  final String? chapterTitle;
  final int slideIndex;
  final int totalSlides;
  final DateTime updatedAt;

  const HiCodeResumeData({
    required this.chapterId,
    this.materialId,
    this.materialTitle,
    this.chapterTitle,
    required this.slideIndex,
    this.totalSlides = 0,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'chapterId': chapterId,
      'materialId': materialId,
      'materialTitle': materialTitle,
      'chapterTitle': chapterTitle,
      'slideIndex': slideIndex,
      'totalSlides': totalSlides,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory HiCodeResumeData.fromJson(Map<String, dynamic> json) {
    final rawSlide = (json['slideIndex'] as num?)?.toInt() ?? 0;
    final rawTotal = (json['totalSlides'] as num?)?.toInt() ?? 0;
    final rawUpdated = json['updatedAt']?.toString();

    return HiCodeResumeData(
      chapterId: json['chapterId']?.toString() ?? '',
      materialId: json['materialId']?.toString(),
      materialTitle: json['materialTitle']?.toString(),
      chapterTitle: json['chapterTitle']?.toString(),
      slideIndex: rawSlide < 0 ? 0 : rawSlide,
      totalSlides: rawTotal < 0 ? 0 : rawTotal,
      updatedAt: (rawUpdated != null ? DateTime.tryParse(rawUpdated) : null) ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  String get slideLabel =>
      totalSlides > 0 ? 'Slide ${slideIndex + 1}/$totalSlides' : 'Slide ${slideIndex + 1}';

  String get displaySubtitle {
    final material = materialTitle?.trim() ?? '';
    final chapter = chapterTitle?.trim() ?? '';

    if (material.isNotEmpty && chapter.isNotEmpty) {
      return '$material\n$chapter ($slideLabel)';
    }
    if (material.isNotEmpty) {
      return '$material\n$slideLabel';
    }
    if (chapter.isNotEmpty) {
      return '$chapter ($slideLabel)';
    }
    return 'Lanjutkan materi terakhirmu ($slideLabel).';
  }

  @override
  List<Object?> get props => [
        chapterId,
        materialId,
        materialTitle,
        chapterTitle,
        slideIndex,
        totalSlides,
        updatedAt,
      ];
}
