import '../../domain/entities/hicode_question.dart';
import 'hicode_option_model.dart'; // Pastikan import benar

class HiCodeQuestionModel extends HiCodeQuestion {
  const HiCodeQuestionModel({
    required super.id,
    required super.questionText,
    super.imageUrl,
    required super.options,
  });

  factory HiCodeQuestionModel.fromMap(Map<String, dynamic> map) {
    // Parsing list opsi dari format RPC baru (array of ROW)
    final optionsList = (map['options'] as List<dynamic>?) ?? const [];
    final options = optionsList
        .whereType<Map>()
        .map((opt) => HiCodeOptionModel.fromMap(Map<String, dynamic>.from(opt)))
        .toList();

    return HiCodeQuestionModel(
      id: map['id']?.toString() ?? '',
      questionText: map['question_text']?.toString() ?? '',
      imageUrl: map['image_url']?.toString(),
      options: options, // Masukkan list opsi yang sudah diparsing
    );
  }
}