import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:himtika_mobile_information/core/injection_container.dart';
import 'package:himtika_mobile_information/features/AdminPanel/domain/entities/admin_hicode_material.dart';
import 'package:himtika_mobile_information/features/AdminPanel/presentation/bloc/material_management/material_management_bloc.dart';
import 'package:himtika_mobile_information/features/hicode/domain/entities/hicode_category.dart';
import 'package:himtika_mobile_information/features/AdminPanel/presentation/pages/hicode/chapter_management_screen.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/utils/hicode_ui_helpers.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MaterialManagementScreen extends StatelessWidget {
  const MaterialManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<MaterialManagementBloc>()..add(LoadAdminMaterials()),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Kelola Materi'),
          backgroundColor: const Color(0xFF0175C8),
          foregroundColor: Colors.white,
        ),
        body: BlocConsumer<MaterialManagementBloc, MaterialManagementState>(
          listener: (context, state) {
            if (state.status == MaterialManagementStatus.failure &&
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
            if (state.status == MaterialManagementStatus.loading &&
                state.materials.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            final displayedMaterials = state.filteredMaterials;

            return Stack(
              children: [
                Column(
                  children: [
                    if (state.categories.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                        child: DropdownButtonFormField<String?>(
                          value: state.categories
                                  .any((c) => c.id == state.selectedCategoryId)
                              ? state.selectedCategoryId
                              : null,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: 'Filter Bidang',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            isDense: true,
                          ),
                          items: [
                            const DropdownMenuItem<String?>(
                              value: null,
                              child: Text(
                                'Semua Bidang',
                                style: TextStyle(fontStyle: FontStyle.italic),
                              ),
                            ),
                            ...state.categories.map(
                              (cat) => DropdownMenuItem<String?>(
                                value: cat.id,
                                child: Text(
                                  cat.name,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                          onChanged: (value) {
                            context
                                .read<MaterialManagementBloc>()
                                .add(MaterialCategoryFilterChanged(value));
                          },
                        ),
                      ),
                    Expanded(
                      child: displayedMaterials.isEmpty
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Text(
                                  state.selectedCategoryId == null
                                      ? 'Belum ada materi. Tekan tombol + untuk menambah.'
                                      : 'Belum ada materi pada bidang ini.',
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            )
                          : RefreshIndicator(
                              onRefresh: () async {
                                context
                                    .read<MaterialManagementBloc>()
                                    .add(LoadAdminMaterials());
                              },
                              child: ListView.builder(
                                padding:
                                    const EdgeInsets.fromLTRB(16, 10, 16, 88),
                                itemCount: displayedMaterials.length,
                                itemBuilder: (context, index) {
                                  final material = displayedMaterials[index];
                                  return _buildMaterialCard(
                                    context,
                                    material: material,
                                    onEdit: () => _showModifyMaterialDialog(
                                      context,
                                      state.categories,
                                      material: material,
                                    ),
                                    onDelete: () =>
                                        _showDeleteConfirmationDialog(
                                      context,
                                      material,
                                    ),
                                  );
                                },
                              ),
                            ),
                    ),
                  ],
                ),
                if (state.status == MaterialManagementStatus.loading &&
                    state.materials.isNotEmpty)
                  Container(
                    color: Colors.black.withValues(alpha: 0.25),
                    child: const Center(child: CircularProgressIndicator()),
                  ),
              ],
            );
          },
        ),
        floatingActionButton: Builder(
          builder: (context) => FloatingActionButton(
            onPressed: () {
              final state = context.read<MaterialManagementBloc>().state;
              if (state.status == MaterialManagementStatus.success ||
                  state.materials.isNotEmpty) {
                if (state.categories.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Buat bidang terlebih dahulu sebelum menambah materi.',
                      ),
                      backgroundColor: Colors.orange,
                    ),
                  );
                  return;
                }
                _showModifyMaterialDialog(
                  context,
                  state.categories,
                  initialCategoryId: state.selectedCategoryId,
                );
              }
            },
            backgroundColor: const Color(0xFF0175C8),
            child: const Icon(Icons.add, color: Colors.white),
          ),
        ),
      ),
    );
  }

  Widget _buildMaterialCard(
    BuildContext context, {
    required AdminHiCodeMaterial material,
    required VoidCallback onEdit,
    required VoidCallback onDelete,
  }) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: HiCodeMaterialIconBox(
          materialTitle: material.title,
          themeColor: const Color(0xFF0175C8),
          size: 44,
          borderRadius: 10,
        ),
        title: Text(
          material.title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5),
        ),
        subtitle: Text(
          'Bidang: ${material.categoryName ?? "N/A"} • Urutan #${material.order} • ${material.chapterCount} Chapter',
          style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Tooltip(
              message: 'Edit Info Materi',
              child: IconButton(
                icon: Icon(Icons.edit_note, color: Colors.blue.shade700),
                onPressed: onEdit,
              ),
            ),
            Tooltip(
              message: 'Kelola Chapter',
              child: IconButton(
                icon: Icon(Icons.list_alt, color: Colors.green.shade700),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChapterManagementScreen(
                        materialId: material.id,
                        materialTitle: material.title,
                      ),
                    ),
                  );
                },
              ),
            ),
            Tooltip(
              message: 'Hapus Materi',
              child: IconButton(
                icon: Icon(Icons.delete_outline, color: Colors.red.shade700),
                onPressed: onDelete,
              ),
            ),
          ],
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ChapterManagementScreen(
                materialId: material.id,
                materialTitle: material.title,
              ),
            ),
          );
        },
      ),
    );
  }

  void _showModifyMaterialDialog(
    BuildContext context,
    List<HiCodeCategory> categories, {
    AdminHiCodeMaterial? material,
    String? initialCategoryId,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return BlocProvider.value(
          value: BlocProvider.of<MaterialManagementBloc>(context),
          child: _ModifyMaterialDialog(
            material: material,
            categories: categories,
            initialCategoryId: initialCategoryId,
          ),
        );
      },
    );
  }

  /// Proteksi konfirmasi ketik ulang nama materi sebelum hapus permanen.
  void _showDeleteConfirmationDialog(
    BuildContext context,
    AdminHiCodeMaterial material,
  ) {
    final bloc = context.read<MaterialManagementBloc>();
    showDialog(
      context: context,
      builder: (dialogContext) => _ConfirmDeleteMaterialDialog(
        material: material,
        onConfirm: () => bloc.add(DeleteMaterialPressed(id: material.id)),
      ),
    );
  }
}

class _ConfirmDeleteMaterialDialog extends StatefulWidget {
  final AdminHiCodeMaterial material;
  final VoidCallback onConfirm;

  const _ConfirmDeleteMaterialDialog({
    required this.material,
    required this.onConfirm,
  });

  @override
  State<_ConfirmDeleteMaterialDialog> createState() =>
      _ConfirmDeleteMaterialDialogState();
}

class _ConfirmDeleteMaterialDialogState
    extends State<_ConfirmDeleteMaterialDialog> {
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
          Expanded(child: Text('Hapus Materi Permanen')),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'PERINGATAN: Menghapus materi "${widget.material.title}" (${widget.material.chapterCount} chapter) akan menghapus seluruh chapter, kuis, dan progres user di materi ini.',
            style: const TextStyle(fontSize: 13.5, height: 1.4),
          ),
          const SizedBox(height: 14),
          Text(
            'Ketik ulang "${widget.material.title}" untuk konfirmasi:',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _confirmController,
            onChanged: (value) {
              setState(() {
                _isMatch = value.trim() == widget.material.title.trim();
              });
            },
            decoration: InputDecoration(
              hintText: widget.material.title,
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

class _ModifyMaterialDialog extends StatefulWidget {
  final AdminHiCodeMaterial? material;
  final List<HiCodeCategory> categories;
  final String? initialCategoryId;

  const _ModifyMaterialDialog({
    this.material,
    required this.categories,
    this.initialCategoryId,
  });

  @override
  State<_ModifyMaterialDialog> createState() => _ModifyMaterialDialogState();
}

class _ModifyMaterialDialogState extends State<_ModifyMaterialDialog> {
  static final RegExp _hexRegex = RegExp(r'^#[0-9A-Fa-f]{6}$');

  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _borderColorController = TextEditingController();
  final _orderController = TextEditingController();

  String? _selectedCategoryId;
  File? _selectedImageFile;
  String? _existingImageUrl;
  final ImagePicker _picker = ImagePicker();
  bool _isLoadingDetails = false;

  bool get isEditing => widget.material != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      _orderController.text =
          widget.material!.order > 0 ? widget.material!.order.toString() : '';
      _fetchMaterialDetailsForEdit();
    } else {
      _borderColorController.text = '#0175C8';
      _selectedCategoryId = widget.initialCategoryId;
    }
  }

  Future<void> _fetchMaterialDetailsForEdit() async {
    if (widget.material == null) return;

    setState(() => _isLoadingDetails = true);

    try {
      final client = sl<SupabaseClient>();
      final data = await client.rpc('get_material_details', params: {
        'p_material_id': widget.material!.id,
      });

      if (mounted && data is Map) {
        final rawBorder = (data['border_color'] as String?) ?? '';
        setState(() {
          _titleController.text =
              (data['title'] as String?) ?? widget.material!.title;
          _descriptionController.text = (data['description'] as String?) ?? '';
          _borderColorController.text =
              _hexRegex.hasMatch(rawBorder.trim()) ? rawBorder.trim() : '#0175C8';
          _selectedCategoryId =
              (data['category_id'] as String?) ?? widget.material!.categoryId;
          _existingImageUrl = data['image_url'] as String?;
          _isLoadingDetails = false;
        });
      } else if (mounted) {
        setState(() => _isLoadingDetails = false);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingDetails = false;
          _titleController.text = widget.material!.title;
          _borderColorController.text = '#0175C8';
          _selectedCategoryId = widget.material!.categoryId ??
              widget.categories
                  .firstWhere(
                    (c) => c.name == widget.material!.categoryName,
                    orElse: () =>
                        const HiCodeCategory(id: '', name: '', iconUrl: ''),
                  )
                  .id;
          if (_selectedCategoryId != null && _selectedCategoryId!.isEmpty) {
            _selectedCategoryId = null;
          }
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memuat detail materi: $e'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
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
        _selectedImageFile = File(pickedFile.path);
        _existingImageUrl = null;
      });
    }
  }

  void _onSavePressed() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final parsedOrder = int.tryParse(_orderController.text.trim());

    if (isEditing) {
      context.read<MaterialManagementBloc>().add(
            UpdateMaterialSubmitted(
              id: widget.material!.id,
              categoryId: _selectedCategoryId!,
              title: _titleController.text.trim(),
              description: _descriptionController.text.trim(),
              imageFile: _selectedImageFile,
              borderColor: _borderColorController.text.trim().toUpperCase(),
              order: parsedOrder,
            ),
          );
    } else {
      context.read<MaterialManagementBloc>().add(
            AddMaterialSubmitted(
              categoryId: _selectedCategoryId!,
              title: _titleController.text.trim(),
              description: _descriptionController.text.trim(),
              imageFile: _selectedImageFile,
              borderColor: _borderColorController.text.trim().toUpperCase(),
              order: parsedOrder,
            ),
          );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingDetails) {
      return const Dialog(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 20),
              Text('Memuat Detail...'),
            ],
          ),
        ),
      );
    }

    final previewColor = parseHiCodeColor(_borderColorController.text);

    return AlertDialog(
      title: Text(isEditing ? 'Edit Materi' : 'Tambah Materi Baru'),
      content: SizedBox(
        width: MediaQuery.of(context).size.width * 0.9,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DropdownButtonFormField<String>(
                  value: widget.categories
                          .any((c) => c.id == _selectedCategoryId)
                      ? _selectedCategoryId
                      : null,
                  hint: const Text('Pilih Bidang'),
                  isExpanded: true,
                  items: widget.categories.map((category) {
                    return DropdownMenuItem(
                      value: category.id,
                      child: Text(category.name),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedCategoryId = value;
                    });
                  },
                  decoration: const InputDecoration(
                    labelText: 'Bidang',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) =>
                      value == null ? 'Bidang wajib dipilih' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _titleController,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Judul Materi',
                    hintText: 'Contoh: Materi 4 - Git & GitHub',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => (value?.trim().isEmpty ?? true)
                      ? 'Judul tidak boleh kosong'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Deskripsi Singkat',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                  validator: (value) => (value?.trim().isEmpty ?? true)
                      ? 'Deskripsi tidak boleh kosong'
                      : null,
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
                          labelText: 'Warna Border (Hex)',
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
                        validator: (value) {
                          final trimmed = value?.trim() ?? '';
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
                  'Gambar Materi (Opsional)',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Container(
                    height: 110,
                    width: 110,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade400),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(13),
                      child: _selectedImageFile != null
                          ? Image.file(
                              _selectedImageFile!,
                              fit: BoxFit.cover,
                              cacheWidth: 330,
                            )
                          : HiCodeMaterialIconBox(
                              materialTitle: _titleController.text.isNotEmpty
                                  ? _titleController.text
                                  : (widget.material?.title ?? ''),
                              imageUrl: _existingImageUrl,
                              themeColor: previewColor,
                              size: 110,
                              borderRadius: 13,
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: ElevatedButton.icon(
                    onPressed: _pickImage,
                    icon: const Icon(Icons.upload_file),
                    label: Text(
                      isEditing ? 'Ganti Gambar' : 'Unggah Gambar Custom',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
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
