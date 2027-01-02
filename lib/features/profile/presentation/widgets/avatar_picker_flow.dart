import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

typedef AvatarImagePickCallback = Future<File?> Function(ImageSource source);

enum _PhotoConfirmAction { use, retry }

/// Alur pemilihan foto profil sesuai flowchart:
/// Pilih Media (Kamera / Galeri) -> Ambil/Pilih Foto -> Konfirmasi (Ulangi / Gunakan Foto).
class AvatarPickerFlow {
  AvatarPickerFlow._();

  static final ImagePicker _defaultPicker = ImagePicker();

  static Future<File?> pickAndConfirm(
    BuildContext context, {
    AvatarImagePickCallback? pickImage,
  }) async {
    final source = await _showMediaSourceSheet(context);
    if (source == null || !context.mounted) return null;

    final pickerFn = pickImage ?? _pickWithDefaultPicker;

    while (context.mounted) {
      File? pickedFile;
      try {
        pickedFile = await pickerFn(source);
      } catch (_) {
        if (context.mounted) {
          final label = source == ImageSource.camera ? 'kamera' : 'galeri';
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text('Gagal membuka $label.'),
                behavior: SnackBarBehavior.floating,
              ),
            );
        }
        return null;
      }

      if (pickedFile == null || !context.mounted) return null;

      final action = await _showConfirmDialog(
        context,
        file: pickedFile,
        source: source,
      );

      if (action == _PhotoConfirmAction.use) {
        return pickedFile;
      }
      // Bersihkan cache gambar lokal saat user memilih Ulangi/Batal agar tidak menampilkan
      // gambar lama bila kamera/galeri menimpa path file sementara yang sama.
      await ResizeImage(FileImage(pickedFile), width: 320).evict();
      await FileImage(pickedFile).evict();

      if (action != _PhotoConfirmAction.retry) {
        return null;
      }
      // action == retry -> ulangi ambil foto dari media yang sama (Kamera / Galeri)
    }

    return null;
  }

  static Future<File?> _pickWithDefaultPicker(ImageSource source) async {
    final picked = await _defaultPicker.pickImage(
      source: source,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 85,
    );
    if (picked == null) return null;
    return File(picked.path);
  }

  static Future<ImageSource?> _showMediaSourceSheet(BuildContext context) {
    return showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          key: const Key('avatar_media_sheet'),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Pilih Media',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF111827),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Pilih sumber foto untuk foto profil kamu.',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 14),
              _MediaOptionTile(
                key: const Key('avatar_source_camera'),
                icon: Icons.camera_alt_rounded,
                title: 'Kamera',
                subtitle: 'Ambil foto langsung dengan kamera',
                onTap: () => Navigator.of(ctx).pop(ImageSource.camera),
              ),
              const SizedBox(height: 10),
              _MediaOptionTile(
                key: const Key('avatar_source_gallery'),
                icon: Icons.photo_library_rounded,
                title: 'Galeri',
                subtitle: 'Cari foto yang sudah ada di galeri',
                onTap: () => Navigator.of(ctx).pop(ImageSource.gallery),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Future<_PhotoConfirmAction?> _showConfirmDialog(
    BuildContext context, {
    required File file,
    required ImageSource source,
  }) {
    final isCamera = source == ImageSource.camera;
    final title = isCamera ? 'Gunakan Foto Ini?' : 'Foto Sudah Benar?';
    final subtitle = isCamera
        ? 'Periksa hasil foto kamera kamu. Pilih Ulangi jika ingin memotret kembali.'
        : 'Pastikan foto yang kamu pilih dari galeri sudah sesuai.';
    final retryLabel = isCamera ? 'Ulangi' : 'Pilih Ulang';

    return showDialog<_PhotoConfirmAction>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => AlertDialog(
        key: const Key('avatar_confirm_dialog'),
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        contentPadding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
        actionsPadding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 132,
              height: 132,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFEFF6FF),
                border: Border.all(
                  color: const Color(0xFF0175C8),
                  width: 3,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Image(
                image: ResizeImage(FileImage(file), width: 320),
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.person_rounded,
                  size: 56,
                  color: Color(0xFF0175C8),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade600,
                height: 1.4,
              ),
            ),
          ],
        ),
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  key: const Key('avatar_confirm_retry'),
                  onPressed: () =>
                      Navigator.of(ctx).pop(_PhotoConfirmAction.retry),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF374151),
                    side: const BorderSide(color: Color(0xFFD1D5DB)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: Text(retryLabel),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  key: const Key('avatar_confirm_use'),
                  onPressed: () =>
                      Navigator.of(ctx).pop(_PhotoConfirmAction.use),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0175C8),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text('Gunakan Foto'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MediaOptionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MediaOptionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF8FAFC),
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: const Color(0xFF0175C8), size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF111827),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: Color(0xFF9CA3AF),
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
