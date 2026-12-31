import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import '../../domain/entities/user_portfolio.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';
import '../bloc/profile_state.dart';

class AddPortfolioScreen extends StatefulWidget {
  final UserPortfolio? existing;

  const AddPortfolioScreen({super.key, this.existing});

  @override
  State<AddPortfolioScreen> createState() => _AddPortfolioScreenState();
}

class _AddPortfolioScreenState extends State<AddPortfolioScreen> {
  static const int _maxImages = 5;

  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  late List<String> _keptUrls;
  final List<File> _newFiles = [];
  bool _isPicking = false;
  bool _awaitingSubmit = false;
  String? _imageError;

  bool get _isEditing => widget.existing != null;
  int get _totalImages => _keptUrls.length + _newFiles.length;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.existing?.title ?? '');
    _descriptionController =
        TextEditingController(text: widget.existing?.description ?? '');
    _keptUrls = List<String>.from(widget.existing?.imageUrls ?? const []);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    if (_isPicking) return;
    final remaining = _maxImages - _totalImages;
    if (remaining <= 0) {
      setState(() => _imageError = 'Maksimal $_maxImages gambar.');
      return;
    }

    _isPicking = true;
    try {
      final List<XFile> picked = await _picker.pickMultiImage(
        imageQuality: 85,
        limit: remaining > 1 ? remaining : null,
      );
      if (!mounted || picked.isEmpty) return;

      final selected = picked.take(remaining).map((x) => File(x.path)).toList();
      setState(() {
        _newFiles.addAll(selected);
        _imageError = picked.length > remaining
            ? 'Hanya $remaining gambar pertama yang ditambahkan (maksimal $_maxImages).'
            : null;
      });
    } catch (_) {
      // Fallback ke single image picker bila platform tidak mendukung multi-image
      try {
        final XFile? single = await _picker.pickImage(
          source: ImageSource.gallery,
          imageQuality: 85,
        );
        if (!mounted || single == null) return;
        setState(() {
          _newFiles.add(File(single.path));
          _imageError = null;
        });
      } catch (_) {
        if (!mounted) return;
        setState(() => _imageError = 'Gagal membuka galeri. Coba lagi.');
      }
    } finally {
      _isPicking = false;
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_awaitingSubmit) return;

    final bloc = context.read<ProfileBloc>();
    setState(() {
      _awaitingSubmit = true;
      _imageError = null;
    });

    if (_isEditing) {
      bloc.add(UpdatePortfolioEvent(
        existing: widget.existing!,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        keptImageUrls: _keptUrls,
        newImageFiles: List<File>.from(_newFiles),
      ));
    } else {
      bloc.add(CreatePortfolioEvent(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        imageFiles: List<File>.from(_newFiles),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;

    return BlocListener<ProfileBloc, ProfileState>(
      listenWhen: (prev, curr) =>
          _awaitingSubmit &&
          prev.status == ProfileStatus.submitting &&
          curr.status != ProfileStatus.submitting,
      listener: (context, state) {
        if (!_awaitingSubmit) return;
        setState(() => _awaitingSubmit = false);
        if (state.errorMessage == null) {
          Navigator.of(context).pop(true);
        } else {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: Colors.redAccent,
              ),
            );
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            // Header Biru Melengkung selaras dengan hero card HiCode
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(16, topPadding + 14, 16, 20),
              decoration: const BoxDecoration(
                color: Color(0xFF0175C8),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(22),
                  bottomRight: Radius.circular(22),
                ),
                image: DecorationImage(
                  image: AssetImage(
                    'src/features/hicode/images/pattern_card.png',
                  ),
                  fit: BoxFit.cover,
                  opacity: 1.0,
                ),
              ),
              child: Row(
                children: [
                  InkWell(
                    onTap: _awaitingSubmit
                        ? null
                        : () => Navigator.of(context).pop(),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.85),
                          width: 1.5,
                        ),
                      ),
                      child: const Icon(
                        Icons.chevron_left_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      _isEditing ? 'Edit Portfolio' : 'Add Portfolio',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 34),
                ],
              ),
            ),

            // Form Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 32),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Nama Karya',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF111827),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        key: const Key('portfolio_title_field'),
                        controller: _titleController,
                        enabled: !_awaitingSubmit,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: _inputDecoration('Nama karya atau proyekmu...'),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Nama karya tidak boleh kosong.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'Deskripsi',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF111827),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        key: const Key('portfolio_desc_field'),
                        controller: _descriptionController,
                        enabled: !_awaitingSubmit,
                        minLines: 4,
                        maxLines: 7,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: _inputDecoration(
                          'Jelaskan karya, tujuan, dan peranmu dalam proyek ini...',
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Deskripsi tidak boleh kosong.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 18),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Gambar',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF111827),
                            ),
                          ),
                          if (_totalImages > 0)
                            Text(
                              '$_totalImages/$_maxImages gambar',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: Colors.grey.shade600,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      _buildImageSection(),
                      if (_imageError != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          _imageError!,
                          style: const TextStyle(
                            color: Colors.redAccent,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                      const SizedBox(height: 36),
                      Center(
                        child: SizedBox(
                          width: 260,
                          height: 48,
                          child: ElevatedButton(
                            key: const Key('portfolio_submit_button'),
                            onPressed: _awaitingSubmit ? null : _submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF29B6F6),
                              disabledBackgroundColor:
                                  const Color(0xFF29B6F6).withValues(alpha: 0.5),
                              foregroundColor: Colors.white,
                              elevation: 3,
                              shadowColor:
                                  const Color(0xFF29B6F6).withValues(alpha: 0.4),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: _awaitingSubmit
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(
                                    _isEditing
                                        ? 'Simpan Perubahan'
                                        : 'Simpan Portfolio',
                                    style: const TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageSection() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        if (_totalImages < _maxImages)
          GestureDetector(
            key: const Key('portfolio_pick_image_card'),
            onTap: _awaitingSubmit ? null : _pickImages,
            child: Container(
              width: 148,
              height: 158,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE5E7EB), width: 1.2),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFF0088E8),
                    ),
                    child: const Icon(
                      Icons.image_outlined,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Pilih Gambar',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF111827),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Maksimal $_maxImages gambar',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontStyle: FontStyle.italic,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        for (int i = 0; i < _keptUrls.length; i++)
          _buildImageTile(
            child: Image.network(
              _keptUrls[i],
              fit: BoxFit.cover,
              cacheWidth: 400,
              errorBuilder: (_, __, ___) =>
                  const Center(child: Icon(Icons.broken_image_outlined)),
            ),
            onRemove: _awaitingSubmit
                ? null
                : () => setState(() => _keptUrls.removeAt(i)),
          ),
        for (int i = 0; i < _newFiles.length; i++)
          _buildImageTile(
            child: Image.file(
              _newFiles[i],
              fit: BoxFit.cover,
              cacheWidth: 400,
            ),
            onRemove: _awaitingSubmit
                ? null
                : () => setState(() => _newFiles.removeAt(i)),
          ),
      ],
    );
  }

  Widget _buildImageTile({
    required Widget child,
    required VoidCallback? onRemove,
  }) {
    return SizedBox(
      width: 148,
      height: 158,
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                color: Colors.grey.shade100,
                child: child,
              ),
            ),
          ),
          if (onRemove != null)
            Positioned(
              top: 6,
              right: 6,
              child: GestureDetector(
                onTap: onRemove,
                child: Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.65),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        color: Colors.grey.shade400,
        fontStyle: FontStyle.italic,
        fontSize: 13.5,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB), width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF0088E8), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
      ),
    );
  }
}
