import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:himtika_mobile_information/core/injection_container.dart';
import 'package:himtika_mobile_information/features/home/domain/entities/home_banner.dart';
import 'package:himtika_mobile_information/features/AdminPanel/presentation/pages/sidebar.dart';
import '../../bloc/home_banner_management/home_banner_management_bloc.dart';
import '../../bloc/home_banner_management/home_banner_management_event.dart';
import '../../bloc/home_banner_management/home_banner_management_state.dart';

class HomeBannerManagementScreen extends StatelessWidget {
  const HomeBannerManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<HomeBannerManagementBloc>()..add(const FetchHomeBanners()),
      child: const _HomeBannerManagementView(),
    );
  }
}

class _HomeBannerManagementView extends StatelessWidget {
  const _HomeBannerManagementView();

  void _openBannerForm(BuildContext context, {HomeBanner? existing}) {
    final bloc = context.read<HomeBannerManagementBloc>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: _BannerFormSheet(existing: existing),
      ),
    );
  }

  void _confirmDelete(BuildContext context, HomeBanner banner) {
    final bloc = context.read<HomeBannerManagementBloc>();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Banner?'),
        content: Text(
          'Banner "${banner.title.isNotEmpty ? banner.title : 'Tanpa Judul'}" akan dihapus dari beranda.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              bloc.add(DeleteHomeBannerEvent(banner));
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const Sidebar(),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0175C8),
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text(
          'Kelola Banner Beranda',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      floatingActionButton: BlocSelector<HomeBannerManagementBloc,
          HomeBannerManagementState, bool>(
        selector: (state) =>
            state.status == HomeBannerManagementStatus.submitting,
        builder: (context, isBusy) {
          return FloatingActionButton.extended(
            backgroundColor:
                isBusy ? Colors.grey : const Color(0xFF0175C8),
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add_photo_alternate_outlined),
            label: const Text('Tambah Banner'),
            onPressed: isBusy ? null : () => _openBannerForm(context),
          );
        },
      ),
      body: BlocConsumer<HomeBannerManagementBloc, HomeBannerManagementState>(
        listenWhen: (prev, curr) =>
            prev.successMessage != curr.successMessage ||
            prev.errorMessage != curr.errorMessage,
        listener: (context, state) {
          if (state.successMessage != null &&
              state.successMessage!.isNotEmpty) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(state.successMessage!),
                  backgroundColor: Colors.green,
                  behavior: SnackBarBehavior.floating,
                ),
              );
          }
          if (state.errorMessage != null && state.errorMessage!.isNotEmpty) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(state.errorMessage!),
                  backgroundColor: Colors.redAccent,
                  behavior: SnackBarBehavior.floating,
                ),
              );
          }
        },
        builder: (context, state) {
          if (state.status == HomeBannerManagementStatus.loading &&
              state.banners.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Color(0xFF0175C8)),
                  SizedBox(height: 12),
                  Text(
                    'Memuat banner beranda...',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          if (state.status == HomeBannerManagementStatus.failure &&
              state.banners.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 48,
                      color: Colors.redAccent,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      state.errorMessage ?? 'Gagal memuat data banner.',
                      style: const TextStyle(color: Colors.redAccent),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () {
                        context
                            .read<HomeBannerManagementBloc>()
                            .add(const FetchHomeBanners());
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          final isBusy =
              state.status == HomeBannerManagementStatus.submitting;

          return Stack(
            children: [
              RefreshIndicator(
                onRefresh: () async {
                  final completer = Completer<void>();
                  context
                      .read<HomeBannerManagementBloc>()
                      .add(FetchHomeBanners(completer: completer));
                  await completer.future;
                },
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                  children: [
                    _buildInfoBox(),
                    const SizedBox(height: 16),
                    if (state.banners.isEmpty)
                      _buildEmptyState(context)
                    else
                      ...List.generate(state.banners.length, (index) {
                        final banner = state.banners[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: _buildBannerCard(
                            context,
                            banner: banner,
                            index: index,
                            total: state.banners.length,
                            isBusy: isBusy,
                          ),
                        );
                      }),
                  ],
                ),
              ),
              if (isBusy)
                const Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: LinearProgressIndicator(
                    color: Color(0xFF0175C8),
                    minHeight: 3,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildInfoBox() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF0175C8).withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF0175C8).withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, size: 22, color: Color(0xFF0175C8)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Banner utama "HIMFO — Ruang Digital Anak Informatika" selalu tampil di Slide #1. Banner yang diunggah di sini (disarankan rasio 2:1, contoh 1280x640) akan tampil pada slide berikutnya (#2, #3, dst.).',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade800,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Icon(
            Icons.view_carousel_outlined,
            size: 56,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 12),
          const Text(
            'Belum ada banner tambahan',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            'Saat ini beranda hanya menampilkan banner utama HIMFO (Slide #1). Tambahkan gambar banner untuk menampilkan slide promo atau informasi tambahan.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade600,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0175C8),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            icon: const Icon(Icons.add_photo_alternate_outlined),
            label: const Text('Tambah Banner Pertama'),
            onPressed: () => _openBannerForm(context),
          ),
        ],
      ),
    );
  }

  Widget _buildBannerCard(
    BuildContext context, {
    required HomeBanner banner,
    required int index,
    required int total,
    required bool isBusy,
  }) {
    final hasLink = banner.linkUrl != null && banner.linkUrl!.trim().isNotEmpty;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              AspectRatio(
                aspectRatio: 2 / 1,
                child: Image.network(
                  banner.imageUrl,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  cacheWidth: 960,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      color: Colors.grey.shade200,
                      alignment: Alignment.center,
                      child: const CircularProgressIndicator(strokeWidth: 2),
                    );
                  },
                  errorBuilder: (_, __, ___) => Container(
                    color: Colors.grey.shade200,
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.broken_image_outlined,
                      size: 36,
                      color: Colors.grey.shade400,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 10,
                left: 10,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Slide #${index + 2}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  banner.title.isNotEmpty ? banner.title : 'Banner #${index + 1}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: Color(0xFF0175C8),
                  ),
                ),
                if (banner.subtitle != null &&
                    banner.subtitle!.trim().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    banner.subtitle!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                  ),
                ],
                if (hasLink) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.link, size: 15, color: Colors.grey.shade600),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          banner.linkUrl!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.blue.shade700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Geser ke atas',
                      onPressed: isBusy || index == 0
                          ? null
                          : () {
                              context.read<HomeBannerManagementBloc>().add(
                                    MoveHomeBannerEvent(
                                      oldIndex: index,
                                      newIndex: index - 1,
                                    ),
                                  );
                            },
                      icon: const Icon(Icons.arrow_upward),
                    ),
                    IconButton(
                      tooltip: 'Geser ke bawah',
                      onPressed: isBusy || index == total - 1
                          ? null
                          : () {
                              context.read<HomeBannerManagementBloc>().add(
                                    MoveHomeBannerEvent(
                                      oldIndex: index,
                                      newIndex: index + 1,
                                    ),
                                  );
                            },
                      icon: const Icon(Icons.arrow_downward),
                    ),
                    const Spacer(),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF0175C8),
                        side: const BorderSide(color: Color(0xFF0175C8)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      icon: const Icon(Icons.edit_outlined, size: 16),
                      label: const Text('Edit'),
                      onPressed:
                          isBusy ? null : () => _openBannerForm(context, existing: banner),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      tooltip: 'Hapus banner',
                      color: Colors.redAccent,
                      icon: const Icon(Icons.delete_outline),
                      onPressed:
                          isBusy ? null : () => _confirmDelete(context, banner),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BannerFormSheet extends StatefulWidget {
  final HomeBanner? existing;

  const _BannerFormSheet({this.existing});

  @override
  State<_BannerFormSheet> createState() => _BannerFormSheetState();
}

class _BannerFormSheetState extends State<_BannerFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  late final TextEditingController _titleController;
  late final TextEditingController _subtitleController;
  late final TextEditingController _linkController;

  File? _pickedFile;
  String? _imageError;
  bool _isPickingImage = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.existing?.title ?? '');
    _subtitleController =
        TextEditingController(text: widget.existing?.subtitle ?? '');
    _linkController =
        TextEditingController(text: widget.existing?.linkUrl ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _subtitleController.dispose();
    _linkController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    if (_isPickingImage) return;
    _isPickingImage = true;
    try {
      final XFile? picked = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (picked == null || !mounted) return;
      setState(() {
        _pickedFile = File(picked.path);
        _imageError = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _imageError = 'Gagal membuka galeri. Coba lagi.');
    } finally {
      _isPickingImage = false;
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    if (!_isEditing && _pickedFile == null) {
      setState(() => _imageError = 'Pilih gambar banner terlebih dahulu.');
      return;
    }

    final bloc = context.read<HomeBannerManagementBloc>();
    if (_isEditing) {
      final updated = HomeBanner(
        id: widget.existing!.id,
        title: _titleController.text.trim(),
        subtitle: _subtitleController.text.trim().isEmpty
            ? null
            : _subtitleController.text.trim(),
        imageUrl: widget.existing!.imageUrl,
        linkUrl: _linkController.text.trim().isEmpty
            ? null
            : _linkController.text.trim(),
        order: widget.existing!.order,
      );
      bloc.add(UpdateHomeBannerEvent(
        banner: updated,
        newImageFile: _pickedFile,
      ));
    } else {
      bloc.add(CreateHomeBannerEvent(
        imageFile: _pickedFile!,
        title: _titleController.text.trim(),
        subtitle: _subtitleController.text.trim().isEmpty
            ? null
            : _subtitleController.text.trim(),
        linkUrl: _linkController.text.trim().isEmpty
            ? null
            : _linkController.text.trim(),
      ));
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, bottomInset + 20),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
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
              Text(
                _isEditing ? 'Edit Banner Beranda' : 'Tambah Banner Beranda',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0175C8),
                ),
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: _pickImage,
                child: AspectRatio(
                  aspectRatio: 2 / 1,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: _imageError != null
                            ? Colors.redAccent
                            : Colors.grey.shade300,
                        width: 1.5,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: _buildPreviewContent(),
                  ),
                ),
              ),
              if (_imageError != null) ...[
                const SizedBox(height: 6),
                Text(
                  _imageError!,
                  style: const TextStyle(color: Colors.redAccent, fontSize: 12),
                ),
              ],
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Icons.photo_library_outlined, size: 18),
                label: Text(
                  _pickedFile != null || _isEditing
                      ? 'Ganti Gambar Banner'
                      : 'Pilih Gambar dari Galeri',
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Judul Banner (Opsional)',
                  hintText: 'Contoh: Open Recruitment HIMTIKA',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _subtitleController,
                decoration: const InputDecoration(
                  labelText: 'Catatan / Subjudul (Opsional)',
                  hintText: 'Keterangan singkat untuk admin',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _linkController,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  labelText: 'Tautan Saat Diklik (Opsional)',
                  hintText: 'https://...',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final trimmed = value?.trim() ?? '';
                  if (trimmed.isEmpty) return null;
                  final uri = Uri.tryParse(trimmed);
                  if (uri == null ||
                      (uri.scheme != 'http' && uri.scheme != 'https') ||
                      uri.host.isEmpty) {
                    return 'URL harus diawali http:// atau https://';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0175C8),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: _submit,
                child: Text(
                  _isEditing ? 'Simpan Perubahan' : 'Unggah & Simpan Banner',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPreviewContent() {
    if (_pickedFile != null) {
      return Image.file(_pickedFile!, fit: BoxFit.cover, cacheWidth: 960);
    }
    if (_isEditing && widget.existing!.imageUrl.isNotEmpty) {
      return Image.network(
        widget.existing!.imageUrl,
        fit: BoxFit.cover,
        cacheWidth: 960,
        errorBuilder: (_, __, ___) => _buildEmptyImagePrompt(),
      );
    }
    return _buildEmptyImagePrompt();
  }

  Widget _buildEmptyImagePrompt() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.add_photo_alternate_outlined,
          size: 40,
          color: Colors.grey.shade500,
        ),
        const SizedBox(height: 8),
        Text(
          'Ketuk untuk memilih gambar banner',
          style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
        ),
        const SizedBox(height: 2),
        Text(
          'Disarankan rasio 2:1 (contoh: 1280x640)',
          style: TextStyle(color: Colors.grey.shade500, fontSize: 11),
        ),
      ],
    );
  }
}
