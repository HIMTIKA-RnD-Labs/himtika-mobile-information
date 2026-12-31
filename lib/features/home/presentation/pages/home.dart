import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:himtika_mobile_information/core/blocs/connectivity_bloc.dart';
import 'package:himtika_mobile_information/core/injection_container.dart';
import 'package:himtika_mobile_information/features/calendar/presentation/bloc/invitation/invitation_bloc.dart';
import 'package:himtika_mobile_information/features/calendar/presentation/pages/calendar_screen.dart';
import 'package:himtika_mobile_information/features/calendar/presentation/pages/notification_page.dart';
import 'package:himtika_mobile_information/features/hicode/domain/entities/hicode_resume_data.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/bloc/sub_chapter_detail/sub_chapter_detail_bloc.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/pages/main_screen.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/pages/sub_chapter_detail.dart';
import 'package:himtika_mobile_information/features/himtika/presentation/pages/himtika_screen.dart';
import 'package:himtika_mobile_information/features/home/presentation/pages/sidebar_home.dart';
import 'package:himtika_mobile_information/features/profile/presentation/pages/profile_screen.dart';
import 'package:himtika_mobile_information/utility/comingsoon_screen.dart';
import 'package:himtika_mobile_information/utility/undermaintance_screen.dart';

import '../bloc/home_bloc.dart';
import '../bloc/home_event.dart';
import '../bloc/home_state.dart';
import '../widgets/home_banner_section.dart';
import '../widgets/home_division_section.dart';
import '../widgets/home_hicode_card.dart';
import '../widgets/home_support_card.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => sl<HomeBloc>()..add(const LoadHomeData()),
        ),
        BlocProvider(
          create: (_) => sl<InvitationBloc>()..add(LoadMyInvitations()),
        ),
      ],
      child: const _HomePageView(),
    );
  }
}

class _HomePageView extends StatefulWidget {
  const _HomePageView();

  @override
  State<_HomePageView> createState() => _HomePageViewState();
}

class _HomePageViewState extends State<_HomePageView> {
  static const double _defaultSupportCardHeight = 180.0;

  int _selectedIndex = 0;
  bool _wasOffline = false;
  bool _isNavigatingHiCode = false;

  final ScrollController _homeScrollController = ScrollController();
  final GlobalKey _supportCardKey = GlobalKey();
  final ValueNotifier<bool> _showSupportFabNotifier = ValueNotifier<bool>(true);
  double _cachedSupportCardHeight = _defaultSupportCardHeight;

  @override
  void initState() {
    super.initState();
    _homeScrollController.addListener(_updateSupportFabVisibility);
    final connectivity = context.read<ConnectivityBloc>().state;
    if (connectivity.hasChecked && !connectivity.isOnline) {
      _wasOffline = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showOfflineBanner();
      });
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _measureSupportCardAndUpdateFab();
    });
  }

  @override
  void dispose() {
    _homeScrollController.removeListener(_updateSupportFabVisibility);
    _homeScrollController.dispose();
    _showSupportFabNotifier.dispose();
    super.dispose();
  }

  void _measureSupportCardAndUpdateFab() {
    if (!mounted) return;
    final cardContext = _supportCardKey.currentContext;
    if (cardContext != null) {
      final cardBox = cardContext.findRenderObject() as RenderBox?;
      if (cardBox != null && cardBox.attached && cardBox.size.height > 0) {
        _cachedSupportCardHeight = cardBox.size.height;
      }
    }
    _updateSupportFabVisibility();
  }

  void _updateSupportFabVisibility() {
    if (!mounted || !_homeScrollController.hasClients) return;
    final position = _homeScrollController.position;
    if (!position.hasContentDimensions) return;

    // HomeSupportCard selalu di bagian paling bawah + gap 24px.
    // Card mulai terlihat minimal 24px ketika sisa scroll di bawah (extentAfter) < tinggi card.
    final bool isCardVisible = position.extentAfter < _cachedSupportCardHeight;
    final bool shouldShowFab = !isCardVisible;

    if (shouldShowFab != _showSupportFabNotifier.value) {
      _showSupportFabNotifier.value = shouldShowFab;
    }
  }

  void _onBottomNavTapped(int index) {
    if (_selectedIndex == index) return;
    if (index == 0) {
      setState(() => _selectedIndex = 0);
      return;
    }

    setState(() => _selectedIndex = index);

    if (index == 3) {
      final homeBloc = context.read<HomeBloc>();
      Navigator.push<bool>(
        context,
        MaterialPageRoute(builder: (_) => const ProfileScreen()),
      ).then((profileUpdated) {
        if (mounted) {
          setState(() => _selectedIndex = 0);
        }
        if (profileUpdated == true && !homeBloc.isClosed) {
          homeBloc.add(const LoadHomeData());
        }
      });
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const UnderMaintenanceScreen()),
    ).then((_) {
      if (mounted) {
        setState(() => _selectedIndex = 0);
      }
    });
  }

  void _showOfflineBanner() {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Koneksi internet terputus.'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 3),
        ),
      );
  }

  void _showOnlineBanner() {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Kembali online! Menyegarkan data...'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
  }

  Future<void> _refreshAllData() async {
    if (!mounted) return;
    final completer = Completer<void>();
    context.read<HomeBloc>().add(LoadHomeData(completer: completer));
    context.read<InvitationBloc>().add(LoadMyInvitations());
    await completer.future;
  }

  @override
  Widget build(BuildContext context) {
    final double statusBarHeight = MediaQuery.paddingOf(context).top;

    return MultiBlocListener(
      listeners: [
        BlocListener<ConnectivityBloc, ConnectivityState>(
          listenWhen: (previous, current) => current.hasChecked,
          listener: (context, connState) {
            if (!connState.isOnline) {
              if (!_wasOffline) {
                _wasOffline = true;
                _showOfflineBanner();
              }
            } else if (_wasOffline) {
              _wasOffline = false;
              _showOnlineBanner();
              _refreshAllData();
            }
          },
        ),
        BlocListener<HomeBloc, HomeState>(
          listenWhen: (previous, current) =>
              previous.isLoading != current.isLoading ||
              previous.divisions.length != current.divisions.length ||
              previous.banners.length != current.banners.length,
          listener: (context, state) {
            if (!state.isLoading) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _measureSupportCardAndUpdateFab();
              });
            }
          },
        ),
        BlocListener<HomeBloc, HomeState>(
          listenWhen: (previous, current) =>
              current.errorMessage != null &&
              current.errorMessage != previous.errorMessage,
          listener: (context, state) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: Colors.orange.shade700,
                duration: const Duration(seconds: 3),
              ),
            );
          },
        ),
      ],
      child: Scaffold(
        endDrawer: const SidebarHome(),
        body: BlocBuilder<HomeBloc, HomeState>(
          builder: (context, state) {
            if (state.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            return Stack(
              children: [
                const Positioned.fill(
                  child: RepaintBoundary(
                    child: Image(
                      image: ResizeImage(
                        AssetImage('src/features/home/images/pattern.png'),
                        width: 720,
                      ),
                      opacity: AlwaysStoppedAnimation(0.1),
                      fit: BoxFit.cover,
                      filterQuality: FilterQuality.low,
                    ),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(context, state, statusBarHeight),
                    Expanded(
                      child: NotificationListener<ScrollMetricsNotification>(
                        onNotification: (_) {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            _measureSupportCardAndUpdateFab();
                          });
                          return false;
                        },
                        child: RefreshIndicator(
                          onRefresh: _refreshAllData,
                          child: SingleChildScrollView(
                            key: const Key('home_scroll_view'),
                            controller: _homeScrollController,
                            physics: const AlwaysScrollableScrollPhysics(),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 16),
                                HomeBannerSection(banners: state.banners),
                                _buildMenuGrid(context),
                                HomeHicodeCard(
                                  resumeData: state.hiCodeResume,
                                  onStartLearning: () => _openHiCode(context),
                                  onContinueLearning: () {
                                    final resume = state.hiCodeResume;
                                    if (resume != null) {
                                      _continueHiCode(context, resume);
                                    } else {
                                      _openHiCode(context);
                                    }
                                  },
                                ),
                                const SizedBox(height: 24),
                                HomeDivisionSection(divisions: state.divisions),
                                const SizedBox(height: 24),
                                HomeSupportCard(key: _supportCardKey),
                                const SizedBox(height: 24),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Positioned(
                  right: 16,
                  bottom: 16,
                  child: ValueListenableBuilder<bool>(
                    valueListenable: _showSupportFabNotifier,
                    builder: (context, visible, _) => HomeWhatsappFloatingButton(
                      visible: visible,
                      onTap: () =>
                          HomeSupportCard.launchSupportWhatsApp(context),
                    ),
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

  Widget _buildHeader(
    BuildContext context,
    HomeState state,
    double statusBarHeight,
  ) {
    return Container(
      padding: EdgeInsets.only(
        top: statusBarHeight + 20,
        bottom: 20,
        left: 16,
        right: 16,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFF0175C8),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
        image: DecorationImage(
          image: AssetImage('src/features/hicode/images/pattern_card.png'),
          fit: BoxFit.cover,
          opacity: 1.0,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Selamat Datang,',
                  style: TextStyle(color: Colors.white, fontSize: 14),
                ),
                Text(
                  state.currentUser?.fullName ?? 'Pengguna',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Row(
            children: [
              BlocBuilder<InvitationBloc, InvitationState>(
                builder: (context, invState) {
                  final bool hasNotifications =
                      invState.status == InvitationStatus.loaded &&
                          invState.invitations.isNotEmpty;

                  return Stack(
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.notifications_outlined,
                          color: Colors.white,
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => BlocProvider.value(
                                value: context.read<InvitationBloc>(),
                                child: const NotificationPage(),
                              ),
                            ),
                          );
                        },
                      ),
                      if (hasNotifications)
                        Positioned(
                          top: 10,
                          right: 10,
                          child: Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: Colors.redAccent,
                              shape: BoxShape.circle,
                              border:
                                  Border.all(color: Colors.white, width: 1.5),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
              Builder(
                builder: (context) => IconButton(
                  icon: const Icon(Icons.menu, color: Colors.white),
                  onPressed: () => Scaffold.of(context).openEndDrawer(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMenuGrid(BuildContext context) {
    return RepaintBoundary(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Card(
          color: Colors.white,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _menuItem(
                        'src/features/home/icons/himtika.png',
                        'HIMTIKA',
                        const [Color(0xFF32B7FF), Color(0xFF32B7FF)],
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const HimtikaScreen()),
                          ).then((result) {
                            if (result == true && context.mounted) {
                              context
                                  .read<HomeBloc>()
                                  .add(const LoadHomeData());
                            }
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _menuItem(
                        'src/features/home/icons/hicode.svg',
                        'HiCode',
                        const [Color(0xFF333C66), Color(0xFF2D365E)],
                        () => _openHiCode(context),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _menuItem(
                        'src/features/home/icons/hiconnect.svg',
                        'HiConnect',
                        const [Color(0xFFFFC107), Color(0xFFFFC107)],
                        () => _openComingSoon(context),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _menuItem(
                        'src/features/home/icons/hiagenda.svg',
                        'HiAgenda',
                        const [Color(0xFFDBF6BF), Color(0xFFDBF6BF)],
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const CalendarScreen()),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _menuItem(
                        'src/features/home/icons/hispace.svg',
                        'HiSpace',
                        const [Color(0xFF402DAE), Color(0xFFBD63D1)],
                        () => _openComingSoon(context),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _menuItem(
                        'src/features/home/icons/kontak.svg',
                        'HiLecturer',
                        const [Color(0xFFF4BF75), Color(0xFFF4BF75)],
                        () => _openComingSoon(context),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _menuItem(
                        'src/features/home/icons/event.svg',
                        'Event',
                        const [Color(0xFF4CAF50), Color(0xFF4CAF50)],
                        () => _openComingSoon(context),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _menuItem(
                        'src/features/home/icons/more.svg',
                        'More',
                        const [Color(0xFFF7F7F7), Color(0xFFF7F7F7)],
                        () => _openComingSoon(context),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openHiCode(BuildContext context) async {
    if (_isNavigatingHiCode) return;
    _isNavigatingHiCode = true;
    final homeBloc = context.read<HomeBloc>();
    final userName = homeBloc.state.currentUser?.username ?? 'Penantang';
    try {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => HicodeScreen(userName: userName),
        ),
      );
      if (!homeBloc.isClosed) {
        homeBloc.add(const RefreshHiCodeResume());
      }
    } finally {
      _isNavigatingHiCode = false;
    }
  }

  Future<void> _continueHiCode(
    BuildContext context,
    HiCodeResumeData resume,
  ) async {
    if (_isNavigatingHiCode) return;
    _isNavigatingHiCode = true;
    final homeBloc = context.read<HomeBloc>();
    final userName = homeBloc.state.currentUser?.username ?? 'Penantang';
    try {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (_) => sl<SubChapterDetailBloc>(),
            child: SubChapterDetailScreen(
              subChapterId: resume.chapterId,
              userName: userName,
              materialId: resume.materialId,
              materialTitle: resume.materialTitle,
              initialSlideIndex: resume.slideIndex,
            ),
          ),
        ),
      );
      if (!homeBloc.isClosed) {
        homeBloc.add(const RefreshHiCodeResume());
      }
    } finally {
      _isNavigatingHiCode = false;
    }
  }

  void _openComingSoon(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ComingsoonScreen()),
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
        currentIndex: _selectedIndex,
        onTap: _onBottomNavTapped,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.blue,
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

  Widget _menuItem(
    String assetPath,
    String label,
    List<Color> gradientColors,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: gradientColors,
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.all(8),
            child: _buildImage(assetPath),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildImage(String assetPath) {
    if (assetPath.toLowerCase().endsWith('.svg')) {
      return SvgPicture.asset(assetPath, fit: BoxFit.contain);
    }
    return Image.asset(assetPath, fit: BoxFit.contain);
  }
}
