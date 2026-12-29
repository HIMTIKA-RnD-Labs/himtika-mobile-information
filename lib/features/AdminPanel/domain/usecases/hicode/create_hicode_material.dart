import 'dart:io';
import '../../repositories/hicode_management_repository.dart';

class CreateHiCodeMaterial {
  final HiCodeManagementRepository repository;
  CreateHiCodeMaterial(this.repository);

  static final RegExp _hexColorRegex = RegExp(r'^#[0-9A-Fa-f]{6}$');

  Future<void> call({
    required String categoryId,
    required String title,
    required String description,
    File? imageFile,
    required String borderColor,
    int? order,
  }) {
    if (title.trim().isEmpty ||
        description.trim().isEmpty ||
        borderColor.trim().isEmpty) {
      throw Exception('Judul, Deskripsi, dan Warna Border harus diisi.');
    }
    if (!_hexColorRegex.hasMatch(borderColor.trim())) {
      throw Exception('Format Warna Border tidak valid (contoh: #0175C8).');
    }
    return repository.createMaterial(
      categoryId: categoryId,
      title: title,
      description: description,
      imageFile: imageFile,
      borderColor: borderColor.trim(),
      order: order,
    );
  }
}
