import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:himtika_mobile_information/core/blocs/connectivity_bloc.dart';
import 'package:himtika_mobile_information/core/injection_container.dart';
import 'package:himtika_mobile_information/features/calendar/presentation/bloc/invitation/invitation_bloc.dart';
import 'package:himtika_mobile_information/features/calendar/presentation/pages/calendar_screen.dart';
import 'package:himtika_mobile_information/features/calendar/presentation/pages/notification_page.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/pages/main_screen.dart';
import 'package:himtika_mobile_information/features/himtika/presentation/pages/himtika_screen.dart';
import 'package:himtika_mobile_information/features/home/presentation/pages/sidebar_home.dart';
import 'package:himtika_mobile_information/utility/comingsoon_screen.dart';
import 'package:himtika_mobile_information/utility/undermaintance_screen.dart';

import '../bloc/home_bloc.dart';
import '../bloc/home_event.dart';
import '../bloc/home_state.dart';
import '../widgets/home_banner_section.dart';
import '../widgets/home_division_section.dart';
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
  int _selectedIndex = 0;
  bool _wasOffline = false;

  @override
  void initState() {
    super.initState();
    final connectivity = context.read<ConnectivityBloc>().state;
    if (!connectivity.isOnline) {
      _wasOffline = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showOfflineBanner();
      });
    }
  }

  void _onBottomNavTapped(int index) {
    if (_selectedIndex == index) return;
    if (index == 0) {
      setState(() => _selectedIndex = 0);
      return;
    }

    setState(() => _selectedIndex = index);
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
    final screenWidth = MediaQuery.of(context).size.width;
    final double gridItemWidth = (screenWidth - 32 - (3 * 8)) / 4;
    const double gridItemHeight = 100;
    final double childAspectRatio = gridItemWidth / gridItemHeight;

    return MultiBlocListener(
      listeners: [
        BlocListener<ConnectivityBloc, ConnectivityState>(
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

            final double statusBarHeight = MediaQuery.of(context).padding.top;

            return Stack(
              children: [
                Opacity(
                  opacity: 0.1,
                  child: Image.asset(
                    'src/features/home/images/pattern.png',
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(context, state, statusBarHeight),
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: _refreshAllData,
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 16),
                              HomeBannerSection(banners: state.banners),
                              _buildMenuGrid(context, childAspectRatio),
                              const SizedBox(height: 24),
                              HomeDivisionSection(divisions: state.divisions),
                              const SizedBox(height: 24),
                              const HomeSupportCard(),
                              const SizedBox(height: 24),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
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
        color: Colors.blue,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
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

  Widget _buildMenuGrid(BuildContext context, double childAspectRatio) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Card(
        color: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
          child: GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 4,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: childAspectRatio,
            children: [
              _menuItem(
                'src/features/home/icons/himtika.png',
                'HIMTIKA',
                const [Color(0xFF32B7FF), Color(0xFF32B7FF)],
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const HimtikaScreen()),
                  ).then((result) {
                    if (result == true && context.mounted) {
                      context.read<HomeBloc>().add(const LoadHomeData());
                    }
                  });
                },
              ),
              _menuItem(
                'src/features/home/icons/hicode.svg',
                'HiCode',
                const [Color(0xFF333C66), Color(0xFF2D365E)],
                () {
                  final userName =
                      context.read<HomeBloc>().state.currentUser?.username ??
                          'Penantang';
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => HicodeScreen(userName: userName),
                    ),
                  );
                },
              ),
              _menuItem(
                'src/features/home/icons/hiconnect.svg',
                'HiConnect',
                const [Color(0xFFFFC107), Color(0xFFFFC107)],
                () => _openComingSoon(context),
              ),
              _menuItem(
                'src/features/home/icons/hiagenda.svg',
                'HiAgenda',
                const [Color(0xFFDBF6BF), Color(0xFFDBF6BF)],
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CalendarScreen()),
                  );
                },
              ),
              _menuItem(
                'src/features/home/icons/hispace.svg',
                'HiSpace',
                const [Color(0xFF402DAE), Color(0xFFBD63D1)],
                () => _openComingSoon(context),
              ),
              _menuItem(
                'src/features/home/icons/kontak.svg',
                'HiLecturer',
                const [Color(0xFFF4BF75), Color(0xFFF4BF75)],
                () => _openComingSoon(context),
              ),
              _menuItem(
                'src/features/home/icons/event.svg',
                'Event',
                const [Color(0xFF4CAF50), Color(0xFF4CAF50)],
                () => _openComingSoon(context),
              ),
              _menuItem(
                'src/features/home/icons/more.svg',
                'More',
                const [Color(0xFFF7F7F7), Color(0xFFF7F7F7)],
                () => _openComingSoon(context),
              ),
            ],
          ),
        ),
      ),
    );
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
