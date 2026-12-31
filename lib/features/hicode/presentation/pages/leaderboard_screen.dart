import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/bloc/leaderboard/leaderboard_bloc.dart';
import '../../domain/entities/leaderboard_entry.dart';
import 'package:himtika_mobile_information/core/injection_container.dart';
import 'package:himtika_mobile_information/core/helpers/image_optimizer.dart';

class LeaderboardScreen extends StatelessWidget {
  final String? categoryId;
  final String? categoryName;

  const LeaderboardScreen({
    super.key,
    this.categoryId,
    this.categoryName,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // Perhatikan: Inject GetLeaderboard ke Bloc
      create: (context) => sl<LeaderboardBloc>()
        ..add(FetchLeaderboard(categoryId: categoryId)),
      child: Scaffold(
        backgroundColor: Colors.blue,
        body: SafeArea(
          top: false,
          child: Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  'src/features/hicode/rank/pattern_rank.png',
                  fit: BoxFit.contain,
                ),
              ),
              BlocConsumer<LeaderboardBloc, LeaderboardState>(
                // Ganti ke BlocConsumer
                listener: (context, state) {
                  if (state.status == LeaderboardStatus.failure &&
                      state.users.isNotEmpty) {
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          content: Text(
                            state.errorMessage ?? 'Gagal memuat leaderboard.',
                          ),
                          backgroundColor: Colors.red,
                        ),
                      );
                  }
                },
                builder: (context, state) {
                  if (state.status == LeaderboardStatus.loading &&
                      state.users.isEmpty) {
                    return Column(
                      children: [
                        _TopBar(categoryName: categoryName),
                        _FilterButtons(selectedFilter: state.selectedFilter),
                        const Expanded(
                          child: Center(
                            child: CircularProgressIndicator(color: Colors.white),
                          ),
                        ),
                      ],
                    );
                  }
                  if (state.status == LeaderboardStatus.failure &&
                      state.users.isEmpty) {
                    return Column(
                      children: [
                        _TopBar(categoryName: categoryName),
                        _FilterButtons(selectedFilter: state.selectedFilter),
                        Expanded(
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.cloud_off_rounded,
                                    size: 48,
                                    color: Colors.white70,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    state.errorMessage ??
                                        'Gagal memuat leaderboard.',
                                    textAlign: TextAlign.center,
                                    style:
                                        const TextStyle(color: Colors.white),
                                  ),
                                  const SizedBox(height: 16),
                                  ElevatedButton.icon(
                                    onPressed: () => context
                                        .read<LeaderboardBloc>()
                                        .add(const RefreshLeaderboard()),
                                    icon: const Icon(Icons.refresh_rounded,
                                        size: 18),
                                    label: const Text('Coba Lagi'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      foregroundColor: Colors.blue,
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
                  if (state.status == LeaderboardStatus.success &&
                      state.users.isEmpty) {
                    return Column(
                      children: [
                        _TopBar(categoryName: categoryName),
                        _FilterButtons(selectedFilter: state.selectedFilter),
                        const Expanded(
                          child: Center(
                            child: Text(
                              'Belum ada data peringkat untuk filter ini.',
                              style: TextStyle(color: Colors.white70),
                            ),
                          ),
                        ),
                      ],
                    );
                  }

                  final topThree = state.users.length > 2
                      ? state.users.sublist(0, 3)
                      : state.users;
                  final List<LeaderboardEntry> others = state.users.length > 3
                      ? state.users.sublist(3)
                      : const [];

                  return Column(
                    children: [
                      _TopBar(categoryName: categoryName),
                      Expanded(
                        child: RefreshIndicator(
                          onRefresh: () {
                            final completer = Completer<void>();
                            context.read<LeaderboardBloc>().add(
                                  RefreshLeaderboard(completer: completer),
                                );
                            return completer.future;
                          },
                          edgeOffset: 10.0,
                          child: CustomScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            slivers: [
                              SliverToBoxAdapter(
                                child: Column(
                                  children: [
                                    _FilterButtons(
                                        selectedFilter: state.selectedFilter),
                                    if (state.status ==
                                        LeaderboardStatus.loading)
                                      const Padding(
                                        padding:
                                            EdgeInsets.fromLTRB(24, 10, 24, 0),
                                        child: LinearProgressIndicator(
                                          minHeight: 3,
                                          backgroundColor: Colors.transparent,
                                          color: Colors.white70,
                                        ),
                                      ),
                                    const SizedBox(height: 24),
                                    _Podium(topThree: topThree),
                                  ],
                                ),
                              ),
                              SliverPadding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16.0),
                                sliver: DecoratedSliver(
                                  decoration: BoxDecoration(
                                    color: Colors.blue.shade800,
                                    borderRadius: const BorderRadius.only(
                                      topLeft: Radius.circular(30),
                                      topRight: Radius.circular(30),
                                    ),
                                  ),
                                  sliver: SliverMainAxisGroup(
                                    slivers: [
                                      SliverToBoxAdapter(
                                        child: Column(
                                          children: [
                                            const SizedBox(height: 24.0),
                                            Container(
                                              width: 40,
                                              height: 5,
                                              margin:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 12),
                                              decoration: BoxDecoration(
                                                color: Colors.blue.shade600,
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                          ],
                                        ),
                                      ),
                                      if (others.isNotEmpty)
                                        SliverPadding(
                                          padding: const EdgeInsets.fromLTRB(
                                              16, 0, 16, 16),
                                          sliver: SliverList.separated(
                                            itemCount: others.length,
                                            itemBuilder: (context, index) {
                                              final user = others[index];
                                              return _UserListTile(
                                                user: user,
                                                rank: index + 4,
                                              );
                                            },
                                            separatorBuilder:
                                                (context, index) =>
                                                    const SizedBox(height: 12),
                                          ),
                                        ),
                                      SliverFillRemaining(
                                        hasScrollBody: false,
                                        child: SizedBox(
                                          height: others.isEmpty
                                              ? MediaQuery.sizeOf(context)
                                                      .height *
                                                  0.4
                                              : 0,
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
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

//==================================================================
// WIDGET-WIDGET KOMPONEN UTAMA
//==================================================================

class _TopBar extends StatelessWidget {
  final String? categoryName;

  const _TopBar({this.categoryName});

  @override
  Widget build(BuildContext context) {
    final hasCategory = categoryName != null && categoryName!.trim().isNotEmpty;
    return Padding(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 8,
        left: 8,
        right: 8,
        bottom: 8,
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Image.asset(
              'src/features/hicode/icon/kembali.png',
              width: 32,
              height: 32,
              color: Colors.white,
            ),
          ),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Leaderboard',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                if (hasCategory)
                  Text(
                    categoryName!,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: Colors.white70,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }
}

class _FilterButtons extends StatelessWidget {
  final LeaderboardFilter selectedFilter;
  const _FilterButtons({required this.selectedFilter});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          Expanded(
            child: _FilterButton(
              text: 'All Time',
              isSelected: selectedFilter == LeaderboardFilter.allTime,
              onPressed: () {
                context.read<LeaderboardBloc>().add(
                    const FilterChanged(filter: LeaderboardFilter.allTime));
              },
            ),
          ),
          Expanded(
            child: _FilterButton(
              text: 'Weekly',
              isSelected: selectedFilter == LeaderboardFilter.weekly,
              onPressed: () {
                context
                    .read<LeaderboardBloc>()
                    .add(const FilterChanged(filter: LeaderboardFilter.weekly));
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Podium extends StatelessWidget {
  final List<LeaderboardEntry> topThree;
  const _Podium({required this.topThree});

  @override
  Widget build(BuildContext context) {
    // Tetap siapkan placeholder meskipun data kurang dari 3
    final LeaderboardEntry? rank2 = topThree.length > 1 ? topThree[1] : null;
    final LeaderboardEntry? rank1 = topThree.isNotEmpty ? topThree[0] : null;
    final LeaderboardEntry? rank3 = topThree.length > 2 ? topThree[2] : null;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Gunakan _PodiumPlace dengan data atau null (untuk placeholder)
        Expanded(
          flex: 3, // Peringkat 2 mendapat 3 bagian
          child: _PodiumPlace(user: rank2, rank: 2),
        ),
        Expanded(
          flex: 4, // Peringkat 1 lebih besar (4 bagian)
          child: _PodiumPlace(user: rank1, rank: 1),
        ),
        Expanded(
          flex: 3, // Peringkat 3 mendapat 3 bagian
          child: _PodiumPlace(user: rank3, rank: 3),
        ),
      ],
    );
  }
}

//==================================================================
// WIDGET-WIDGET PEMBANTU KECIL
//==================================================================

class _FilterButton extends StatelessWidget {
  final String text;
  final bool isSelected;
  final VoidCallback onPressed;

  const _FilterButton(
      {required this.text, required this.isSelected, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: isSelected ? Colors.white : Colors.transparent,
        foregroundColor: isSelected ? Colors.blue : Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),
      child: Text(text),
    );
  }
}

class _PodiumPlace extends StatelessWidget {
  // Ubah user menjadi nullable
  final LeaderboardEntry? user;
  final int rank;

  const _PodiumPlace({required this.user, required this.rank});

  String _getCrownAsset() {
    return 'src/features/hicode/rank/crown$rank.png';
  }

  @override
  Widget build(BuildContext context) {
    final double height = rank == 1 ? 180 : (rank == 2 ? 140 : 120);
    final bool hasUser = user != null;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              CircleAvatar(
                radius: 30,
                backgroundImage: (hasUser &&
                        user!.profileUrl != null &&
                        user!.profileUrl!.isNotEmpty)
                    ? ResizeImage(
                        NetworkImage(ImageOptimizer.getOptimizedUrl(
                          user!.profileUrl,
                          width: 120,
                          quality: 75,
                        )),
                        width: 120,
                      )
                    : null,
                onBackgroundImageError: (hasUser &&
                        user!.profileUrl != null &&
                        user!.profileUrl!.isNotEmpty)
                    ? (_, __) {}
                    : null,
                backgroundColor: Colors.white.withValues(alpha: 0.2),
                child: (!hasUser ||
                        user!.profileUrl == null ||
                        user!.profileUrl!.isEmpty)
                    ? Icon(Icons.person,
                        size: 30,
                        color: Colors.white.withValues(alpha: 0.5))
                    : null,
              ),
              // Tampilkan mahkota hanya jika ada user
              if (hasUser)
                Positioned(
                  top: rank == 1 ? -15 : null,
                  bottom: rank != 1 ? -5 : null,
                  right: rank != 1 ? -5 : null,
                  child: Image.asset(_getCrownAsset(),
                      width: rank == 1 ? 40 : 30, height: rank == 1 ? 40 : 30),
                ),
            ],
          ),
          const SizedBox(height: 8),
          // Tampilkan nama atau placeholder
          Text(
            hasUser ? '@${user!.username}' : '-', // Tampilkan '-' jika tidak ada user
            style: TextStyle(
                color: Colors.white,
                fontWeight: hasUser
                    ? FontWeight.bold
                    : FontWeight.normal, // Sedikit bedakan style
                fontSize: hasUser ? 14 : 12 // Sedikit bedakan style
                ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: hasUser ? 0.2 : 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(hasUser ? '${user!.highestScore} PTS' : '- PTS',
                style: TextStyle(
                    color: Colors.white.withValues(alpha: hasUser ? 1.0 : 0.5),
                    fontSize: 12)),
          ),
          const SizedBox(height: 8),
          Container(
            height: height,
            decoration: BoxDecoration(
              color: const Color.fromARGB(255, 139, 197, 245)
                  .withValues(alpha: hasUser ? 1.0 : 0.5),
              border: Border(
                  top: BorderSide(
                      color:
                          Colors.white.withValues(alpha: hasUser ? 0.4 : 0.2),
                      width: 8)),
              borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(10), topRight: Radius.circular(10)),
            ),
            child: Center(
              child: Text(
                '$rank',
                style: TextStyle(
                    fontSize: 64,
                    fontWeight: FontWeight.bold,
                    color: Colors.white.withValues(alpha: hasUser ? 1.0 : 0.5),
                    shadows: hasUser
                        ? [
                            Shadow(
                                offset: Offset(2, 2),
                                blurRadius: 3.0,
                                color: Color.fromRGBO(0, 0, 0, 0.2))
                          ]
                        : null),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UserListTile extends StatelessWidget {
  final LeaderboardEntry user;
  final int rank;

  const _UserListTile({required this.user, required this.rank});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Text('$rank',
              style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey)),
          const SizedBox(width: 16),
          CircleAvatar(
            backgroundImage: (user.profileUrl != null &&
                    user.profileUrl!.isNotEmpty)
                ? ResizeImage(
                    NetworkImage(ImageOptimizer.getOptimizedUrl(
                      user.profileUrl,
                      width: 100,
                      quality: 75,
                    )),
                    width: 100,
                  )
                : null,
            onBackgroundImageError: (user.profileUrl != null &&
                    user.profileUrl!.isNotEmpty)
                ? (_, __) {}
                : null,
            backgroundColor: Colors.grey.shade400,
            child: (user.profileUrl == null || user.profileUrl!.isEmpty)
                ? Icon(Icons.person,
                    size: 20, color: Colors.white.withValues(alpha: 0.7))
                : null,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(user.username,
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          Text('${user.highestScore} PTS',
              style: const TextStyle(
                  color: Colors.blue, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
