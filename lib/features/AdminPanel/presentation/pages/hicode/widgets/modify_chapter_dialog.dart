import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_quill_extensions/flutter_quill_extensions.dart';
import 'package:himtika_mobile_information/core/injection_container.dart';
import 'package:himtika_mobile_information/core/theme/app_colors.dart';
import 'package:himtika_mobile_information/features/AdminPanel/domain/entities/hicode_chapter.dart';
import 'package:himtika_mobile_information/features/AdminPanel/domain/usecases/hicode/upload_hicode_image.dart';
import 'package:himtika_mobile_information/features/AdminPanel/presentation/bloc/chapter_management/chapter_management_bloc.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/utils/quill_slide_splitter.dart';
import 'package:image_picker/image_picker.dart';

/// Halaman penuh untuk menambah atau mengubah chapter HiCode pada Admin Panel.
/// Konten dikelola per slide/sub-bab lalu digabung menjadi satu Quill Delta JSON
/// sebelum dikirim ke `ChapterManagementBloc`.
class ModifyChapterDialog extends StatefulWidget {
  final String materialId;
  final HiCodeChapter? chapterToEdit;

  const ModifyChapterDialog({
    super.key,
    required this.materialId,
    this.chapterToEdit,
  });

  @override
  State<ModifyChapterDialog> createState() => _ModifyChapterDialogState();
}

class _SlideEditorItem {
  final TextEditingController headingController;
  final QuillController quillController;
  final FocusNode focusNode;
  final ScrollController scrollController;

  _SlideEditorItem({
    required this.headingController,
    required this.quillController,
    required this.focusNode,
    required this.scrollController,
  });

  void dispose() {
    headingController.dispose();
    quillController.dispose();
    focusNode.dispose();
    scrollController.dispose();
  }
}

class _ModifyChapterDialogState extends State<ModifyChapterDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _readTimeController = TextEditingController();
  final _chipScrollController = ScrollController();
  final ImagePicker _picker = ImagePicker();

  final List<_SlideEditorItem> _slideItems = [];
  int _activeSlideIndex = 0;

  bool _isLoadingContent = true;
  bool _contentLoadFailed = false;
  bool _isUploadingMedia = false;
  bool _isQuizless = false;
  bool _isSettingsExpanded = false;
  bool _hasUnsavedChanges = false;
  bool _isInitializing = true;

  bool get isEditing => widget.chapterToEdit != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      _titleController.text = widget.chapterToEdit!.title;
      _readTimeController.text =
          widget.chapterToEdit!.estimatedReadTime?.toString() ?? '';
      _isQuizless = widget.chapterToEdit!.isQuizless;
      _isSettingsExpanded = false;
    } else {
      _readTimeController.text = '3';
      _isSettingsExpanded = false;
    }

    _titleController.addListener(_markDirty);
    _readTimeController.addListener(_markDirty);

    _initializeSlides();
  }

  /// Menandai form memiliki perubahan yang belum disimpan agar dialog konfirmasi
  /// muncul saat admin menekan tombol kembali.
  void _markDirty() {
    if (_isInitializing || _hasUnsavedChanges) return;
    if (mounted) {
      setState(() => _hasUnsavedChanges = true);
    }
  }

  /// Membaca konten chapter lama (jika mode edit) lalu memecahnya lewat
  /// `QuillSlideSplitter.extractEditableSections` ke dalam daftar editor per slide.
  /// Jika parsing gagal saat edit, tombol simpan dikunci agar data asli tidak tertimpa.
  void _initializeSlides() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      try {
        List<EditableSlideSection> sections;
        if (isEditing && widget.chapterToEdit?.content != null) {
          final rawContent = widget.chapterToEdit!.content;
          if (rawContent is List && rawContent.isNotEmpty) {
            sections = QuillSlideSplitter.extractEditableSections(
              rawContent,
              chapterTitle: widget.chapterToEdit!.title,
            );
          } else {
            sections = const [
              EditableSlideSection(
                heading: '',
                bodyDelta: [
                  {'insert': '\n'}
                ],
              ),
            ];
          }
        } else {
          sections = const [
            EditableSlideSection(
              heading: '',
              bodyDelta: [
                {'insert': '\n'}
              ],
            ),
          ];
        }

        for (final sec in sections) {
          _slideItems.add(_createSlideItem(
            heading: sec.heading,
            deltaJson: sec.bodyDelta,
          ));
        }
      } catch (e) {
        for (final item in _slideItems) {
          item.dispose();
        }
        _slideItems.clear();
        _slideItems.add(_createSlideItem(
          heading: '',
          deltaJson: const [
            {'insert': '\n'}
          ],
        ));
        if (isEditing) {
          _contentLoadFailed = true;
        }
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Gagal memuat konten chapter lama. Penyimpanan dinonaktifkan agar konten asli tidak tertimpa kosong.',
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
      } finally {
        _isInitializing = false;
        if (mounted) {
          setState(() => _isLoadingContent = false);
        }
      }
    });
  }

  /// Membuat satu instance editor slide beserta controller judul, Quill, focus,
  /// dan scroll, lalu memasang listener perubahan.
  _SlideEditorItem _createSlideItem({
    required String heading,
    required List<Map<String, dynamic>> deltaJson,
  }) {
    final headingCtrl = TextEditingController(text: heading);
    Document doc;
    if (deltaJson.isEmpty ||
        (deltaJson.length == 1 && deltaJson.first['insert'] == '\n')) {
      doc = Document();
    } else {
      doc = Document.fromJson(deltaJson);
    }

    final quillCtrl = QuillController(
      document: doc,
      selection: const TextSelection.collapsed(offset: 0),
      readOnly: false,
    );

    headingCtrl.addListener(_markDirty);
    quillCtrl.addListener(_markDirty);

    return _SlideEditorItem(
      headingController: headingCtrl,
      quillController: quillCtrl,
      focusNode: FocusNode(),
      scrollController: ScrollController(),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _readTimeController.dispose();
    _chipScrollController.dispose();
    for (final item in _slideItems) {
      item.dispose();
    }
    super.dispose();
  }

  _SlideEditorItem? get _activeItem =>
      _slideItems.isNotEmpty && _activeSlideIndex < _slideItems.length
          ? _slideItems[_activeSlideIndex]
          : null;

  /// Mengambil seluruh judul sub-bab dan konten Quill Delta dari tiap slide aktif
  /// untuk digabung saat preview atau penyimpanan ke Supabase.
  List<EditableSlideSection> _collectCurrentSections() {
    return _slideItems.map((item) {
      final rawOps = item.quillController.document.toDelta().toJson();
      final typedOps = rawOps
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
      return EditableSlideSection(
        heading: item.headingController.text.trim(),
        bodyDelta: typedOps,
      );
    }).toList();
  }

  /// Menambahkan satu slide sub-bab baru di urutan paling akhir, memindah fokus
  /// ke slide tersebut, dan menggulir bar chip ke kanan.
  void _addSubBab() {
    final newItem = _createSlideItem(
      heading: '',
      deltaJson: const [
        {'insert': '\n'}
      ],
    );
    setState(() {
      _slideItems.add(newItem);
      _activeSlideIndex = _slideItems.length - 1;
      _hasUnsavedChanges = true;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_chipScrollController.hasClients) {
        _chipScrollController.animateTo(
          _chipScrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOut,
        );
      }
    });
  }

  /// Menggeser posisi slide aktif sebanyak [delta] (-1 ke kiri, +1 ke kanan)
  /// untuk mengatur urutan tampil di halaman baca mahasiswa.
  void _moveActiveSlide(int delta) {
    final target = _activeSlideIndex + delta;
    if (target < 0 || target >= _slideItems.length) return;
    setState(() {
      final item = _slideItems.removeAt(_activeSlideIndex);
      _slideItems.insert(target, item);
      _activeSlideIndex = target;
      _hasUnsavedChanges = true;
    });
  }

  /// Menampilkan konfirmasi penghapusan slide aktif lalu membuang controller-nya
  /// jika disetujui admin (minimal 1 slide harus selalu tersisa).
  Future<void> _confirmDeleteActiveSlide() async {
    if (_slideItems.length <= 1) return;
    final currentLabel = _slideChipLabel(_activeSlideIndex);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Slide?'),
        content: Text(
          'Hapus "$currentLabel" beserta isinya? Perubahan baru akan tersimpan ke database saat kamu menekan Simpan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    setState(() {
      final removed = _slideItems.removeAt(_activeSlideIndex);
      removed.dispose();
      if (_activeSlideIndex >= _slideItems.length) {
        _activeSlideIndex = _slideItems.length - 1;
      }
      _hasUnsavedChanges = true;
    });
  }

  String _slideChipLabel(int index) {
    final heading = _slideItems[index].headingController.text.trim();
    if (heading.isEmpty) {
      return index == 0 ? 'Pengantar' : 'Sub-bab $index';
    }
    if (heading.length <= 18) return heading;
    return '${heading.substring(0, 17)}…';
  }

  /// Mengompres gambar dari galeri ke resolusi maksimal lebar 1080px dengan kualitas
  /// 75% dan menyimpannya ke direktori sementara sebelum diunggah ke Supabase Storage.
  Future<File?> _compressImage(XFile imageFile) async {
    final filePath = imageFile.path;
    final fileName = filePath.split(RegExp(r'[/\\]')).last;
    final lastIndex = fileName.lastIndexOf('.');
    String name = fileName;
    String extension = '';
    if (lastIndex != -1) {
      name = fileName.substring(0, lastIndex);
      extension = fileName.substring(lastIndex);
    }

    final dir = Directory.systemTemp;
    final outPath = '${dir.path}/${name}_compressed$extension';

    final Uint8List? result = await FlutterImageCompress.compressWithFile(
      filePath,
      minWidth: 1080,
      quality: 75,
      format: extension.toLowerCase().contains('png')
          ? CompressFormat.png
          : CompressFormat.jpeg,
    );

    if (result != null) {
      final file = File(outPath);
      await file.writeAsBytes(result);
      return file;
    }
    return null;
  }

  /// Alur penyimpanan gambar ke dalam slide aktif: memilih foto dari galeri,
  /// memvalidasi ukuran maksimal 5 MB, mengompres gambar, mengunggah file ke
  /// bucket Supabase Storage (`materi_konten`), lalu menyisipkan URL hasilnya
  /// sebagai `BlockEmbed.image` tepat di posisi kursor editor.
  Future<void> _insertImage() async {
    final active = _activeItem;
    if (active == null || _isUploadingMedia) return;

    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile == null || !mounted) return;

    final fileSize = await pickedFile.length();
    if (!mounted) return;
    const maxSizeInBytes = 5 * 1024 * 1024;
    if (fileSize > maxSizeInBytes) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal: Ukuran gambar melebihi 5 MB.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isUploadingMedia = true);

    try {
      final compressed = await _compressImage(pickedFile);
      if (!mounted || !_slideItems.contains(active)) return;
      final fileToUpload = compressed ?? File(pickedFile.path);
      final uploadUseCase = sl<UploadHicodeImage>();
      final imageUrl = await uploadUseCase(fileToUpload, 'materi_konten');
      if (!mounted || !_slideItems.contains(active)) return;

      final controller = active.quillController;
      final index = controller.selection.baseOffset < 0
          ? controller.document.length - 1
          : controller.selection.baseOffset;
      final length = controller.selection.extentOffset - index;

      controller.document.replace(
        index,
        length > 0 ? length : 0,
        BlockEmbed.image(imageUrl),
      );
      controller.updateSelection(
        TextSelection.collapsed(offset: index + 1),
        ChangeSource.local,
      );
      _markDirty();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gambar berhasil ditambahkan ke slide ini!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal upload gambar: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isUploadingMedia = false);
    }
  }

  /// Alur penyimpanan video ke dalam slide aktif: memilih video dari galeri,
  /// memvalidasi ukuran maksimal 50 MB, mengunggah file ke Supabase Storage
  /// (`materi_konten`), lalu menyisipkan URL hasilnya sebagai `BlockEmbed.video`
  /// pada posisi kursor editor.
  Future<void> _insertVideo() async {
    final active = _activeItem;
    if (active == null || _isUploadingMedia) return;

    final pickedVideo = await _picker.pickVideo(source: ImageSource.gallery);
    if (pickedVideo == null || !mounted) return;

    final fileSize = await pickedVideo.length();
    if (!mounted) return;
    const maxSizeInBytes = 50 * 1024 * 1024;
    if (fileSize > maxSizeInBytes) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal: Ukuran video melebihi 50 MB.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isUploadingMedia = true);

    try {
      final fileToUpload = File(pickedVideo.path);
      final uploadUseCase = sl<UploadHicodeImage>();
      final videoUrl = await uploadUseCase(fileToUpload, 'materi_konten');
      if (!mounted || !_slideItems.contains(active)) return;

      final controller = active.quillController;
      final index = controller.selection.baseOffset < 0
          ? controller.document.length - 1
          : controller.selection.baseOffset;
      final length = controller.selection.extentOffset - index;

      controller.document.replace(
        index,
        length > 0 ? length : 0,
        BlockEmbed.video(videoUrl),
      );
      controller.updateSelection(
        TextSelection.collapsed(offset: index + 1),
        ChangeSource.local,
      );
      _markDirty();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Video berhasil ditambahkan ke slide ini!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal upload video: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isUploadingMedia = false);
    }
  }

  /// Menggabungkan seluruh slide saat ini lalu membuka halaman preview yang
  /// menampilkan tampilan baca persis seperti di layar mahasiswa sebelum disimpan.
  void _openPreview() {
    FocusScope.of(context).unfocus();
    final composed =
        QuillSlideSplitter.composeEditableSections(_collectCurrentSections());
    final title = _titleController.text.trim().isEmpty
        ? 'Preview Chapter'
        : _titleController.text.trim();

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _ChapterSlidePreviewPage(
          chapterTitle: title,
          contentDelta: composed,
          isQuizless: _isQuizless,
          initialSlideIndex: _activeSlideIndex,
        ),
      ),
    );
  }

  /// Menangani tombol kembali dengan menampilkan dialog konfirmasi jika masih ada
  /// perubahan yang belum disimpan agar editan admin tidak terbuang tidak sengaja.
  Future<void> _handleBackAttempt() async {
    if (!_hasUnsavedChanges) {
      Navigator.of(context).pop();
      return;
    }

    final shouldDiscard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar Tanpa Menyimpan?'),
        content: const Text(
          'Perubahan pada chapter ini belum disimpan. Yakin ingin keluar dan membuang perubahan?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Tetap Edit'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Buang Perubahan'),
          ),
        ],
      ),
    );

    if (shouldDiscard == true && mounted) {
      Navigator.of(context).pop();
    }
  }

  /// Memvalidasi judul chapter, judul tiap sub-bab, dan kelengkapan isi konten,
  /// lalu menggabungkan semua slide menjadi satu Quill Delta JSON dan mengirim
  /// event tambah/update ke `ChapterManagementBloc`.
  void _onSavePressed() {
    if (_isLoadingContent || _contentLoadFailed || _isUploadingMedia) return;

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final sections = _collectCurrentSections();
    for (int i = 1; i < sections.length; i++) {
      final hasBody = sections[i].bodyDelta.any((op) {
        final ins = op['insert'];
        if (ins is Map) return true;
        return ins is String && ins.trim().isNotEmpty;
      });
      if (sections[i].heading.trim().isEmpty && hasBody) {
        setState(() => _activeSlideIndex = i);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Isi Judul Sub-bab pada Slide ${i + 1} agar tampil sebagai slide terpisah di halaman user.',
            ),
            backgroundColor: Colors.orange.shade800,
          ),
        );
        return;
      }
    }

    final contentJson = QuillSlideSplitter.composeEditableSections(sections);
    final isEmptyContent = contentJson.isEmpty ||
        (contentJson.length == 1 && contentJson.first['insert'] == '\n');

    if (isEmptyContent) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Konten chapter tidak boleh kosong.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final title = _titleController.text.trim();
    final readTime = int.tryParse(_readTimeController.text.trim());
    final bloc = context.read<ChapterManagementBloc>();

    if (isEditing) {
      bloc.add(UpdateChapterSubmitted(
        id: widget.chapterToEdit!.id,
        title: title,
        content: contentJson,
        estimatedReadTime: readTime,
        isQuizless: _isQuizless,
      ));
    } else {
      bloc.add(AddChapterSubmitted(
        materialId: widget.materialId,
        title: title,
        content: contentJson,
        estimatedReadTime: readTime,
        isQuizless: _isQuizless,
      ));
    }

    _hasUnsavedChanges = false;
    Navigator.of(context).pop();
  }

  DefaultStyles _buildEditorStyles(BuildContext context) {
    final baseFont = Theme.of(context).textTheme.bodyMedium?.fontFamily;
    return DefaultStyles(
      paragraph: DefaultTextBlockStyle(
        TextStyle(
          fontFamily: baseFont,
          fontSize: 15,
          color: const Color(0xFF1F2937),
          height: 1.55,
        ),
        const HorizontalSpacing(0, 0),
        const VerticalSpacing(0, 10),
        const VerticalSpacing(0, 0),
        null,
      ),
      lists: DefaultListBlockStyle(
        TextStyle(
          fontFamily: baseFont,
          fontSize: 15,
          color: const Color(0xFF1F2937),
          height: 1.5,
        ),
        const HorizontalSpacing(0, 0),
        const VerticalSpacing(2, 6),
        const VerticalSpacing(0, 4),
        null,
        null,
      ),
      code: DefaultTextBlockStyle(
        const TextStyle(
          fontFamily: 'monospace',
          fontSize: 13.5,
          color: Color(0xFF0F172A),
          height: 1.5,
        ),
        const HorizontalSpacing(10, 10),
        const VerticalSpacing(6, 10),
        const VerticalSpacing(2, 2),
        BoxDecoration(
          color: const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final active = _activeItem;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _handleBackAttempt();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          backgroundColor: AppColors.himfoBlue,
          foregroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            tooltip: 'Kembali',
            onPressed: _handleBackAttempt,
          ),
          title: Text(
            isEditing ? 'Edit Chapter' : 'Tambah Chapter',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          actions: [
            if (!_isLoadingContent && active != null)
              TextButton.icon(
                onPressed: _openPreview,
                icon: const Icon(Icons.visibility_outlined,
                    size: 18, color: Colors.white),
                label: const Text(
                  'Preview',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.only(right: 12, left: 4),
              child: Center(
                child: ElevatedButton(
                  onPressed:
                      (_isLoadingContent || _isUploadingMedia || _contentLoadFailed)
                          ? null
                          : _onSavePressed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.himfoBlue,
                    disabledBackgroundColor: Colors.white54,
                    elevation: 0,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: Text(
                    isEditing ? 'Simpan' : 'Tambah',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),
          ],
        ),
        body: _isLoadingContent || active == null
            ? const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 14),
                    Text('Memuat Editor Chapter...'),
                  ],
                ),
              )
            : Form(
                key: _formKey,
                child: Column(
                  children: [
                    if (_contentLoadFailed)
                      Container(
                        width: double.infinity,
                        color: Colors.red.shade50,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        child: Text(
                          'Konten chapter lama gagal dimuat. Penyimpanan dinonaktifkan agar data asli tidak tertimpa kosong.',
                          style: TextStyle(
                              color: Colors.red.shade800, fontSize: 12.5),
                        ),
                      ),
                    _buildChapterMetaSection(),
                    _buildSlideSwitcherStrip(),
                    Expanded(
                      child: Container(
                        color: Colors.white,
                        child: Column(
                          children: [
                            _buildActiveSlideHeader(active),
                            _buildCompactToolbar(active),
                            if (_isUploadingMedia)
                              Container(
                                width: double.infinity,
                                color: const Color(0xFFEFF6FF),
                                padding: const EdgeInsets.symmetric(
                                    vertical: 6, horizontal: 16),
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2),
                                    ),
                                    SizedBox(width: 10),
                                    Text(
                                      'Mengunggah media ke Supabase...',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: AppColors.himfoBlue,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            Expanded(
                              child: QuillEditor(
                                key: ValueKey(active),
                                controller: active.quillController,
                                focusNode: active.focusNode,
                                scrollController: active.scrollController,
                                config: QuillEditorConfig(
                                  placeholder: _activeSlideIndex == 0 &&
                                          active.headingController.text
                                              .trim()
                                              .isEmpty
                                      ? 'Tulis teks pengantar chapter di sini...'
                                      : 'Tulis penjelasan sub-bab, contoh kode, atau tambahkan gambar di sini...',
                                  padding:
                                      const EdgeInsets.fromLTRB(16, 14, 16, 28),
                                  customStyles: _buildEditorStyles(context),
                                  embedBuilders: FlutterQuillEmbeds
                                      .defaultEditorBuilders(),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildChapterMetaSection() {
    final readTimeSummary = _readTimeController.text.trim().isEmpty
        ? 'Belum diatur'
        : '${_readTimeController.text.trim()} menit';
    final quizSummary = _isQuizless ? 'Hanya-Baca' : 'Dengan Kuis';

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            controller: _titleController,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            decoration: InputDecoration(
              labelText: 'Judul Chapter',
              isDense: true,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            validator: (value) => (value?.trim().isEmpty ?? true)
                ? 'Judul chapter tidak boleh kosong'
                : null,
          ),
          const SizedBox(height: 6),
          InkWell(
            onTap: () =>
                setState(() => _isSettingsExpanded = !_isSettingsExpanded),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
              child: Row(
                children: [
                  Icon(Icons.tune_rounded,
                      size: 16, color: Colors.grey.shade700),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Pengaturan Chapter • $readTimeSummary • $quizSummary',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Colors.grey.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Icon(
                    _isSettingsExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    size: 20,
                    color: Colors.grey.shade700,
                  ),
                ],
              ),
            ),
          ),
          if (_isSettingsExpanded) ...[
            const Divider(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _readTimeController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Estimasi Waktu Baca (Menit)',
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SwitchListTile(
              title: const Text(
                'Chapter Hanya-Baca (Tanpa Kuis)',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
              subtitle: const Text(
                'Aktifkan untuk halaman pengantar tanpa kuis.',
                style: TextStyle(fontSize: 12),
              ),
              value: _isQuizless,
              onChanged: (val) {
                setState(() {
                  _isQuizless = val;
                  _hasUnsavedChanges = true;
                });
              },
              dense: true,
              contentPadding: EdgeInsets.zero,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSlideSwitcherStrip() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        border: Border.symmetric(
          horizontal: BorderSide(color: Colors.grey.shade200),
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: SingleChildScrollView(
        controller: _chipScrollController,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            ...List.generate(_slideItems.length, (index) {
              final isSelected = index == _activeSlideIndex;
              final label = _slideChipLabel(index);
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(
                    '${index + 1}. $label',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w500,
                      color:
                          isSelected ? Colors.white : const Color(0xFF334155),
                    ),
                  ),
                  selected: isSelected,
                  selectedColor: AppColors.himfoBlue,
                  backgroundColor: Colors.white,
                  side: BorderSide(
                    color: isSelected
                        ? AppColors.himfoBlue
                        : Colors.grey.shade300,
                  ),
                  showCheckmark: false,
                  onSelected: (_) {
                    FocusScope.of(context).unfocus();
                    setState(() => _activeSlideIndex = index);
                  },
                ),
              );
            }),
            ActionChip(
              avatar: const Icon(Icons.add, size: 16, color: AppColors.himfoBlue),
              label: const Text(
                'Tambah Sub-bab',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.himfoBlue,
                ),
              ),
              backgroundColor: const Color(0xFFE0F2FE),
              side: const BorderSide(color: Color(0xFFBAE6FD)),
              onPressed: _addSubBab,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveSlideHeader(_SlideEditorItem active) {
    final total = _slideItems.length;
    final canMoveLeft = _activeSlideIndex > 0;
    final canMoveRight = _activeSlideIndex < total - 1;
    final canDelete = total > 1;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE0F2FE),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Slide ${_activeSlideIndex + 1} dari $total',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.himfoBlue,
                  ),
                ),
              ),
              const Spacer(),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'Geser slide ke kiri',
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 16),
                onPressed: canMoveLeft ? () => _moveActiveSlide(-1) : null,
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'Geser slide ke kanan',
                icon: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                onPressed: canMoveRight ? () => _moveActiveSlide(1) : null,
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'Hapus slide ini',
                icon: Icon(
                  Icons.delete_outline_rounded,
                  size: 20,
                  color: canDelete ? Colors.red.shade600 : Colors.grey.shade400,
                ),
                onPressed: canDelete ? _confirmDeleteActiveSlide : null,
              ),
            ],
          ),
          const SizedBox(height: 6),
          TextField(
            controller: active.headingController,
            onChanged: (_) => setState(() {}),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            decoration: InputDecoration(
              hintText: _activeSlideIndex == 0
                  ? 'Judul Sub-bab (kosongkan untuk Pengantar)'
                  : 'Judul Sub-bab (cth: 1.1 Konsep Dasar)',
              hintStyle: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: Colors.grey.shade500,
              ),
              isDense: true,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Menampilkan toolbar ringkas berisi format teks inti (undo/redo, bold, italic,
  /// daftar, blok kode) serta tombol unggah gambar dan video untuk slide aktif.
  Widget _buildCompactToolbar(_SlideEditorItem active) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        border: Border.symmetric(
          horizontal: BorderSide(color: Colors.grey.shade200),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: QuillSimpleToolbar(
        controller: active.quillController,
        config: QuillSimpleToolbarConfig(
          multiRowsDisplay: false,
          showUndo: true,
          showRedo: true,
          showBoldButton: true,
          showItalicButton: true,
          showListBullets: true,
          showListNumbers: true,
          showCodeBlock: true,
          showInlineCode: true,
          showFontFamily: false,
          showFontSize: false,
          showUnderLineButton: false,
          showStrikeThrough: false,
          showColorButton: false,
          showBackgroundColorButton: false,
          showClearFormat: false,
          showAlignmentButtons: false,
          showHeaderStyle: false,
          showQuote: false,
          showIndent: false,
          showLink: false,
          showSearchButton: false,
          showSubscript: false,
          showSuperscript: false,
          showListCheck: false,
          showSmallButton: false,
          showDividers: false,
          showDirection: false,
          customButtons: [
            QuillToolbarCustomButtonOptions(
              tooltip: 'Tambah Gambar',
              icon: const Icon(Icons.image_outlined,
                  size: 20, color: AppColors.himfoBlue),
              onPressed: _insertImage,
            ),
            QuillToolbarCustomButtonOptions(
              tooltip: 'Tambah Video',
              icon: const Icon(Icons.videocam_outlined,
                  size: 20, color: AppColors.himfoBlue),
              onPressed: _insertVideo,
            ),
          ],
        ),
      ),
    );
  }
}

/// Halaman Preview Slide live untuk Admin — menampilkan chapter persis seperti
/// tampilan baca mahasiswa (`SubChapterDetailScreen`) sebelum disimpan.
class _ChapterSlidePreviewPage extends StatefulWidget {
  final String chapterTitle;
  final List<Map<String, dynamic>> contentDelta;
  final bool isQuizless;
  final int initialSlideIndex;

  const _ChapterSlidePreviewPage({
    required this.chapterTitle,
    required this.contentDelta,
    required this.isQuizless,
    required this.initialSlideIndex,
  });

  @override
  State<_ChapterSlidePreviewPage> createState() =>
      _ChapterSlidePreviewPageState();
}

class _ChapterSlidePreviewPageState extends State<_ChapterSlidePreviewPage> {
  late final PageController _pageController;
  final List<QuillController> _controllers = [];
  final List<FocusNode> _focusNodes = [];
  final List<ScrollController> _scrollControllers = [];
  int _currentSlide = 0;

  @override
  void initState() {
    super.initState();
    final slides = QuillSlideSplitter.split(
      widget.contentDelta,
      chapterTitle: widget.chapterTitle,
    );

    for (final slide in slides) {
      Document doc;
      try {
        doc = Document.fromJson(slide);
      } catch (_) {
        doc = Document()..insert(0, 'Konten belum tersedia.\n');
      }
      _controllers.add(QuillController(
        document: doc,
        selection: const TextSelection.collapsed(offset: 0),
        readOnly: true,
      ));
      _focusNodes.add(FocusNode(canRequestFocus: false));
      _scrollControllers.add(ScrollController());
    }

    _currentSlide = widget.initialSlideIndex.clamp(0, _controllers.length - 1);
    _pageController = PageController(initialPage: _currentSlide);
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    for (final s in _scrollControllers) {
      s.dispose();
    }
    _pageController.dispose();
    super.dispose();
  }

  DefaultStyles _buildPreviewStyles(BuildContext context) {
    final baseFont = Theme.of(context).textTheme.bodyMedium?.fontFamily;
    return DefaultStyles(
      h2: DefaultTextBlockStyle(
        TextStyle(
          fontFamily: baseFont,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF111827),
          height: 1.32,
        ),
        const HorizontalSpacing(0, 0),
        const VerticalSpacing(0, 14),
        const VerticalSpacing(0, 0),
        null,
      ),
      paragraph: DefaultTextBlockStyle(
        TextStyle(
          fontFamily: baseFont,
          fontSize: 15,
          color: const Color(0xFF222222),
          height: 1.55,
        ),
        const HorizontalSpacing(0, 0),
        const VerticalSpacing(0, 12),
        const VerticalSpacing(0, 0),
        null,
      ),
      code: DefaultTextBlockStyle(
        const TextStyle(
          fontFamily: 'monospace',
          fontSize: 13.5,
          color: Color(0xFF0F172A),
          height: 1.5,
        ),
        const HorizontalSpacing(12, 12),
        const VerticalSpacing(8, 12),
        const VerticalSpacing(2, 2),
        BoxDecoration(
          color: const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = _controllers.length;
    final isFirst = _currentSlide == 0;
    final isLast = _currentSlide >= total - 1;
    final gap = total > 7 ? 4.0 : 6.0;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Container(
            padding:
                EdgeInsets.only(top: MediaQuery.of(context).padding.top + 8),
            decoration: const BoxDecoration(
              color: AppColors.himfoBlue,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(28),
                bottomRight: Radius.circular(28),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close, color: Colors.white),
                      ),
                      Expanded(
                        child: Text(
                          widget.chapterTitle,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            height: 1.25,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'Preview',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
                  child: Row(
                    children: List.generate(total, (idx) {
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                              right: idx < total - 1 ? gap : 0),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            height: 7,
                            decoration: BoxDecoration(
                              color: idx == _currentSlide
                                  ? Colors.white
                                  : Colors.white.withValues(alpha: 0.42),
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: total,
              onPageChanged: (i) => setState(() => _currentSlide = i),
              itemBuilder: (context, index) {
                return QuillEditor(
                  controller: _controllers[index],
                  scrollController: _scrollControllers[index],
                  focusNode: _focusNodes[index],
                  config: QuillEditorConfig(
                    scrollable: true,
                    autoFocus: false,
                    expands: false,
                    showCursor: false,
                    padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
                    customStyles: _buildPreviewStyles(context),
                    embedBuilders: FlutterQuillEmbeds.defaultEditorBuilders(),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
          child: Row(
            children: [
              Material(
                color: isFirst
                    ? const Color(0xFFD9D9D9)
                    : const Color(0xFFE3F0FC),
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: isFirst
                      ? null
                      : () => _pageController.animateToPage(
                            _currentSlide - 1,
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeOutCubic,
                          ),
                  child: SizedBox(
                    width: 52,
                    height: 52,
                    child: Icon(
                      Icons.chevron_left_rounded,
                      size: 30,
                      color: isFirst
                          ? const Color(0xFF6B7280)
                          : AppColors.himfoBlue,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () {
                      if (!isLast) {
                        _pageController.animateToPage(
                          _currentSlide + 1,
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeOutCubic,
                        );
                      } else {
                        Navigator.of(context).pop();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.himfoBlue,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          !isLast
                              ? 'Lanjut'
                              : (widget.isQuizless
                                  ? 'Tutup Preview'
                                  : 'Kerjakan Quiz (Preview)'),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          !isLast
                              ? Icons.arrow_forward
                              : (widget.isQuizless
                                  ? Icons.check_circle_outline
                                  : Icons.edit_outlined),
                          size: 20,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
