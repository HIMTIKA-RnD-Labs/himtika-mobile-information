import '../../domain/entities/hicode_option.dart';

class HiCodeOptionModel extends HiCodeOption {
  const HiCodeOptionModel({
    required super.id,
    required super.optionText,
    super.imageUrl,
  });

  factory HiCodeOptionModel.fromMap(Map<String, dynamic> map) {
    // Cek format map dari RPC baru (ROW type)
    final rawRow = map['row'];
    final Map<String, dynamic> optionData =
        rawRow is Map ? Map<String, dynamic>.from(rawRow) : map;

    return HiCodeOptionModel(
      id: optionData['id']?.toString() ?? '',
      optionText: optionData['option_text']?.toString() ?? '',
      imageUrl: optionData['image_url']?.toString(),
    );
  }
}