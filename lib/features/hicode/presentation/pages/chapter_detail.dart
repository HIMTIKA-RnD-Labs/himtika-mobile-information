import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:himtika_mobile_information/core/injection_container.dart';
import 'package:himtika_mobile_information/features/hicode/domain/entities/hicode_chapter.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/bloc/chapter_detail/chapter_detail_bloc.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/bloc/sub_chapter_detail/sub_chapter_detail_bloc.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/pages/final_practice_detail.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/pages/information_screen.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/pages/sub_chapter_detail.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/utils/hicode_ui_helpers.dart';

class MaterialDetailScreen extends StatelessWidget {
  final String materialId;
  final String userName;

  const MaterialDetailScreen({
    super.key,
    required this.materialId,
    required this.userName,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<MaterialDetailBloc>()
        ..add(FetchDetailData(materialId: materialId)),
      child: _MaterialDetailView(
        materialId: materialId,
        userName: userName,
      ),
    );
  }
}

class _MaterialDetailView extends StatefulWidget {
  final String materialId;
  final String userName;

  const _MaterialDetailView({
    required this.materialId,
    required this.userName,
  });

  @override
  State<_MaterialDetailView> createState() => _MaterialDetailViewState();
}

class _MaterialDetailViewState extends State<_MaterialDetailView> {
  final TextEditingController _searchController = TextEditingController();
  bool _progressChanged = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();
    context
        .read<MaterialDetailBloc>()
        .add(const SearchChaptersChanged(query: ''));
  }

  Future<void> _refreshData() {
    final completer = Completer<void>();
    context.read<MaterialDetailBloc>().add(
          FetchDetailData(
            materialId: widget.materialId,
            completer: completer,
          ),
        );
    return completer.future;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        Navigator.of(context).pop(_progressChanged);
      },
      child: Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        top: false,
        child: BlocConsumer<MaterialDetailBloc, MaterialDetailState>(
          listenWhen: (prev, curr) =>
              curr.status == MaterialDetailStatus.failure &&
              curr.chapters.isNotEmpty &&
              (prev.status != curr.status ||
                  prev.errorMessage != curr.errorMessage),
          listener: (context, state) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(
                    state.errorMessage ?? 'Gagal memperbarui daftar chapter.',
                  ),
                  backgroundColor: Colors.red,
                ),
              );
          },
          builder: (context, state) {
            if (state.status == MaterialDetailStatus.loading &&
                state.chapters.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.status == MaterialDetailStatus.failure &&
                state.chapters.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.cloud_off_rounded,
                          size: 48, color: Colors.grey.shade400),
                      const SizedBox(height: 12),
                      Text(
                        state.errorMessage ?? 'Gagal memuat data.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey.shade700),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _refreshData,
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: const Text('Coba Lagi'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0175C8),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }
            if (state.status == MaterialDetailStatus.success ||
                state.chapters.isNotEmpty) {
              final displayedChapters = state.filteredChapters;
              final isSearching = state.searchQuery.trim().isNotEmpty;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildBlueHeader(context, state),
                  Expanded(
                    child: state.chapters.isEmpty
                        ? _buildNotFoundWidget()
                        : RefreshIndicator(
                            onRefresh: _refreshData,
                            child: isSearching && displayedChapters.isEmpty
                                ? _buildSearchEmptyWidget(state.searchQuery)
                                : ListView.separated(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    padding: const EdgeInsets.all(16),
                                    itemCount: isSearching
                                        ? displayedChapters.length
                                        : displayedChapters.length + 1,
                                    itemBuilder: (context, index) {
                                      if (index < displayedChapters.length) {
                                        return _buildSubChapterItem(
                                          context,
                                          state,
                                          displayedChapters[index],
                                        );
                                      } else {
                                        final materialName =
                                            state.title ?? 'Materi';
                                        return _buildFinalPracticeItem(
                                          context,
                                          materialName,
                                          state.finalPracticeStatus,
                                          '${state.finalPracticeQuestionCount} Soal Pilihan Ganda',
                                          state.finalPracticeQuestionCount,
                                        );
                                      }
                                    },
                                    separatorBuilder: (context, index) =>
                                        const SizedBox(height: 12),
                                  ),
                          ),
                  ),
                ],
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    ),
    );
  }

  Widget _buildBlueHeader(BuildContext context, MaterialDetailState state) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Color(0xFF0175C8),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
        image: DecorationImage(
          image: AssetImage('src/features/hicode/images/pattern_card.png'),
          fit: BoxFit.cover,
          opacity: 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: MediaQuery.of(context).padding.top),
          _buildTopIconBar(context),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeaderContent(
                  title: state.title ?? 'Materi',
                  description: state.description ?? '',
                ),
                const SizedBox(height: 18),
                _buildSearchBar(state.searchQuery),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(String currentQuery) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          context
              .read<MaterialDetailBloc>()
              .add(SearchChaptersChanged(query: value));
        },
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'Cari materi....',
          hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
          prefixIcon: Icon(Icons.search_rounded, color: Colors.grey.shade500),
          suffixIcon: currentQuery.isNotEmpty
              ? IconButton(
                  onPressed: _clearSearch,
                  icon: Icon(Icons.close_rounded,
                      size: 20, color: Colors.grey.shade500),
                )
              : null,
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        ),
      ),
    );
  }

  Widget _buildTopIconBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).pop(_progressChanged),
            icon: Image.asset('src/features/hicode/materi/kembali.png',
                width: 32, height: 32, color: Colors.white),
          ),
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const InformationScreen()),
              );
            },
            icon: Image.asset('src/features/hicode/materi/informasi.png',
                width: 28, height: 28, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderContent(
      {required String title, required String description}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        if (description.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            description,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13.5,
              height: 1.45,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSubChapterItem(
    BuildContext context,
    MaterialDetailState state,
    HiCodeChapter chapter,
  ) {
    final String? materialIconUrl = state.materialIconPath;
    final String materialTitle = state.title ?? 'Materi';

    IconData? statusIcon;
    Color statusColor;
    String statusText;
    Color cardColor = Colors.white;
    Color borderColor = Colors.lightBlue.shade100;
    final bool isTapEnabled = !chapter.isLocked;

    if (chapter.isLocked) {
      statusIcon = Icons.lock_outline;
      statusColor = Colors.grey.shade500;
      statusText = 'Terkunci';
      cardColor = Colors.grey.shade100;
      borderColor = Colors.grey.shade300;
    } else if (chapter.isCompleted) {
      statusIcon = Icons.check_circle;
      statusColor = Colors.green.shade600;
      statusText = 'Sudah Selesai';
      borderColor = Colors.green.shade200;
    } else {
      statusIcon = Icons.play_circle_outline;
      statusColor = Colors.red.shade500;
      statusText = 'Belum Selesai';
      borderColor = Colors.lightBlue.shade100;
    }

    return InkWell(
      onTap: isTapEnabled
          ? () async {
              final bool? quizResult = await Navigator.of(context).push<bool>(
                MaterialPageRoute(
                  builder: (_) => BlocProvider(
                    create: (context) => sl<SubChapterDetailBloc>(),
                    child: SubChapterDetailScreen(
                      subChapterId: chapter.id,
                      userName: widget.userName,
                      materialId: widget.materialId,
                      materialTitle: state.title,
                    ),
                  ),
                ),
              );

              if (quizResult == true && mounted) {
                _progressChanged = true;
                await _refreshData();
              }
            }
          : null,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            SizedBox(
              width: 48,
              height: 48,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  HiCodeMaterialIconBox(
                    materialTitle: materialTitle,
                    imageUrl: materialIconUrl,
                    themeColor: const Color(0xFF0175C8),
                    size: 48,
                    borderRadius: 10,
                  ),
                  if (chapter.isCompleted || chapter.isLocked)
                    Positioned(
                      bottom: -4,
                      right: -4,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: cardColor,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          statusIcon,
                          color: statusColor,
                          size: 18,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    chapter.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: Color(0xFF111827),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${chapter.details} • $statusText',
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            if (isTapEnabled)
              Icon(Icons.arrow_forward_ios,
                  size: 15, color: Colors.lightBlue.shade400),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchEmptyWidget(String query) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(32),
      children: [
        const SizedBox(height: 36),
        Icon(Icons.search_off_rounded, size: 64, color: Colors.grey.shade400),
        const SizedBox(height: 12),
        const Text(
          'Chapter Tidak Ditemukan',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Text(
          'Tidak ada chapter yang cocok dengan "$query".',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey.shade600, fontSize: 13.5),
        ),
        const SizedBox(height: 16),
        Center(
          child: TextButton.icon(
            onPressed: _clearSearch,
            icon: const Icon(Icons.clear_rounded, size: 18),
            label: const Text('Reset Pencarian'),
          ),
        ),
      ],
    );
  }

  Widget _buildNotFoundWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset('src/features/hicode/materi/empty_box.png', width: 150),
          const SizedBox(height: 16),
          const Text('Chapter Tidak Ditemukan',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Belum ada chapter untuk materi ini.',
              style: TextStyle(color: Colors.grey.shade600)),
        ],
      ),
    );
  }

  Widget _buildFinalPracticeItem(
    BuildContext context,
    String materialName,
    String status,
    String details,
    int questionCount,
  ) {
    final bool isLocked = status == 'locked';
    final IconData statusIcon = isLocked
        ? Icons.lock_outline_rounded
        : Icons.assignment_turned_in_outlined;
    final Color badgeBg =
        isLocked ? const Color(0xFF4DD0E1) : Colors.orange.shade100;
    final Color badgeFg = isLocked ? Colors.white : Colors.orange.shade800;
    final Color statusColor =
        isLocked ? Colors.red.shade500 : Colors.orange.shade700;
    final String statusText =
        isLocked ? 'Belum Dapat Dikerjakan' : 'Kerjakan Sekarang';
    final Color cardColor = isLocked ? Colors.white : Colors.white;
    final Color borderColor =
        isLocked ? Colors.lightBlue.shade100 : Colors.orange.shade200;
    final bool isTapEnabled = !isLocked;

    return InkWell(
      onTap: isTapEnabled
          ? () async {
              final bool? finalResult = await Navigator.of(context).push<bool>(
                MaterialPageRoute(
                  builder: (_) => FinalExamDetailScreen(
                    materialName: materialName,
                    materialId: widget.materialId,
                    questionCount: questionCount,
                    userName: widget.userName,
                  ),
                ),
              );
              if (finalResult == true && mounted) {
                _progressChanged = true;
                await _refreshData();
              }
            }
          : null,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: badgeBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(statusIcon, color: badgeFg, size: 28),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Latihan Soal Final',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: Color(0xFF111827),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '$details • $statusText',
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            if (isTapEnabled)
              Icon(Icons.arrow_forward_ios,
                  size: 15, color: Colors.orange.shade400),
          ],
        ),
      ),
    );
  }
}
