import 'dart:io';
import '../../repositories/hicode_management_repository.dart';

class UpdateHiCodeCategory {
  final HiCodeManagementRepository repository;
  UpdateHiCodeCategory(this.repository);

  static final RegExp _hexColorRegex = RegExp(r'^#[0-9A-Fa-f]{6}$');

  Future<void> call({
    required String id,
    required String name,
    File? iconFile,
    String? description,
    String? borderColor,
    String? shortName,
    int? order,
  }) {
    if (id.trim().isEmpty || name.trim().isEmpty) {
      throw Exception('ID dan Nama tidak boleh kosong.');
    }
    if (borderColor != null &&
        borderColor.trim().isNotEmpty &&
        !_hexColorRegex.hasMatch(borderColor.trim())) {
      throw Exception('Format warna border tidak valid (contoh: #0175C8).');
    }
    return repository.updateCategory(
      id: id,
      name: name,
      iconFile: iconFile,
      description: description,
      borderColor: borderColor?.trim(),
      shortName: shortName,
      order: order,
    );
  }
}
