import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:himtika_mobile_information/core/helpers/image_optimizer.dart';
import 'package:himtika_mobile_information/core/injection_container.dart';
import 'package:himtika_mobile_information/features/auth/domain/entities/user.dart';
import 'package:himtika_mobile_information/utility/comingsoon_screen.dart';
import 'package:himtika_mobile_information/utility/undermaintance_screen.dart';
import '../../domain/entities/user_portfolio.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';
import '../bloc/profile_state.dart';
import '../widgets/portfolio_post_card.dart';
import 'account_screen.dart';
import 'add_portfolio_screen.dart';
import 'manage_interests_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ProfileBloc>()..add(const LoadMyProfile()),
      child: const _ProfileView(),
    );
  }
}

class _ProfileView extends StatefulWidget {
  const _ProfileView();

  @override
  State<_ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<_ProfileView> {
  int _selectedTab = 0; // 0 = Build Space, 1 = Portfolio
  bool _didUpdateProfile = false;
  bool _isNavigating = false;

  Future<void> _refresh() {
    final completer = Completer<void>();
    context.read<ProfileBloc>().add(
          LoadMyProfile(forceRefresh: true, completer: completer),
        );
    return completer.future;
  }

  Future<void> _openAccount() async {
    if (_isNavigating) return;
    _isNavigating = true;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    final bloc = context.read<ProfileBloc>();
    try {
      final result = await Navigator.of(context).push<AccountScreenResult>(
        MaterialPageRoute(
          builder: (_) => BlocProvider.value(
            value: bloc,
            child: const AccountScreen(),
          ),
        ),
      );
      if (result?.didUpdateProfile == true) {
        _didUpdateProfile = true;
      }
      if (result?.goHome == true && mounted) {
        Navigator.of(context).pop(_didUpdateProfile);
      }
    } finally {
      _isNavigating = false;
    }
  }

  Future<void> _openManageInterests(User user) async {
    if (_isNavigating) return;
    _isNavigating = true;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    final bloc = context.read<ProfileBloc>();
    try {
      final updated = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => BlocProvider.value(
            value: bloc,
            child: ManageInterestsScreen(user: user),
          ),
        ),
      );
      if (updated == true) {
        _didUpdateProfile = true;
        if (mounted) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              const SnackBar(
                content: Text('Minat berhasil diperbarui.'),
                backgroundColor: Colors.green,
                behavior: SnackBarBehavior.floating,
              ),
            );
        }
      }
    } finally {
      _isNavigating = false;
    }
  }

  Future<void> _openAddPortfolio({UserPortfolio? existing}) async {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    final bloc = context.read<ProfileBloc>();
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: bloc,
          child: AddPortfolioScreen(existing: existing),
        ),
      ),
    );
    if (result == true && mounted) {
      setState(() => _selectedTab = 1);
    }
  }

  void _confirmDeletePortfolio(UserPortfolio portfolio) {
    final bloc = context.read<ProfileBloc>();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Portfolio?'),
        content: Text(
          'Portfolio "${portfolio.title}" akan dihapus secara permanen.',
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
              bloc.add(DeletePortfolioEvent(portfolio));
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  void _showAllInterestsSheet(List<String> interests) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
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
            const Text(
              'Semua Minat',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: interests
                  .map(
                    (tag) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0077CC),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        tag,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  void _onBottomNavTapped(int index) {
    if (index == 3) return; // Sudah di Profile
    if (index == 0) {
      Navigator.of(context).pop(_didUpdateProfile);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const UnderMaintenanceScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          Navigator.of(context).pop(_didUpdateProfile);
        }
      },
      child: Scaffold(
      backgroundColor: Colors.white,
      body: BlocConsumer<ProfileBloc, ProfileState>(
        listenWhen: (prev, curr) =>
            prev.successMessage != curr.successMessage ||
            prev.errorMessage != curr.errorMessage,
        listener: (context, state) {
          // Pastikan HomePage ikut refresh bila profil diperbarui (termasuk upload avatar async)
          if (state.successMessage == 'Profil berhasil diperbarui.') {
            _didUpdateProfile = true;
          }
          // Hindari duplikasi SnackBar saat halaman EditProfile/AddPortfolio sedang terbuka di atas
          if (ModalRoute.of(context)?.isCurrent != true) return;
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
          if (state.status == ProfileStatus.loading && state.user == null) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.status == ProfileStatus.failure && state.user == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 48,
                      color: Colors.redAccent,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      state.errorMessage ?? 'Gagal memuat profil.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () => context
                          .read<ProfileBloc>()
                          .add(const LoadMyProfile()),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Coba Lagi'),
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

          final user = state.user;
          if (user == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final showAddFab =
              _selectedTab == 1 && state.portfolios.isNotEmpty;

          return Stack(
            children: [
              RefreshIndicator(
                onRefresh: _refresh,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(
                      child: _buildProfileHeader(context, user),
                    ),
                    SliverToBoxAdapter(
                      child: _buildTabSelector(),
                    ),
                    if (_selectedTab == 0)
                      SliverToBoxAdapter(child: _buildEmptyBuildSpace())
                    else if (state.portfolios.isEmpty)
                      SliverToBoxAdapter(child: _buildEmptyPortfolio())
                    else
                      SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final portfolio = state.portfolios[index];
                            return Column(
                              key: ValueKey(portfolio.id),
                              children: [
                                PortfolioPostCard(
                                  portfolio: portfolio,
                                  isOwner: portfolio.userId == user.id,
                                  isLiking: state.likingPortfolioIds
                                      .contains(portfolio.id),
                                  onToggleLike: () => context
                                      .read<ProfileBloc>()
                                      .add(
                                        TogglePortfolioLikeEvent(portfolio.id),
                                      ),
                                  onEdit: () =>
                                      _openAddPortfolio(existing: portfolio),
                                  onDelete: () =>
                                      _confirmDeletePortfolio(portfolio),
                                ),
                                if (index < state.portfolios.length - 1)
                                  Divider(
                                    height: 1,
                                    thickness: 1,
                                    color: Colors.grey.shade200,
                                  ),
                              ],
                            );
                          },
                          childCount: state.portfolios.length,
                        ),
                      ),
                    const SliverToBoxAdapter(child: SizedBox(height: 84)),
                  ],
                ),
              ),
              if (state.status == ProfileStatus.submitting)
                const Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: LinearProgressIndicator(
                    color: Color(0xFF0088E8),
                    minHeight: 3,
                  ),
                ),
              if (showAddFab)
                Positioned(
                  right: 18,
                  bottom: 18,
                  child: FloatingActionButton(
                    key: const Key('profile_add_portfolio_fab'),
                    backgroundColor: const Color(0xFF0A84DC),
                    foregroundColor: Colors.white,
                    shape: const CircleBorder(),
                    onPressed: () => _openAddPortfolio(),
                    child: const Icon(Icons.add, size: 28),
                  ),
                ),
            ],
          );
        },
      ),
      bottomNavigationBar: _buildBottomNavBar(),
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context, User user) {
    final topPadding = MediaQuery.paddingOf(context).top;
    const double bannerHeight = 168;
    const double avatarRadius = 50;

    final avatarUrl = user.profileUrl?.trim() ?? '';
    final hasAvatar =
        avatarUrl.startsWith('http://') || avatarUrl.startsWith('https://');
    final bioText = user.bio?.trim() ?? '';

    return Column(
      children: [
        SizedBox(
          height: topPadding + bannerHeight + avatarRadius - 8,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Header Biru Melengkung selaras dengan hero card HiCode
              Container(
                height: topPadding + bannerHeight,
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Color(0xFF0175C8),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(24),
                    bottomRight: Radius.circular(24),
                  ),
                  image: DecorationImage(
                    image: AssetImage(
                      'src/features/hicode/images/pattern_card.png',
                    ),
                    fit: BoxFit.cover,
                    opacity: 1.0,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(8, topPadding + 10, 8, 0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        key: const Key('profile_back_button'),
                        onPressed: () =>
                            Navigator.of(context).pop(_didUpdateProfile),
                        icon: const Icon(
                          Icons.chevron_left_rounded,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                      IconButton(
                        key: const Key('profile_settings_button'),
                        tooltip: 'Akun',
                        onPressed: _openAccount,
                        icon: const Icon(
                          Icons.settings_outlined,
                          color: Colors.white,
                          size: 27,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Foto Profil Bulat Overlap di Tengah
              Positioned(
                top: topPadding + bannerHeight - avatarRadius - 8,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: CircleAvatar(
                      radius: avatarRadius,
                      backgroundColor: const Color(0xFF1F2937),
                      backgroundImage: hasAvatar
                          ? ResizeImage(
                              NetworkImage(
                                ImageOptimizer.getOptimizedUrl(
                                  avatarUrl,
                                  width: 320,
                                  quality: 85,
                                ),
                              ),
                              width: 320,
                            )
                          : null,
                      child: !hasAvatar
                          ? Text(
                              _initials(user.fullName),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                              ),
                            )
                          : null,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 10),

        // Nama Lengkap & Username
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            user.fullName,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Color(0xFF111827),
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          '@${user.username}',
          style: TextStyle(
            fontSize: 13.5,
            color: Colors.grey.shade600,
            fontWeight: FontWeight.w500,
          ),
        ),

        const SizedBox(height: 14),

        // Chip Minat
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: _buildInterestsRow(user),
        ),

        const SizedBox(height: 14),

        // Deskripsi / Bio
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 26),
          child: Text(
            bioText.isNotEmpty
                ? bioText
                : 'Belum ada deskripsi. Ketuk ikon pengaturan di kanan atas untuk melengkapi profilmu.',
            textAlign: TextAlign.center,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13.5,
              color: bioText.isNotEmpty
                  ? const Color(0xFF374151)
                  : Colors.grey.shade400,
              fontStyle: bioText.isNotEmpty ? FontStyle.normal : FontStyle.italic,
              height: 1.45,
            ),
          ),
        ),

        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildInterestsRow(User user) {
    final interests = user.interests;
    if (interests.isEmpty) {
      return GestureDetector(
        onTap: () => _openManageInterests(user),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFE3F2FD),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Text(
            '+ Tambah Minat',
            style: TextStyle(
              color: Color(0xFF0077CC),
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
    }

    final visible = interests.take(3).toList();
    final overflowCount = interests.length - visible.length;

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final tag in visible)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF0077CC),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              tag,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        if (overflowCount > 0)
          GestureDetector(
            key: const Key('profile_interests_overflow_chip'),
            onTap: () => _showAllInterestsSheet(interests),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF0077CC),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '+$overflowCount',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildTabSelector() {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade200, width: 1),
        ),
      ),
      child: Row(
        children: [
          _buildTabItem(
            key: const Key('profile_tab_build_space'),
            label: 'Build Space',
            isSelected: _selectedTab == 0,
            onTap: () => setState(() => _selectedTab = 0),
          ),
          _buildTabItem(
            key: const Key('profile_tab_portfolio'),
            label: 'Portfolio',
            isSelected: _selectedTab == 1,
            onTap: () => setState(() => _selectedTab = 1),
          ),
        ],
      ),
    );
  }

  Widget _buildTabItem({
    required Key key,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        key: key,
        onTap: onTap,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                  color: const Color(0xFF111827),
                ),
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 3,
              margin: const EdgeInsets.symmetric(horizontal: 24),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFF56CCF2)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyBuildSpace() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 16, 28, 20),
      child: Column(
        children: [
          Image.asset(
            'src/features/profile/images/build_empty.png',
            height: 155,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 14),
          const Text(
            'No Builds Yet',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Your project ideas, devlogs, and progress\nupdates will appear here.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              color: Colors.grey.shade600,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Ready to share your journey?',
            style: TextStyle(fontSize: 13.5, color: Colors.grey.shade700),
          ),
          const SizedBox(height: 2),
          GestureDetector(
            key: const Key('profile_create_build_link'),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ComingsoonScreen()),
              );
            },
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Text(
                'Create New Build',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0077CC),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyPortfolio() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 16, 28, 20),
      child: Column(
        children: [
          Image.asset(
            'src/features/profile/images/portfolio_empty.png',
            height: 150,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 14),
          const Text(
            'No Portfolio Added',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Your best completed works and\nshowcase projects will appear here.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              color: Colors.grey.shade600,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Ready to highlight your work?',
            style: TextStyle(fontSize: 13.5, color: Colors.grey.shade700),
          ),
          const SizedBox(height: 2),
          GestureDetector(
            key: const Key('profile_add_portfolio_link'),
            onTap: () => _openAddPortfolio(),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Text(
                'Add Portfolio',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0077CC),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        boxShadow: [
          BoxShadow(color: Colors.black12, spreadRadius: 0, blurRadius: 8),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: 3,
        onTap: _onBottomNavTapped,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF0077CC),
        unselectedItemColor: Colors.black,
        backgroundColor: Colors.transparent,
        elevation: 0,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        items: const [
          BottomNavigationBarItem(
            icon: ImageIcon(AssetImage('src/features/home/icons/home.png')),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: ImageIcon(AssetImage('src/features/home/icons/chat.png')),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: ImageIcon(AssetImage('src/features/home/icons/message.png')),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: ImageIcon(AssetImage('src/features/home/icons/profile.png')),
            label: '',
          ),
        ],
      ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'U';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }
}
