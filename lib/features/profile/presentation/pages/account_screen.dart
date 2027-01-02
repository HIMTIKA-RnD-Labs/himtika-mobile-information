import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:himtika_mobile_information/core/helpers/image_optimizer.dart';
import 'package:himtika_mobile_information/core/injection_container.dart';
import 'package:himtika_mobile_information/features/auth/application/auth_controller.dart';
import 'package:himtika_mobile_information/features/auth/domain/entities/user.dart';
import 'package:himtika_mobile_information/features/auth/presentation/widgets/logout_confirm_dialog.dart';
import 'package:himtika_mobile_information/features/calendar/presentation/pages/notification_page.dart';
import 'package:himtika_mobile_information/features/home/presentation/widgets/home_support_card.dart';
import 'package:himtika_mobile_information/utility/undermaintance_screen.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';
import '../bloc/profile_state.dart';
import '../widgets/avatar_picker_flow.dart';
import 'edit_profile_screen.dart';
import 'manage_interests_screen.dart';

class AccountScreenResult {
  final bool didUpdateProfile;
  final bool goHome;

  const AccountScreenResult({
    this.didUpdateProfile = false,
    this.goHome = false,
  });
}

class AccountScreen extends StatefulWidget {
  final AvatarImagePickCallback? pickAvatar;
  final Future<void> Function()? onLogout;

  const AccountScreen({
    super.key,
    this.pickAvatar,
    this.onLogout,
  });

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  static const List<({String question, String answer})> _faqItems = [
    (
      question: 'Apa itu HIMFO?',
      answer:
          'HIMFO (HIMTIKA Mobile Information) adalah aplikasi resmi Himpunan Mahasiswa Informatika UNSIKA yang menjadi ruang digital mahasiswa untuk mengakses informasi organisasi, belajar di HiCode, mengatur jadwal di HiAgenda, dan memamerkan portfolio.',
    ),
    (
      question: 'Siapa pembuat HIMFO?',
      answer:
          'HIMFO dikembangkan dan dikelola oleh mahasiswa Informatika UNSIKA di bawah naungan HIMTIKA untuk mendukung kebutuhan akademik, pengembangan skill, dan kolaborasi antar mahasiswa.',
    ),
    (
      question: 'Apa itu HiAgenda?',
      answer:
          'HiAgenda adalah fitur kalender dan manajemen agenda di dalam HIMFO yang membantu kamu mencatat jadwal kegiatan, kolaborasi agenda bersama teman atau divisi, serta menerima pengingat agar tidak terlewat.',
    ),
    (
      question: 'Apa itu HiCode?',
      answer:
          'HiCode adalah platform belajar interaktif di HIMFO yang menyediakan materi pemrograman dan informatika per bab, latihan soal, serta ujian untuk mengasah kemampuan coding kamu.',
    ),
  ];

  bool _didUpdateProfile = false;
  bool _showAllInterests = false;
  bool _isPickingAvatar = false;
  bool _awaitingAvatarUpdate = false;
  bool _isNavigating = false;
  bool _isLoggingOut = false;
  int? _expandedFaqIndex;

  void _popWithResult({bool goHome = false}) {
    if (!mounted) return;
    Navigator.of(context).pop(
      AccountScreenResult(
        didUpdateProfile: _didUpdateProfile,
        goHome: goHome,
      ),
    );
  }

  Future<void> _openEditProfile(User user) async {
    if (_isNavigating || _awaitingAvatarUpdate || _isLoggingOut) return;
    _isNavigating = true;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    final bloc = context.read<ProfileBloc>();
    final latestUser = bloc.state.user ?? user;
    try {
      final updated = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => BlocProvider.value(
            value: bloc,
            child: EditProfileScreen(
              user: latestUser,
              pickAvatar: widget.pickAvatar,
            ),
          ),
        ),
      );
      if (updated == true && mounted) {
        _didUpdateProfile = true;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text('Profil berhasil diperbarui.'),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
            ),
          );
      }
    } finally {
      _isNavigating = false;
    }
  }

  Future<void> _openManageInterests(User user) async {
    if (_isNavigating || _awaitingAvatarUpdate || _isLoggingOut) return;
    _isNavigating = true;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    final bloc = context.read<ProfileBloc>();
    final latestUser = bloc.state.user ?? user;
    try {
      final updated = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => BlocProvider.value(
            value: bloc,
            child: ManageInterestsScreen(user: latestUser),
          ),
        ),
      );
      if (updated == true && mounted) {
        _didUpdateProfile = true;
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
    } finally {
      _isNavigating = false;
    }
  }

  Future<void> _openNotifications() async {
    if (_isNavigating) return;
    _isNavigating = true;
    try {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => const NotificationPage(),
        ),
      );
    } finally {
      _isNavigating = false;
    }
  }

  Future<void> _pickAndUploadAvatar(User user) async {
    if (_isPickingAvatar ||
        _awaitingAvatarUpdate ||
        _isNavigating ||
        _isLoggingOut) {
      return;
    }
    _isPickingAvatar = true;
    try {
      final confirmedFile = await AvatarPickerFlow.pickAndConfirm(
        context,
        pickImage: widget.pickAvatar,
      );
      if (!mounted || confirmedFile == null) return;

      final bloc = context.read<ProfileBloc>();
      final latestUser = bloc.state.user ?? user;
      setState(() => _awaitingAvatarUpdate = true);
      bloc.add(
        UpdateMyProfileEvent(
          fullName: latestUser.fullName,
          username: latestUser.username,
          bio: latestUser.bio,
          interests: List<String>.from(latestUser.interests),
          newAvatarFile: confirmedFile,
        ),
      );
    } finally {
      _isPickingAvatar = false;
    }
  }

  Future<void> _confirmAndLogout() async {
    if (_isLoggingOut || _awaitingAvatarUpdate || _isNavigating) return;
    final confirmed = await showLogoutConfirmDialog(context);
    if (!confirmed || !mounted) return;

    setState(() => _isLoggingOut = true);
    try {
      if (widget.onLogout != null) {
        await widget.onLogout!();
      } else {
        await sl<AuthController>().signOut();
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text('Gagal keluar akun. Silakan coba lagi.'),
              backgroundColor: Colors.redAccent,
              behavior: SnackBarBehavior.floating,
            ),
          );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoggingOut = false);
      }
    }
  }

  Future<void> _copyToClipboard(String label, String value) async {
    final trimmed = value.trim();
    if (trimmed.isEmpty || trimmed == '-') {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('$label belum tersedia untuk disalin.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      return;
    }

    await Clipboard.setData(ClipboardData(text: trimmed));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$label berhasil disalin.'),
          backgroundColor: const Color(0xFF0175C8),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  Future<void> _onBottomNavTapped(int index) async {
    if (_isNavigating) return;
    if (index == 0) {
      _popWithResult(goHome: true);
      return;
    }
    if (index == 3) {
      _popWithResult();
      return;
    }
    _isNavigating = true;
    try {
      await Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const UnderMaintenanceScreen()),
      );
    } finally {
      _isNavigating = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _popWithResult();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF6F8FB),
        body: MultiBlocListener(
          listeners: [
            BlocListener<ProfileBloc, ProfileState>(
              listenWhen: (prev, curr) =>
                  _awaitingAvatarUpdate &&
                  prev.status == ProfileStatus.submitting &&
                  curr.status != ProfileStatus.submitting,
              listener: (context, state) {
                setState(() => _awaitingAvatarUpdate = false);
                if (state.errorMessage == null) {
                  _didUpdateProfile = true;
                }
              },
            ),
            BlocListener<ProfileBloc, ProfileState>(
              listenWhen: (prev, curr) =>
                  prev.successMessage != curr.successMessage ||
                  prev.errorMessage != curr.errorMessage,
              listener: (context, state) {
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
                } else if (state.errorMessage != null &&
                    state.errorMessage!.isNotEmpty) {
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
            ),
          ],
          child: BlocBuilder<ProfileBloc, ProfileState>(
            buildWhen: (prev, curr) =>
                prev.user != curr.user ||
                (prev.status == ProfileStatus.submitting) !=
                    (curr.status == ProfileStatus.submitting),
            builder: (context, state) {
            final user = state.user;
            if (user == null) {
              return const Center(child: CircularProgressIndicator());
            }

            return Stack(
              children: [
                SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(context, user),
                      const SizedBox(height: 20),
                      _buildAccountInfoSection(user),
                      const SizedBox(height: 20),
                      _buildEditProfileSection(user),
                      const SizedBox(height: 20),
                      _buildManageInterestsSection(user),
                      const SizedBox(height: 20),
                      _buildFaqSection(),
                      const SizedBox(height: 24),
                      const HomeSupportCard(),
                      const SizedBox(height: 16),
                      _buildLogoutSection(),
                      const SizedBox(height: 28),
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
              ],
            );
            },
          ),
        ),
        bottomNavigationBar: _buildBottomNavBar(),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, User user) {
    final topPadding = MediaQuery.paddingOf(context).top;
    const double bannerHeight = 168;
    const double avatarRadius = 50;

    final avatarUrl = user.profileUrl?.trim() ?? '';
    final hasAvatar =
        avatarUrl.startsWith('http://') || avatarUrl.startsWith('https://');

    return Column(
      children: [
        SizedBox(
          height: topPadding + bannerHeight + avatarRadius - 8,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Header Biru Melengkung dengan pattern selaras ProfileScreen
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
                    children: [
                      IconButton(
                        key: const Key('account_back_button'),
                        onPressed: () => _popWithResult(),
                        icon: const Icon(
                          Icons.chevron_left_rounded,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                      const Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: Text(
                            'Akun',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        key: const Key('account_notification_button'),
                        tooltip: 'Notifikasi',
                        onPressed: _openNotifications,
                        icon: const Icon(
                          Icons.notifications_none_rounded,
                          color: Colors.white,
                          size: 26,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Foto Profil Bulat Overlap + Tombol Edit Foto di Kanan Bawah
              Positioned(
                top: topPadding + bannerHeight - avatarRadius - 8,
                left: 0,
                right: 0,
                child: Center(
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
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
                      Positioned(
                        right: -2,
                        bottom: 0,
                        child: Material(
                          color: const Color(0xFF0A84DC),
                          shape: const CircleBorder(
                            side: BorderSide(color: Colors.white, width: 2.5),
                          ),
                          elevation: 2,
                          child: InkWell(
                            key: const Key('account_edit_avatar_button'),
                            customBorder: const CircleBorder(),
                            onTap: _awaitingAvatarUpdate
                                ? null
                                : () => _pickAndUploadAvatar(user),
                            child: SizedBox(
                              width: 34,
                              height: 34,
                              child: _awaitingAvatarUpdate
                                  ? const Padding(
                                      padding: EdgeInsets.all(8),
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Icon(
                                      Icons.photo_outlined,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                            ),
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
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            user.fullName,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 19,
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
      ],
    );
  }

  Widget _buildAccountInfoSection(User user) {
    final npmValue = (user.npm?.trim().isNotEmpty ?? false)
        ? user.npm!.trim()
        : (user.nomorMahasiswa?.trim().isNotEmpty ?? false)
            ? user.nomorMahasiswa!.trim()
            : '-';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(title: 'Informasi Akun'),
          const SizedBox(height: 10),
          _buildCardContainer(
            child: Column(
              children: [
                _buildInfoRow(
                  icon: Icons.badge_rounded,
                  value: npmValue,
                  label: 'NPM',
                  copyKey: const Key('account_copy_npm'),
                  onCopy: () => _copyToClipboard('NPM', npmValue),
                ),
                _buildCardDivider(),
                _buildInfoRow(
                  icon: Icons.mail_rounded,
                  value: user.email,
                  label: 'Email',
                  copyKey: const Key('account_copy_email'),
                  onCopy: () => _copyToClipboard('Email', user.email),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditProfileSection(User user) {
    final bioText = user.bio?.trim() ?? '';
    final displayBio = bioText.isNotEmpty ? bioText : 'Belum ada deskripsi';
    final usernameText = '@${user.username}';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(
            key: const Key('account_edit_profile_header'),
            title: 'Edit Profil',
            onTap: () => _openEditProfile(user),
          ),
          const SizedBox(height: 10),
          _buildCardContainer(
            child: Column(
              children: [
                _buildInfoRow(
                  icon: Icons.person_rounded,
                  value: user.fullName,
                  label: 'Nama Lengkap',
                  copyKey: const Key('account_copy_name'),
                  onTap: () => _openEditProfile(user),
                  onCopy: () => _copyToClipboard('Nama Lengkap', user.fullName),
                ),
                _buildCardDivider(),
                _buildInfoRow(
                  icon: Icons.account_box_rounded,
                  value: usernameText,
                  label: 'Username',
                  copyKey: const Key('account_copy_username'),
                  onTap: () => _openEditProfile(user),
                  onCopy: () => _copyToClipboard('Username', usernameText),
                ),
                _buildCardDivider(),
                _buildInfoRow(
                  icon: Icons.assignment_rounded,
                  value: displayBio,
                  label: 'Deskripsi',
                  isPlaceholder: bioText.isEmpty,
                  copyKey: const Key('account_copy_bio'),
                  onTap: () => _openEditProfile(user),
                  onCopy: () => _copyToClipboard('Deskripsi', bioText),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildManageInterestsSection(User user) {
    final interests = user.interests;
    final hasMore = interests.length > 3;
    final visibleInterests = (_showAllInterests || !hasMore)
        ? interests
        : interests.take(3).toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(
            key: const Key('account_manage_interests_header'),
            title: 'Kelola Minat',
            onTap: () => _openManageInterests(user),
          ),
          const SizedBox(height: 10),
          _buildCardContainer(
            child: interests.isEmpty
                ? InkWell(
                    onTap: () => _openManageInterests(user),
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 18,
                      ),
                      child: Row(
                        children: [
                          _buildIconBox(Icons.verified_rounded),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              'Belum ada minat. Ketuk untuk menambahkan.',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: Color(0xFF9CA3AF),
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  )
                : Column(
                    children: [
                      for (int i = 0; i < visibleInterests.length; i++) ...[
                        InkWell(
                          onTap: () => _openManageInterests(user),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 13,
                            ),
                            child: Row(
                              children: [
                                _buildIconBox(Icons.verified_rounded, size: 40),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Text(
                                    visibleInterests[i],
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF1F2937),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (i < visibleInterests.length - 1 || hasMore)
                          _buildCardDivider(),
                      ],
                      if (hasMore)
                        InkWell(
                          key: const Key('account_interests_toggle'),
                          onTap: () => setState(
                            () => _showAllInterests = !_showAllInterests,
                          ),
                          borderRadius: const BorderRadius.vertical(
                            bottom: Radius.circular(16),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  _showAllInterests
                                      ? 'Lebih sedikit'
                                      : 'Selengkapnya',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(
                                  _showAllInterests
                                      ? Icons.keyboard_arrow_up_rounded
                                      : Icons.keyboard_arrow_down_rounded,
                                  size: 18,
                                  color: Colors.grey.shade600,
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFaqSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(title: 'Frequently Asked Question'),
          const SizedBox(height: 10),
          _buildCardContainer(
            child: Column(
              children: [
                for (int i = 0; i < _faqItems.length; i++) ...[
                  InkWell(
                    key: Key('account_faq_item_$i'),
                    onTap: () {
                      setState(() {
                        _expandedFaqIndex = _expandedFaqIndex == i ? null : i;
                      });
                    },
                    borderRadius: BorderRadius.vertical(
                      top: i == 0 ? const Radius.circular(16) : Radius.zero,
                      bottom: i == _faqItems.length - 1
                          ? const Radius.circular(16)
                          : Radius.zero,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 15,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _faqItems[i].question,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF1F2937),
                                  ),
                                ),
                              ),
                              Icon(
                                _expandedFaqIndex == i
                                    ? Icons.keyboard_arrow_down_rounded
                                    : Icons.chevron_right_rounded,
                                color: const Color(0xFF4B5563),
                                size: 22,
                              ),
                            ],
                          ),
                          AnimatedCrossFade(
                            firstChild: const SizedBox.shrink(),
                            secondChild: Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: Text(
                                _faqItems[i].answer,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  color: Color(0xFF4B5563),
                                  height: 1.45,
                                ),
                              ),
                            ),
                            crossFadeState: _expandedFaqIndex == i
                                ? CrossFadeState.showSecond
                                : CrossFadeState.showFirst,
                            duration: const Duration(milliseconds: 200),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (i < _faqItems.length - 1) _buildCardDivider(),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogoutSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: _buildCardContainer(
        child: InkWell(
          key: const Key('account_logout_button'),
          onTap: _isLoggingOut ? null : _confirmAndLogout,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF2F2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: _isLoggingOut
                      ? const Padding(
                          padding: EdgeInsets.all(10),
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Color(0xFFDC2626),
                          ),
                        )
                      : const Icon(
                          Icons.logout_rounded,
                          color: Color(0xFFDC2626),
                          size: 22,
                        ),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Text(
                    'Logout',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFDC2626),
                    ),
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Color(0xFFDC2626),
                  size: 22,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader({
    Key? key,
    required String title,
    VoidCallback? onTap,
  }) {
    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1F2937),
            ),
          ),
          if (onTap != null)
            const Icon(
              Icons.chevron_right_rounded,
              color: Color(0xFF4B5563),
              size: 22,
            ),
        ],
      ),
    );

    if (onTap == null) return content;

    return InkWell(
      key: key,
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: content,
    );
  }

  Widget _buildCardContainer({required Widget child}) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: child,
      ),
    );
  }

  Widget _buildCardDivider() {
    return const Divider(
      height: 1,
      thickness: 1,
      color: Color(0xFFF1F5F9),
    );
  }

  Widget _buildIconBox(IconData icon, {double size = 44}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        icon,
        color: const Color(0xFF0175C8),
        size: size * 0.5,
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String value,
    required String label,
    required Key copyKey,
    required VoidCallback onCopy,
    VoidCallback? onTap,
    bool isPlaceholder = false,
  }) {
    final rowContent = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          _buildIconBox(icon),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: isPlaceholder
                        ? Colors.grey.shade400
                        : const Color(0xFF1F2937),
                    fontStyle:
                        isPlaceholder ? FontStyle.italic : FontStyle.normal,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: Colors.grey.shade500,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            key: copyKey,
            tooltip: 'Salin $label',
            onPressed: onCopy,
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            padding: const EdgeInsets.all(6),
            icon: const Icon(
              Icons.content_copy_rounded,
              color: Color(0xFF9CA3AF),
              size: 20,
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return rowContent;

    return InkWell(
      onTap: onTap,
      child: rowContent,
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
