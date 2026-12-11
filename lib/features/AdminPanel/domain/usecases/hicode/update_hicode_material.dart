import 'dart:io';
import '../../repositories/hicode_management_repository.dart';

class UpdateHiCodeMaterial {
  final HiCodeManagementRepository repository;
  UpdateHiCodeMaterial(this.repository);

  static final RegExp _hexColorRegex = RegExp(r'^#[0-9A-Fa-f]{6}$');

  Future<void> call({
    required String id,
    required String categoryId,
    required String title,
    required String description,
    File? imageFile,
    required String borderColor,
    int? order,
  }) {
    if (id.trim().isEmpty ||
        title.trim().isEmpty ||
        description.trim().isEmpty ||
        borderColor.trim().isEmpty) {
      throw Exception(
          'ID, Judul, Deskripsi, dan Warna Border tidak boleh kosong.');
    }
    if (!_hexColorRegex.hasMatch(borderColor.trim())) {
      throw Exception('Format Warna Border tidak valid (contoh: #0175C8).');
    }

    return repository.updateMaterial(
      id: id,
      categoryId: categoryId,
      title: title,
      description: description,
      imageFile: imageFile,
      borderColor: borderColor.trim(),
      order: order,
    );
  }
}
