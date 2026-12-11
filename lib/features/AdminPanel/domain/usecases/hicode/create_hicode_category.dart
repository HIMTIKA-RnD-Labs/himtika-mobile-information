import 'dart:io';
import '../../repositories/hicode_management_repository.dart';

class CreateHiCodeCategory {
  final HiCodeManagementRepository repository;
  CreateHiCodeCategory(this.repository);

  static final RegExp _hexColorRegex = RegExp(r'^#[0-9A-Fa-f]{6}$');

  Future<void> call({
    required String name,
    File? iconFile,
    String description = '',
    String borderColor = '#0175C8',
    String? shortName,
    int? order,
  }) {
    if (name.trim().isEmpty) {
      throw Exception('Nama kategori tidak boleh kosong.');
    }
    if (!_hexColorRegex.hasMatch(borderColor.trim())) {
      throw Exception('Format warna border tidak valid (contoh: #0175C8).');
    }
    return repository.createCategory(
      name: name,
      iconFile: iconFile,
      description: description,
      borderColor: borderColor.trim(),
      shortName: shortName,
      order: order,
    );
  }
}
