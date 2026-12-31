import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:himtika_mobile_information/core/injection_container.dart';
import 'package:himtika_mobile_information/features/AdminPanel/presentation/bloc/category_management/category_management_bloc.dart';
import 'package:himtika_mobile_information/features/hicode/domain/entities/hicode_category.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/utils/hicode_ui_helpers.dart';

class CategoryManagementScreen extends StatelessWidget {
  const CategoryManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<CategoryManagementBloc>()..add(LoadCategories()),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Kelola Bidang (Kategori)'),
          backgroundColor: const Color(0xFF0175C8),
          foregroundColor: Colors.white,
        ),
        body: BlocConsumer<CategoryManagementBloc, CategoryManagementState>(
          listener: (context, state) {
            if (state.status == CategoryManagementStatus.failure &&
                state.errorMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.errorMessage!),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
          builder: (context, state) {
            if (state.status == CategoryManagementStatus.loading &&
                state.categories.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.categories.isEmpty) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    'Belum ada bidang. Tekan tombol + untuk menambah.',
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }
            return Stack(
              children: [
                RefreshIndicator(
                  onRefresh: () async {
                    context
                        .read<CategoryManagementBloc>()
                        .add(LoadCategories());
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                    itemCount: state.categories.length,
                    itemBuilder: (context, index) {
                      final category = state.categories[index];
                      return _buildCategoryCard(
                        context,
                        category: category,
                        onEdit: () => _showModifyCategoryDialog(
                          context,
                          category: category,
                        ),
                        onDelete: () =>
                            _showDeleteConfirmationDialog(context, category),
                      );
                    },
                  ),
                ),
                if (state.status == CategoryManagementStatus.loading &&
                    state.categories.isNotEmpty)
                  Container(
                    color: Colors.black.withValues(alpha: 0.2),
                    child: const Center(child: CircularProgressIndicator()),
                  ),
              ],
            );
          },
        ),
        floatingActionButton: Builder(
          builder: (context) => FloatingActionButton(
            onPressed: () => _showModifyCategoryDialog(context),
            backgroundColor: const Color(0xFF0175C8),
            child: const Icon(Icons.add, color: Colors.white),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryCard(
    BuildContext context, {
    required HiCodeCategory category,
    required VoidCallback onEdit,
    required VoidCallback onDelete,
  }) {
    final themeColor = parseHiCodeColor(category.borderColor);

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: themeColor.withValues(alpha: 0.55), width: 1.5),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        leading: HiCodeCategoryIconBox(
          categoryName: category.name,
          iconUrl: category.iconUrl,
          themeColor: themeColor,
          size: 48,
          filled: true,
          borderRadius: 12,
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                category.name,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: themeColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '#${category.order}',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: themeColor,
                ),
              ),
            ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              'Label: ${category.displayShortName} • Warna: ${category.borderColor}',
              style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
            ),
            if (category.description.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                category.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
              ),
            ],
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(Icons.edit, color: Colors.blue.shade700),
              tooltip: 'Edit Bidang',
              onPressed: onEdit,
            ),
            IconButton(
              icon: Icon(Icons.delete_outline, color: Colors.red.shade700),
              tooltip: 'Hapus Bidang',
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }

  void _showModifyCategoryDialog(
    BuildContext context, {
    HiCodeCategory? category,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return BlocProvider.value(
          value: BlocProvider.of<CategoryManagementBloc>(context),
          child: _ModifyCategoryDialog(category: category),
        );
      },
    );
  }

  /// Konfirmasi hapus dengan proteksi ketik ulang nama bidang (mencegah cascade delete tak sengaja).
  void _showDeleteConfirmationDialog(
    BuildContext context,
    HiCodeCategory category,
  ) {
    final bloc = context.read<CategoryManagementBloc>();
    showDialog(
      context: context,
      builder: (dialogContext) => _ConfirmDeleteCategoryDialog(
        category: category,
        onConfirm: () => bloc.add(DeleteCategoryPressed(id: category.id)),
      ),
    );
  }
}

class _ConfirmDeleteCategoryDialog extends StatefulWidget {
  final HiCodeCategory category;
  final VoidCallback onConfirm;

  const _ConfirmDeleteCategoryDialog({
    required this.category,
    required this.onConfirm,
  });

  @override
  State<_ConfirmDeleteCategoryDialog> createState() =>
      _ConfirmDeleteCategoryDialogState();
}

class _ConfirmDeleteCategoryDialogState
    extends State<_ConfirmDeleteCategoryDialog> {
  final _confirmController = TextEditingController();
  bool _isMatch = false;

  @override
  void dispose() {
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: Colors.red),
          SizedBox(width: 8),
          Expanded(child: Text('Hapus Bidang Permanen')),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'PERINGATAN: Menghapus bidang "${widget.category.name}" akan menghapus SEMUA materi, chapter, dan progres belajar user di dalamnya secara permanen.',
            style: const TextStyle(fontSize: 13.5, height: 1.4),
          ),
          const SizedBox(height: 14),
          Text(
            'Ketik ulang "${widget.category.name}" untuk konfirmasi:',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _confirmController,
            onChanged: (value) {
              setState(() {
                _isMatch = value.trim() == widget.category.name.trim();
              });
            },
            decoration: InputDecoration(
              hintText: widget.category.name,
              border: const OutlineInputBorder(),
              isDense: true,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          onPressed: _isMatch
              ? () {
                  widget.onConfirm();
                  Navigator.of(context).pop();
                }
              : null,
          child: const Text(
            'Hapus Permanen',
            style: TextStyle(color: Colors.white),
          ),
        ),
      ],
    );
  }
}

class _ModifyCategoryDialog extends StatefulWidget {
  final HiCodeCategory? category;
  const _ModifyCategoryDialog({this.category});

  @override
  State<_ModifyCategoryDialog> createState() => _ModifyCategoryDialogState();
}

class _ModifyCategoryDialogState extends State<_ModifyCategoryDialog> {
  static final RegExp _hexRegex = RegExp(r'^#[0-9A-Fa-f]{6}$');

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _shortNameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _borderColorController = TextEditingController();
  final _orderController = TextEditingController();

  File? _selectedIconFile;
  final ImagePicker _picker = ImagePicker();

  bool get isEditing => widget.category != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      final cat = widget.category!;
      _nameController.text = cat.name;
      _shortNameController.text = cat.shortName;
      _descriptionController.text = cat.description;
      _borderColorController.text =
          _hexRegex.hasMatch(cat.borderColor) ? cat.borderColor : '#0175C8';
      _orderController.text = cat.order > 0 ? cat.order.toString() : '';
    } else {
      _borderColorController.text = '#0175C8';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _shortNameController.dispose();
    _descriptionController.dispose();
    _borderColorController.dispose();
    _orderController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (pickedFile != null && mounted) {
      setState(() {
        _selectedIconFile = File(pickedFile.path);
      });
    }
  }

  void _onSavePressed() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final bloc = context.read<CategoryManagementBloc>();
    final parsedOrder = int.tryParse(_orderController.text.trim());

    if (isEditing) {
      bloc.add(UpdateCategorySubmitted(
        id: widget.category!.id,
        name: _nameController.text.trim(),
        iconFile: _selectedIconFile,
        shortName: _shortNameController.text.trim(),
        description: _descriptionController.text.trim(),
        borderColor: _borderColorController.text.trim().toUpperCase(),
        order: parsedOrder,
      ));
    } else {
      bloc.add(AddCategorySubmitted(
        name: _nameController.text.trim(),
        iconFile: _selectedIconFile,
        shortName: _shortNameController.text.trim(),
        description: _descriptionController.text.trim(),
        borderColor: _borderColorController.text.trim().toUpperCase(),
        order: parsedOrder,
      ));
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final previewColor = parseHiCodeColor(_borderColorController.text);

    return AlertDialog(
      title: Text(isEditing ? 'Edit Bidang' : 'Tambah Bidang Baru'),
      content: SizedBox(
        width: MediaQuery.of(context).size.width * 0.9,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Bidang',
                    hintText: 'Contoh: Web Development',
                    border: OutlineInputBorder(),
                  ),
                  validator: (val) => (val?.trim().isEmpty ?? true)
                      ? 'Nama bidang wajib diisi'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _shortNameController,
                  decoration: const InputDecoration(
                    labelText: 'Label Singkat (Opsional)',
                    hintText: 'Contoh: Web Dev',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Deskripsi Bidang',
                    hintText: 'Ringkasan jalur pembelajaran bidang ini...',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: _borderColorController,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          labelText: 'Warna Tema (Hex)',
                          hintText: '#0175C8',
                          border: const OutlineInputBorder(),
                          prefixIcon: Padding(
                            padding: const EdgeInsets.all(10),
                            child: CircleAvatar(
                              radius: 10,
                              backgroundColor: previewColor,
                            ),
                          ),
                        ),
                        validator: (val) {
                          final trimmed = val?.trim() ?? '';
                          if (!_hexRegex.hasMatch(trimmed)) {
                            return 'Gunakan format #RRGGBB';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _orderController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Urutan',
                          hintText: '1',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  'Ikon Custom (Opsional)',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 96,
                  width: 96,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade400),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(13),
                    child: _selectedIconFile != null
                        ? Image.file(
                            _selectedIconFile!,
                            fit: BoxFit.cover,
                            cacheWidth: 288,
                          )
                        : HiCodeCategoryIconBox(
                            categoryName: _nameController.text.isNotEmpty
                                ? _nameController.text
                                : (widget.category?.name ?? ''),
                            iconUrl: widget.category?.iconUrl,
                            themeColor: previewColor,
                            size: 96,
                            filled: true,
                            borderRadius: 13,
                          ),
                  ),
                ),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: _pickImage,
                  icon: const Icon(Icons.upload_file),
                  label: Text(isEditing ? 'Ganti Ikon' : 'Unggah Ikon Custom'),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Jika tidak mengunggah gambar, aplikasi otomatis memakai logo SVG bawaan.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11.5, color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: _onSavePressed,
          child: Text(isEditing ? 'Simpan' : 'Tambah'),
        ),
      ],
    );
  }
}
