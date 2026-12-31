import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_quill_extensions/flutter_quill_extensions.dart';
import 'package:himtika_mobile_information/core/injection_container.dart';
import 'package:himtika_mobile_information/core/theme/app_colors.dart';
import 'package:himtika_mobile_information/features/auth/domain/usecases/get_current_user.dart';
import 'package:himtika_mobile_information/features/hicode/data/datasources/hicode_resume_storage.dart';
import 'package:himtika_mobile_information/features/hicode/domain/entities/hicode_resume_data.dart';
import 'package:himtika_mobile_information/features/hicode/domain/usecases/update_scroll_position.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/bloc/sub_chapter_detail/sub_chapter_detail_bloc.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/pages/information_screen.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/pages/quiz_screen.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/utils/quill_slide_splitter.dart';

class SubChapterDetailScreen extends StatefulWidget {
  final String subChapterId;
  final String userName;
  final String? materialId;
  final String? materialTitle;
  final int? initialSlideIndex;

  const SubChapterDetailScreen({
    super.key,
    required this.subChapterId,
    required this.userName,
    this.materialId,
    this.materialTitle,
    this.initialSlideIndex,
  });

  @override
  State<SubChapterDetailScreen> createState() => _SubChapterDetailScreenState();
}

class _SubChapterDetailScreenState extends State<SubChapterDetailScreen> {
  late final PageController _pageController;
  final UpdateScrollPosition _updateScrollPosition = sl<UpdateScrollPosition>();
  final GetCurrentUser _getCurrentUser = sl<GetCurrentUser>();
  final HiCodeResumeStorage _resumeStorage =
      sl.isRegistered<HiCodeResumeStorage>()
          ? sl<HiCodeResumeStorage>()
          : HiCodeResumeStorage();

  late SubChapterDetailBloc _bloc;
  Timer? _debounceTimer;
  String? _currentUserId;
  String? _userLoadError;
  late final List<EmbedBuilder> _embedBuilders;
  DefaultStyles? _cachedReaderStyles;

  List<QuillController> _slideControllers = [];
  List<FocusNode> _slideFocusNodes = [];
  List<ScrollController> _slideScrollControllers = [];
  int _currentSlide = 0;
  bool _isSlidesReady = false;
  bool _isCompletingQuizless = false;
  int? _lastSyncedSlide;
  bool _lastSyncedReachedEnd = false;
  Future<void>? _inFlightSync;

  @override
  void initState() {
    super.initState();
    final safeInitialPage =
        (widget.initialSlideIndex != null && widget.initialSlideIndex! >= 0)
            ? widget.initialSlideIndex!
            : 0;
    _pageController = PageController(initialPage: safeInitialPage);
    _bloc = context.read<SubChapterDetailBloc>();
    _embedBuilders = FlutterQuillEmbeds.defaultEditorBuilders();
    _loadCurrentUserAndChapter();
  }

  Future<void> _loadCurrentUserAndChapter() async {
    if (mounted) {
      setState(() => _userLoadError = null);
    }
    try {
      final user = await _getCurrentUser();
      if (!mounted) return;
      if (user != null) {
        setState(() {
          _currentUserId = user.id;
        });
        _bloc.add(FetchSubChapterData(
          subChapterId: widget.subChapterId,
          userId: _currentUserId!,
        ));
      } else {
        setState(() => _userLoadError = 'Pengguna tidak ditemukan. Silakan login ulang.');
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _userLoadError = 'Gagal memuat profil pengguna. Periksa koneksi internet Anda.';
      });
    }
  }

  /// Menginisialisasi controller Quill untuk tiap slide dari hasil pemecahan konten,
  /// lalu memulihkan posisi slide terakhir yang tersimpan jika indeksnya valid.
  void _initializeSlides(
    List<dynamic> contentJson, {
    String? chapterTitle,
    double savedPosition = 0.0,
  }) {
    if (_isSlidesReady) return;

    final slideDeltas = QuillSlideSplitter.split(
      contentJson,
      chapterTitle: chapterTitle,
    );

    final controllers = <QuillController>[];
    final focusNodes = <FocusNode>[];
    final scrollControllers = <ScrollController>[];

    for (final delta in slideDeltas) {
      Document doc;
      try {
        doc = Document.fromJson(delta);
      } catch (e) {
        doc = Document()
          ..insert(0, 'Gagal memuat bagian materi ini.\n');
      }
      controllers.add(QuillController(
        document: doc,
        selection: const TextSelection.collapsed(offset: 0),
        readOnly: true,
      ));
      focusNodes.add(FocusNode(canRequestFocus: false));
      scrollControllers.add(ScrollController());
    }

    int initialSlide = 0;
    final explicitSlide = widget.initialSlideIndex;
    if (explicitSlide != null &&
        explicitSlide >= 0 &&
        explicitSlide < controllers.length) {
      initialSlide = explicitSlide;
    } else {
      final candidateIndex = savedPosition.round();
      if (savedPosition >= 0 &&
          savedPosition == candidateIndex.toDouble() &&
          candidateIndex > 0 &&
          candidateIndex < controllers.length) {
        initialSlide = candidateIndex;
      }
    }

    _disposeSlideControllers();
    _slideControllers = controllers;
    _slideFocusNodes = focusNodes;
    _slideScrollControllers = scrollControllers;
    _currentSlide = initialSlide;
    _lastSyncedSlide = initialSlide;
    _lastSyncedReachedEnd = _bloc.state.isQuizUnlocked;

    _saveLocalResume(initialSlide, chapterTitle: chapterTitle);

    if (mounted) {
      setState(() => _isSlidesReady = true);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_pageController.hasClients) {
        final currentPage = _pageController.page?.round();
        if (currentPage != initialSlide) {
          _pageController.jumpToPage(initialSlide);
        }
      }
      if (_currentSlide >= _slideControllers.length - 1) {
        _markLastSlideReached();
      }
    });
  }

  /// Menyimpan indeks slide dan status selesai baca ke Supabase hanya jika nilainya
  /// berubah dari sinkronisasi terakhir, dan mengembalikan state jika request gagal
  /// agar bisa dicoba ulang.
  Future<bool> _syncProgressIfNeeded(int slideIndex, bool reachedEnd) async {
    if (_currentUserId == null) return false;
    final effectiveReachedEnd =
        _lastSyncedReachedEnd || _bloc.state.isQuizUnlocked || reachedEnd;
    if (_lastSyncedSlide == slideIndex &&
        _lastSyncedReachedEnd == effectiveReachedEnd) {
      if (_inFlightSync != null) {
        await _inFlightSync;
      }
      return true;
    }

    final prevSlide = _lastSyncedSlide;
    final prevReachedEnd = _lastSyncedReachedEnd;
    _lastSyncedSlide = slideIndex;
    _lastSyncedReachedEnd = effectiveReachedEnd;
    bool succeeded = true;
    late final Future<void> trackedFuture;
    trackedFuture = _updateScrollPosition(
      widget.subChapterId,
      slideIndex.toDouble(),
      effectiveReachedEnd,
    ).catchError((_) {
      succeeded = false;
      if (_lastSyncedSlide == slideIndex) {
        _lastSyncedSlide = prevSlide;
        _lastSyncedReachedEnd = prevReachedEnd;
      }
    }).whenComplete(() {
      if (identical(_inFlightSync, trackedFuture)) {
        _inFlightSync = null;
      }
    });
    _inFlightSync = trackedFuture;
    await trackedFuture;
    return succeeded;
  }

  /// Membuka status kuis di BLoC dan mengirim progres selesai baca ke Supabase
  /// saat user mencapai slide terakhir.
  void _markLastSlideReached() {
    if (!_bloc.state.isQuizUnlocked) {
      _bloc.add(const QuizManuallyUnlocked());
    }
    _syncProgressIfNeeded(_currentSlide, true);
  }

  void _saveLocalResume(int slideIndex, {String? chapterTitle}) {
    final userId = _currentUserId;
    if (userId == null || userId.isEmpty) return;
    _resumeStorage.save(
      userId,
      HiCodeResumeData(
        chapterId: widget.subChapterId,
        materialId: widget.materialId,
        materialTitle: widget.materialTitle,
        chapterTitle: chapterTitle ?? _bloc.state.title,
        slideIndex: slideIndex,
        totalSlides: _slideControllers.length,
        updatedAt: DateTime.now(),
      ),
    );
  }

  /// Memperbarui indeks slide aktif saat halaman digeser, langsung menyimpan jika
  /// mencapai slide terakhir atau menunda 1,2 detik (debounce) untuk slide tengah.
  void _onPageChanged(int index) {
    if (!mounted) return;
    setState(() {
      _currentSlide = index;
    });
    _saveLocalResume(index);

    final isLastSlide = index >= _slideControllers.length - 1;
    if (isLastSlide) {
      _debounceTimer?.cancel();
      _markLastSlideReached();
      return;
    }

    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 1200), () {
      if (mounted) {
        _syncProgressIfNeeded(_currentSlide, false);
      }
    });
  }

  /// Menggeser tampilan baca ke slide sebelumnya jika tidak berada di slide pertama.
  void _goToPreviousSlide() {
    if (_currentSlide <= 0 || !_pageController.hasClients) return;
    _pageController.animateToPage(
      _currentSlide - 1,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  /// Menggeser tampilan baca ke slide berikutnya jika belum di slide terakhir.
  void _goToNextSlide() {
    if (_currentSlide >= _slideControllers.length - 1 ||
        !_pageController.hasClients) {
      return;
    }
    _pageController.animateToPage(
      _currentSlide + 1,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  /// Melompat langsung ke slide dengan indeks [index] saat segmen progress bar ditekan.
  void _jumpToSlide(int index) {
    if (index < 0 ||
        index >= _slideControllers.length ||
        index == _currentSlide ||
        !_pageController.hasClients) {
      return;
    }
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  /// Menjalankan aksi tombol akhir pada slide terakhir: menyimpan progres lalu
  /// menutup halaman untuk chapter hanya-baca, atau membuka halaman kuis chapter.
  Future<void> _handleFinalAction(SubChapterDetailState state) async {
    if (state.isQuizless) {
      if (_isCompletingQuizless) return;
      setState(() => _isCompletingQuizless = true);
      try {
        final synced = await _syncProgressIfNeeded(_currentSlide, true);
        if (!mounted) return;
        if (synced) {
          Navigator.of(context).pop(true);
        } else {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              const SnackBar(
                content: Text(
                  'Gagal menyimpan progres baca. Periksa koneksi lalu coba lagi.',
                ),
                backgroundColor: Colors.red,
              ),
            );
        }
      } finally {
        if (mounted) {
          setState(() => _isCompletingQuizless = false);
        }
      }
      return;
    }

    final quizResult = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => QuizScreen(
          quizId: widget.subChapterId,
          chapterTitle: state.title ?? 'Chapter Quiz',
          userName: widget.userName,
        ),
      ),
    );
    if (quizResult == true && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  void _disposeSlideControllers() {
    for (final c in _slideControllers) {
      c.dispose();
    }
    for (final f in _slideFocusNodes) {
      f.dispose();
    }
    for (final s in _slideScrollControllers) {
      s.dispose();
    }
    _slideControllers = [];
    _slideFocusNodes = [];
    _slideScrollControllers = [];
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    if (_currentUserId != null && _isSlidesReady) {
      _saveLocalResume(_currentSlide);
      final reachedEnd = _bloc.state.isQuizUnlocked ||
          (_slideControllers.isNotEmpty &&
              _currentSlide >= _slideControllers.length - 1);
      _syncProgressIfNeeded(_currentSlide, reachedEnd);
    }
    _disposeSlideControllers();
    _pageController.dispose();
    super.dispose();
  }

  DefaultStyles _buildReaderStyles(BuildContext context) {
    final baseFont = Theme.of(context).textTheme.bodyMedium?.fontFamily;
    return DefaultStyles(
      h1: DefaultTextBlockStyle(
        TextStyle(
          fontFamily: baseFont,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF111827),
          height: 1.3,
        ),
        const HorizontalSpacing(0, 0),
        const VerticalSpacing(4, 12),
        const VerticalSpacing(0, 0),
        null,
      ),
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
      h3: DefaultTextBlockStyle(
        TextStyle(
          fontFamily: baseFont,
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF1F2937),
          height: 1.35,
        ),
        const HorizontalSpacing(0, 0),
        const VerticalSpacing(8, 8),
        const VerticalSpacing(0, 0),
        null,
      ),
      paragraph: DefaultTextBlockStyle(
        TextStyle(
          fontFamily: baseFont,
          fontSize: 15,
          fontWeight: FontWeight.w400,
          color: const Color(0xFF222222),
          height: 1.55,
        ),
        const HorizontalSpacing(0, 0),
        const VerticalSpacing(0, 12),
        const VerticalSpacing(0, 0),
        null,
      ),
      lists: DefaultListBlockStyle(
        TextStyle(
          fontFamily: baseFont,
          fontSize: 15,
          fontWeight: FontWeight.w400,
          color: const Color(0xFF222222),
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
        const HorizontalSpacing(12, 12),
        const VerticalSpacing(8, 12),
        const VerticalSpacing(2, 2),
        BoxDecoration(
          color: const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
      ),
      inlineCode: InlineCodeStyle(
        style: const TextStyle(
          fontFamily: 'monospace',
          fontSize: 13.5,
          color: Color(0xFF0369A1),
          backgroundColor: Color(0xFFF0F9FF),
        ),
        radius: const Radius.circular(4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: BlocConsumer<SubChapterDetailBloc, SubChapterDetailState>(
        listener: (context, state) {
          if (state.status == SubChapterDetailStatus.success) {
            if (!_isSlidesReady) {
              _initializeSlides(
                state.contentBlocks,
                chapterTitle: state.title,
                savedPosition: state.lastScrollPosition,
              );
            }
          } else if (state.status == SubChapterDetailStatus.failure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage ?? 'Gagal memuat materi.'),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          if (_userLoadError != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(_userLoadError!, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _loadCurrentUserAndChapter,
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }
          if ((state.status == SubChapterDetailStatus.loading ||
                  state.status == SubChapterDetailStatus.initial) ||
              _currentUserId == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.status == SubChapterDetailStatus.failure) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      state.errorMessage ?? 'Gagal memuat materi.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        if (_currentUserId != null) {
                          setState(() => _isSlidesReady = false);
                          _bloc.add(FetchSubChapterData(
                            subChapterId: widget.subChapterId,
                            userId: _currentUserId!,
                          ));
                        }
                      },
                      child: const Text('Coba Lagi'),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      child: const Text('Kembali'),
                    ),
                  ],
                ),
              ),
            );
          }

          return Column(
            children: [
              _buildBlueHeader(context, state),
              Expanded(
                child: !_isSlidesReady || _slideControllers.isEmpty
                    ? const Center(child: Text('Memuat konten...'))
                    : PageView.builder(
                        controller: _pageController,
                        itemCount: _slideControllers.length,
                        onPageChanged: _onPageChanged,
                        itemBuilder: (context, index) {
                          _cachedReaderStyles ??= _buildReaderStyles(context);
                          return QuillEditor(
                            controller: _slideControllers[index],
                            scrollController: _slideScrollControllers[index],
                            focusNode: _slideFocusNodes[index],
                            config: QuillEditorConfig(
                              scrollable: true,
                              autoFocus: false,
                              expands: false,
                              showCursor: false,
                              padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
                              customStyles: _cachedReaderStyles,
                              embedBuilders: _embedBuilders,
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar:
          BlocBuilder<SubChapterDetailBloc, SubChapterDetailState>(
        builder: (context, state) {
          if (state.status != SubChapterDetailStatus.success ||
              !_isSlidesReady ||
              _slideControllers.isEmpty) {
            return const SizedBox.shrink();
          }
          return _buildBottomBar(context, state);
        },
      ),
    );
  }

  Widget _buildBlueHeader(BuildContext context, SubChapterDetailState state) {
    final totalSlides = _slideControllers.length;
    final segmentGap = totalSlides > 7 ? 4.0 : 6.0;

    return Container(
      padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 8),
      decoration: const BoxDecoration(
        color: AppColors.himfoBlue,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
        image: DecorationImage(
          image: AssetImage('src/features/hicode/images/pattern_card.png'),
          fit: BoxFit.cover,
          opacity: 0.25,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Image.asset(
                    'src/features/hicode/materi/kembali.png',
                    width: 30,
                    height: 30,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    state.title ?? 'Memuat...',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.w600,
                      height: 1.25,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const InformationScreen(),
                      ),
                    );
                  },
                  icon: Image.asset(
                    'src/features/hicode/materi/informasi.png',
                    width: 28,
                    height: 28,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          if (totalSlides > 0) ...[
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
              child: Row(
                children: List.generate(totalSlides, (index) {
                  final isActive = index == _currentSlide;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: index < totalSlides - 1 ? segmentGap : 0,
                      ),
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _jumpToSlide(index),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOut,
                            height: 7,
                            decoration: BoxDecoration(
                              color: isActive
                                  ? Colors.white
                                  : Colors.white.withValues(alpha: 0.42),
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ] else
            const SizedBox(height: 16),
        ],
      ),
    );
  }

  /// Membangun bar navigasi bawah yang memuat tombol mundur slide dan tombol utama
  /// (`Lanjut`, `Kerjakan Quiz`, atau `Selesai & Lanjutkan` pada slide terakhir).
  Widget _buildBottomBar(BuildContext context, SubChapterDetailState state) {
    final bool isFirstSlide = _currentSlide == 0;
    final bool isLastSlide = _currentSlide >= _slideControllers.length - 1;

    final String primaryLabel = !isLastSlide
        ? 'Lanjut'
        : (state.isQuizless ? 'Selesai & Lanjutkan' : 'Kerjakan Quiz');
    final IconData primaryIcon = !isLastSlide
        ? Icons.arrow_forward
        : (state.isQuizless
            ? Icons.check_circle_outline
            : Icons.edit_outlined);

    return SafeArea(
      top: false,
      child: Container(
        color: Colors.white,
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
        child: Row(
          children: [
            Material(
              color: isFirstSlide
                  ? const Color(0xFFD9D9D9)
                  : const Color(0xFFE3F0FC),
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: isFirstSlide ? null : _goToPreviousSlide,
                child: SizedBox(
                  width: 52,
                  height: 52,
                  child: Icon(
                    Icons.chevron_left_rounded,
                    size: 30,
                    color: isFirstSlide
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
                  onPressed: _isCompletingQuizless
                      ? null
                      : () {
                          if (!isLastSlide) {
                            _goToNextSlide();
                          } else {
                            _handleFinalAction(state);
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
                  child: _isCompletingQuizless
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              primaryLabel,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(primaryIcon, size: 20, color: Colors.white),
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
}
