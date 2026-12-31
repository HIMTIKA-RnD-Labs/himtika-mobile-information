import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:himtika_mobile_information/core/injection_container.dart';
import 'package:himtika_mobile_information/features/hicode/domain/entities/hicode_category.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/bloc/main_screen/main_screen_bloc.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/pages/category_detail_screen.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/pages/information_screen.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/utils/hicode_ui_helpers.dart';

class HicodeScreen extends StatefulWidget {
  final String userName;

  const HicodeScreen({super.key, required this.userName});

  @override
  State<HicodeScreen> createState() => _HicodeScreenState();
}

class _HicodeScreenState extends State<HicodeScreen> {
  late final HicodeBloc _hicodeBloc;

  @override
  void initState() {
    super.initState();
    _hicodeBloc = sl<HicodeBloc>()..add(HicodeDataFetched());
  }

  @override
  void dispose() {
    _hicodeBloc.close();
    super.dispose();
  }

  Future<void> _refreshData() {
    if (_hicodeBloc.isClosed) return Future.value();
    final completer = Completer<void>();
    _hicodeBloc.add(HicodeDataFetched(completer: completer));
    return completer.future;
  }

  Future<void> _openCategoryDetail(HiCodeCategory category) async {
    final bool? changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => CategoryDetailScreen(
          categoryId: category.id,
          userName: widget.userName,
          initialCategory: category,
        ),
      ),
    );
    if (changed == true && mounted) {
      await _refreshData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _hicodeBloc,
      child: Scaffold(
        backgroundColor: const Color(0xFFF6F8FA),
        body: SafeArea(
          child: BlocConsumer<HicodeBloc, HicodeState>(
            listenWhen: (prev, curr) =>
                curr.status == HicodeStatus.failure &&
                curr.categories.isNotEmpty &&
                (prev.status != curr.status ||
                    prev.errorMessage != curr.errorMessage),
            listener: (context, state) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(
                      state.errorMessage ?? 'Gagal memperbarui data HiCode.',
                    ),
                    backgroundColor: Colors.red,
                  ),
                );
            },
            builder: (context, state) {
              if (state.status == HicodeStatus.loading &&
                  state.categories.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state.status == HicodeStatus.failure &&
                  state.categories.isEmpty) {
                return _buildErrorState(
                  state.errorMessage ?? 'Gagal memuat data HiCode.',
                );
              }

              return RefreshIndicator(
                onRefresh: _refreshData,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      sliver: SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildTopIconBar(context),
                            const SizedBox(height: 14),
                            _buildHeroBanner(),
                            const SizedBox(height: 22),
                            _buildSectionTitle('Kategori Kelas'),
                            const SizedBox(height: 12),
                            _buildCategoryShortcutRow(state.categories),
                            const SizedBox(height: 22),
                            _buildSectionTitle('Pilihan Kelas'),
                            const SizedBox(height: 12),
                          ],
                        ),
                      ),
                    ),
                    if (state.categories.isEmpty)
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                        sliver: SliverToBoxAdapter(
                          child: _buildEmptyCategoriesCard(),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                        sliver: SliverList.separated(
                          itemCount: state.categories.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 16),
                          itemBuilder: (context, index) {
                            final category = state.categories[index];
                            return _CategoryTrackCard(
                              category: category,
                              onTap: () => _openCategoryDetail(category),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_rounded, size: 52, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade700, fontSize: 15),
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

  Widget _buildEmptyCategoriesCard() {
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
          Icon(Icons.school_outlined, size: 40, color: Colors.grey.shade400),
          const SizedBox(height: 8),
          Text(
            'Belum ada bidang pembelajaran tersedia.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildTopIconBar(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Image.asset(
            'src/features/hicode/icon/kembali.png',
            width: 32,
            height: 32,
          ),
        ),
        IconButton(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const InformationScreen()),
            );
          },
          icon: Image.asset(
            'src/features/hicode/icon/informasi.png',
            width: 28,
            height: 28,
          ),
        ),
      ],
    );
  }

  Widget _buildHeroBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF0175C8),
        borderRadius: BorderRadius.circular(18),
        image: const DecorationImage(
          image: AssetImage('src/features/hicode/images/pattern_card.png'),
          fit: BoxFit.cover,
          opacity: 1.0,
        ),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Belajar Mudah\nBersama HiCode',
            style: TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.bold,
              height: 1.18,
            ),
          ),
          SizedBox(height: 10),
          Text(
            'Mulai perjalanan coding-mu bersama HiCode. Panduan lengkap, materi terarah, dan dukungan setiap langkahnya.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 13.5,
              height: 1.45,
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

  Widget _buildCategoryShortcutRow(List<HiCodeCategory> categories) {
    if (categories.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: 100,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (context, index) {
          final category = categories[index];
          final themeColor = parseHiCodeColor(category.borderColor);
          return InkWell(
            onTap: () => _openCategoryDetail(category),
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              width: 78,
              child: Column(
                children: [
                  HiCodeCategoryIconBox(
                    categoryName: category.name,
                    iconUrl: category.iconUrl,
                    themeColor: themeColor,
                    size: 66,
                    filled: false,
                    borderRadius: 16,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    category.displayShortName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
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
}

class _CategoryTrackCard extends StatelessWidget {
  final HiCodeCategory category;
  final VoidCallback onTap;

  const _CategoryTrackCard({
    required this.category,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final themeColor = parseHiCodeColor(category.borderColor);
    final double progress = category.totalChapters > 0
        ? (category.completedChapters / category.totalChapters).clamp(0.0, 1.0)
        : 0.0;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: themeColor, width: 1.8),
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
                HiCodeCategoryIconBox(
                  categoryName: category.name,
                  iconUrl: category.iconUrl,
                  themeColor: themeColor,
                  size: 78,
                  filled: true,
                  borderRadius: 16,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category.name,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF111827),
                        ),
                      ),
                      const SizedBox(height: 8),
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
                              '${category.completedChapters}/${category.totalChapters} Chapter',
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
                      const SizedBox(height: 5),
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
                              '${category.totalPracticeQuestions} Latihan Soal',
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
                          valueColor: AlwaysStoppedAnimation<Color>(themeColor),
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
                    'Pelajari Sekarang',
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
