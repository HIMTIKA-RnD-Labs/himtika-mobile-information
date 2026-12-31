import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:himtika_mobile_information/core/injection_container.dart';
import 'package:himtika_mobile_information/features/hicode/domain/entities/hicode_category.dart';
import 'package:himtika_mobile_information/features/hicode/domain/entities/hicode_category_detail.dart';
import 'package:himtika_mobile_information/features/hicode/domain/entities/hicode_material.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/bloc/category_detail/category_detail_bloc.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/pages/chapter_detail.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/pages/information_screen.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/pages/leaderboard_screen.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/pages/overall_exam.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/utils/hicode_ui_helpers.dart';

class CategoryDetailScreen extends StatelessWidget {
  final String categoryId;
  final String userName;
  final HiCodeCategory? initialCategory;

  const CategoryDetailScreen({
    super.key,
    required this.categoryId,
    required this.userName,
    this.initialCategory,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<CategoryDetailBloc>()
        ..add(FetchCategoryDetail(categoryId: categoryId)),
      child: _CategoryDetailView(
        categoryId: categoryId,
        userName: userName,
        initialCategory: initialCategory,
      ),
    );
  }
}

class _CategoryDetailView extends StatefulWidget {
  final String categoryId;
  final String userName;
  final HiCodeCategory? initialCategory;

  const _CategoryDetailView({
    required this.categoryId,
    required this.userName,
    this.initialCategory,
  });

  @override
  State<_CategoryDetailView> createState() => _CategoryDetailViewState();
}

class _CategoryDetailViewState extends State<_CategoryDetailView> {
  bool _progressChanged = false;

  Future<void> _refresh(BuildContext context) {
    final completer = Completer<void>();
    context
        .read<CategoryDetailBloc>()
        .add(RefreshCategoryDetail(completer: completer));
    return completer.future;
  }

  Future<void> _openMaterialDetail(
    BuildContext context,
    HiCodeMaterial material,
  ) async {
    final bool? changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => MaterialDetailScreen(
          materialId: material.id,
          userName: widget.userName,
        ),
      ),
    );
    if (changed == true && mounted) {
      _progressChanged = true;
      await _refresh(this.context);
    }
  }

  Future<void> _openOverallExam(
    BuildContext context,
    HiCodeCategoryDetail detail,
  ) async {
    final bool? changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => OverallExamScreen(
          userName: widget.userName,
          categoryId: detail.id,
          categoryName: detail.name,
          materialTitles:
              detail.materials.map((m) => m.displayShortTitle).toList(),
          examQuestionCount: detail.examQuestionCount,
        ),
      ),
    );
    if (changed == true && mounted) {
      _progressChanged = true;
      await _refresh(this.context);
    }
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
      backgroundColor: const Color(0xFFF6F8FA),
      body: SafeArea(
        top: false,
        child: BlocConsumer<CategoryDetailBloc, CategoryDetailState>(
          listenWhen: (prev, curr) =>
              curr.status == CategoryDetailStatus.failure &&
              curr.detail != null &&
              (prev.status != curr.status ||
                  prev.errorMessage != curr.errorMessage),
          listener: (context, state) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(
                    state.errorMessage ?? 'Gagal memperbarui detail bidang.',
                  ),
                  backgroundColor: Colors.red,
                ),
              );
          },
          builder: (context, state) {
            final detail = state.detail;
            final headerTitle =
                detail?.name ?? widget.initialCategory?.name ?? 'Detail Bidang';
            final headerDescription = detail?.description.isNotEmpty == true
                ? detail!.description
                : (widget.initialCategory?.description ?? '');

            if (state.status == CategoryDetailStatus.loading &&
                detail == null) {
              return Column(
                children: [
                  _buildBlueHeader(
                    context,
                    title: headerTitle,
                    description: headerDescription,
                  ),
                  const Expanded(
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ],
              );
            }

            if (state.status == CategoryDetailStatus.failure &&
                detail == null) {
              return Column(
                children: [
                  _buildBlueHeader(
                    context,
                    title: headerTitle,
                    description: headerDescription,
                  ),
                  Expanded(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.cloud_off_rounded,
                              size: 52,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              state.errorMessage ??
                                  'Gagal memuat detail bidang.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.grey.shade700),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: () => context
                                  .read<CategoryDetailBloc>()
                                  .add(FetchCategoryDetail(
                                      categoryId: widget.categoryId)),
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
                    ),
                  ),
                ],
              );
            }

            if (detail == null) {
              return const SizedBox.shrink();
            }

            final categoryColor = parseHiCodeColor(detail.borderColor);

            return Column(
              children: [
                _buildBlueHeader(
                  context,
                  title: detail.name,
                  description: detail.description,
                ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () => _refresh(context),
                    child: CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
                          sliver: SliverToBoxAdapter(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _CategoryLeaderboardCard(
                                  categoryId: detail.id,
                                  categoryName: detail.name,
                                ),
                                const SizedBox(height: 22),
                                if (detail.materials.isNotEmpty) ...[
                                  _buildSectionTitle('Kategori'),
                                  const SizedBox(height: 12),
                                  _buildMaterialShortcutRow(
                                    context,
                                    detail.materials,
                                    categoryColor,
                                  ),
                                  const SizedBox(height: 22),
                                ],
                                _buildSectionTitle('Pilihan Materi'),
                                const SizedBox(height: 12),
                              ],
                            ),
                          ),
                        ),
                        if (detail.materials.isEmpty)
                          SliverPadding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            sliver: SliverToBoxAdapter(
                              child: _buildEmptyMaterialsCard(),
                            ),
                          )
                        else
                          SliverPadding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            sliver: SliverList.separated(
                              itemCount: detail.materials.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 14),
                              itemBuilder: (context, index) {
                                final material = detail.materials[index];
                                return _CategoryMaterialCard(
                                  material: material,
                                  fallbackColor: categoryColor,
                                  onTap: () =>
                                      _openMaterialDetail(context, material),
                                );
                              },
                            ),
                          ),
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 24, 16, 28),
                          sliver: SliverToBoxAdapter(
                            child: _buildFinalExamCard(context, detail),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
      ),
    );
  }

  Widget _buildBlueHeader(
    BuildContext context, {
    required String title,
    required String description,
  }) {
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
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: () => Navigator.of(context).pop(_progressChanged),
                  icon: Image.asset(
                    'src/features/hicode/materi/kembali.png',
                    width: 32,
                    height: 32,
                    color: Colors.white,
                  ),
                ),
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
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
            child: Column(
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
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.bold,
        color: Color(0xFF1F2937),
      ),
    );
  }

  Widget _buildMaterialShortcutRow(
    BuildContext context,
    List<HiCodeMaterial> materials,
    Color fallbackColor,
  ) {
    return SizedBox(
      height: 96,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: materials.length,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (context, index) {
          final material = materials[index];
          final matColor =
              parseHiCodeColor(material.borderColor, fallback: fallbackColor);
          return InkWell(
            onTap: () => _openMaterialDetail(context, material),
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              width: 72,
              child: Column(
                children: [
                  HiCodeMaterialIconBox(
                    materialTitle: material.title,
                    imageUrl: material.imageUrl,
                    themeColor: matColor,
                    size: 62,
                    borderRadius: 14,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    material.displayShortTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF374151),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyMaterialsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Icon(Icons.menu_book_outlined, size: 40, color: Colors.grey.shade400),
          const SizedBox(height: 8),
          Text(
            'Materi untuk bidang ini sedang disiapkan.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildFinalExamCard(
    BuildContext context,
    HiCodeCategoryDetail detail,
  ) {
    final bool isReady =
        detail.allMaterialsComplete && detail.canTakeExamToday;
    final bool isCooldown =
        detail.allMaterialsComplete && !detail.canTakeExamToday;

    late final Color backgroundColor;
    late final String imagePath;
    late final String title;
    late final Widget subtitle;
    late final Color arrowColor;
    late final String buttonText;
    late final VoidCallback onTapAction;

    if (isReady) {
      backgroundColor = const Color(0xFF4CAF50);
      imagePath = 'src/features/hicode/images/dibuka.png';
      title = 'Yay! Ujian Akhir Siap Dimulai';
      subtitle = const Text(
        'Kamu sudah selesaikan materi di bidang ini, saatnya tunjukkan kemampuanmu!',
        style: TextStyle(color: Colors.white, fontSize: 12),
      );
      arrowColor = Colors.white;
      buttonText = 'Kerjakan Sekarang';
      onTapAction = () => _openOverallExam(context, detail);
    } else if (isCooldown) {
      backgroundColor = Colors.orange.shade700;
      imagePath = 'src/features/hicode/images/ditutup.png';
      title = 'Ujian Akhir dalam Cooldown';
      subtitle = HiCodeCountdownTimer(
        targetTime: detail.nextExamAvailableAt,
        onFinished: () => _refresh(context),
      );
      arrowColor = Colors.white70;
      buttonText = 'Terkunci';
      onTapAction = () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Ujian Akhir bidang ini hanya bisa diambil satu kali per minggu.',
            ),
            backgroundColor: Colors.orange,
          ),
        );
      };
    } else {
      backgroundColor = Colors.red.shade400;
      imagePath = 'src/features/hicode/images/ditutup.png';
      title = 'Yah, Ujian Belum Bisa Dibuka';
      subtitle = const Text(
        'Selesaikan semua Latihan Final di setiap materi bidang ini untuk membuka!',
        style: TextStyle(color: Colors.white, fontSize: 12),
      );
      arrowColor = Colors.white70;
      buttonText = 'Terkunci';
      onTapAction = () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Selesaikan seluruh materi di bidang ini terlebih dahulu untuk membuka Ujian Akhir!',
            ),
            backgroundColor: Colors.orange,
          ),
        );
      };
    }

    return InkWell(
      onTap: onTapAction,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(16),
          image: const DecorationImage(
            image: AssetImage('src/features/hicode/images/pattern_exam.png'),
            fit: BoxFit.cover,
            opacity: 1.0,
          ),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Image.asset(
                  imagePath,
                  width: 40,
                  height: 40,
                  color: Colors.white,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      subtitle,
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    buttonText,
                    style: TextStyle(
                      color: arrowColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 13.5,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(Icons.arrow_forward_ios, color: arrowColor, size: 13),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryLeaderboardCard extends StatelessWidget {
  final String categoryId;
  final String categoryName;

  const _CategoryLeaderboardCard({
    required this.categoryId,
    required this.categoryName,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                'src/features/hicode/images/leaderboard.png',
                width: 92,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Leaderboard',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                          color: Color(0xFF111827),
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Lihat siapa saja yang sudah menaklukkan Ujian Akhir dan meraih skor terbaik!',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => LeaderboardScreen(
                            categoryId: categoryId,
                            categoryName: categoryName,
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      minimumSize: const Size(0, 30),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      backgroundColor: const Color(0xFF81EAFF),
                      foregroundColor: const Color(0xFF006EBD),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: const Text(
                      'Lihat Selengkapnya',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryMaterialCard extends StatelessWidget {
  final HiCodeMaterial material;
  final Color fallbackColor;
  final VoidCallback onTap;

  const _CategoryMaterialCard({
    required this.material,
    required this.fallbackColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor =
        parseHiCodeColor(material.borderColor, fallback: fallbackColor);
    final double progress = material.totalChapters > 0
        ? (material.completedChapters / material.totalChapters).clamp(0.0, 1.0)
        : 0.0;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor, width: 1.8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HiCodeMaterialIconBox(
                  materialTitle: material.title,
                  imageUrl: material.imageUrl,
                  themeColor: borderColor,
                  size: 76,
                  borderRadius: 14,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              material.title,
                              style: const TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF111827),
                              ),
                            ),
                          ),
                          if (material.isCompleted)
                            const Icon(
                              Icons.check_circle,
                              color: Colors.green,
                              size: 20,
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            Icons.book_outlined,
                            size: 16,
                            color: Colors.grey.shade600,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '${material.completedChapters}/${material.totalChapters} Chapter',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.edit_note_rounded,
                            size: 17,
                            color: Colors.grey.shade600,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              '${material.finalPracticeCount} Latihan Soal',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: progress,
                          backgroundColor: Colors.grey.shade200,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(borderColor),
                          minHeight: 6,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ElevatedButton(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                backgroundColor: const Color(0xFF81EAFF),
                foregroundColor: const Color(0xFF006EBD),
                elevation: 0,
                minimumSize: const Size(0, 34),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Mulai Belajar',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(width: 4),
                  Icon(Icons.arrow_forward_ios, size: 11),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
