import 'package:flutter/material.dart';
import 'package:himtika_mobile_information/core/helpers/image_optimizer.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../domain/entities/home_banner.dart';

class HomeBannerSection extends StatefulWidget {
  final List<HomeBanner> banners;

  const HomeBannerSection({super.key, required this.banners});

  static const HomeBanner mainBanner = HomeBanner(
    id: 'main-himfo-banner',
    title: 'HIMFO — Ruang Digital Anak Informatika',
    imageUrl: 'src/features/home/images/banner_himfo.webp',
    order: -1,
  );

  @override
  State<HomeBannerSection> createState() => _HomeBannerSectionState();
}

class _HomeBannerSectionState extends State<HomeBannerSection> {
  late final PageController _pageController;
  int _currentIndex = 0;
  bool _isAnimating = false;
  int _animationToken = 0;

  List<HomeBanner> get _effectiveBanners => [
        HomeBannerSection.mainBanner,
        ...widget.banners
            .where((b) => b.id != HomeBannerSection.mainBanner.id),
      ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void didUpdateWidget(covariant HomeBannerSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    final count = _effectiveBanners.length;
    if (_currentIndex >= count) {
      _currentIndex = 0;
      if (_pageController.hasClients) {
        _pageController.jumpToPage(0);
      }
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _goToPage(int targetIndex) async {
    final total = _effectiveBanners.length;
    if (total <= 1) return;

    final normalizedIndex = ((targetIndex % total) + total) % total;
    if (normalizedIndex == _currentIndex) return;

    setState(() => _currentIndex = normalizedIndex);
    if (!_pageController.hasClients) return;

    final token = ++_animationToken;
    _isAnimating = true;
    try {
      await _pageController.animateToPage(
        normalizedIndex,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeInOutCubic,
      );
    } finally {
      if (mounted && token == _animationToken) {
        _isAnimating = false;
      }
    }
  }

  Future<void> _openBannerLink(BuildContext context, String rawUrl) async {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return;

    final uri = Uri.tryParse(trimmed);
    if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tautan banner tidak valid.')),
        );
      }
      return;
    }

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tidak dapat membuka tautan banner.')),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal membuka tautan banner.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = _effectiveBanners;
    final hasMultiple = items.length > 1;

    return RepaintBoundary(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AspectRatio(
              aspectRatio: 2 / 1,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: PageView.builder(
                          key: const Key('home_banner_carousel'),
                          controller: _pageController,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: items.length,
                          onPageChanged: (index) {
                            if (!_isAnimating && _currentIndex != index) {
                              setState(() => _currentIndex = index);
                            }
                          },
                          itemBuilder: (context, index) =>
                              _buildBannerSlide(context, items[index]),
                        ),
                      ),
                    ),
                  ),
                  if (hasMultiple) ...[
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 6),
                        child: _buildArrowButton(
                          key: const Key('home_banner_prev_button'),
                          icon: Icons.chevron_left_rounded,
                          tooltip: 'Banner sebelumnya',
                          onTap: () => _goToPage(_currentIndex - 1),
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: _buildArrowButton(
                          key: const Key('home_banner_next_button'),
                          icon: Icons.chevron_right_rounded,
                          tooltip: 'Banner berikutnya',
                          onTap: () => _goToPage(_currentIndex + 1),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (hasMultiple) ...[
              const SizedBox(height: 10),
              SizedBox(
                height: 14,
                child: Row(
                  key: const Key('home_banner_indicators'),
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(items.length, (index) {
                    final isActive = index == _currentIndex;
                    return GestureDetector(
                      key: Key('home_banner_dot_$index'),
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _goToPage(index),
                      child: SizedBox(
                        width: 16,
                        height: 14,
                        child: Center(
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOut,
                            width: isActive ? 9 : 7,
                            height: isActive ? 9 : 7,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isActive
                                  ? const Color(0xFF0175C8)
                                  : Colors.grey.shade300,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildArrowButton({
    required Key key,
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        key: key,
        color: Colors.black.withValues(alpha: 0.16),
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 30,
            height: 30,
            child: Icon(
              icon,
              color: Colors.white.withValues(alpha: 0.78),
              size: 21,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBannerSlide(BuildContext context, HomeBanner banner) {
    final imageUrl = banner.imageUrl.trim();
    final isNetwork =
        imageUrl.startsWith('http://') || imageUrl.startsWith('https://');
    final optimizedUrl = isNetwork
        ? ImageOptimizer.getOptimizedUrl(imageUrl, width: 960, quality: 82)
        : imageUrl;

    final hasLink = banner.linkUrl != null && banner.linkUrl!.trim().isNotEmpty;

    return GestureDetector(
      onTap: hasLink ? () => _openBannerLink(context, banner.linkUrl!) : null,
      child: optimizedUrl.isEmpty
          ? _buildFallback()
          : isNetwork
              ? Image.network(
                  optimizedUrl,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                  cacheWidth: 960,
                  frameBuilder:
                      (context, child, frame, wasSynchronouslyLoaded) {
                    if (wasSynchronouslyLoaded) return child;
                    return AnimatedOpacity(
                      opacity: frame == null ? 0.0 : 1.0,
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOut,
                      child: child,
                    );
                  },
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return _buildPlaceholder();
                  },
                  errorBuilder: (_, __, ___) => _buildFallback(),
                )
              : Image.asset(
                  optimizedUrl,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                  cacheWidth: 960,
                  errorBuilder: (_, __, ___) => _buildFallback(),
                ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: Colors.grey.shade200,
      alignment: Alignment.center,
      child: SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(
          strokeWidth: 2.2,
          color: Colors.blue.shade400,
        ),
      ),
    );
  }

  Widget _buildFallback() {
    return Container(
      color: Colors.grey.shade200,
      alignment: Alignment.center,
      child: Icon(
        Icons.image_not_supported_outlined,
        color: Colors.grey.shade400,
        size: 32,
      ),
    );
  }
}
