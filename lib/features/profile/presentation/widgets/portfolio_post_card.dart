import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:himtika_mobile_information/core/helpers/image_optimizer.dart';
import 'package:share_plus/share_plus.dart';
import '../../domain/entities/user_portfolio.dart';

class PortfolioPostCard extends StatefulWidget {
  final UserPortfolio portfolio;
  final bool isOwner;
  final bool isLiking;
  final VoidCallback onToggleLike;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const PortfolioPostCard({
    super.key,
    required this.portfolio,
    required this.isOwner,
    this.isLiking = false,
    required this.onToggleLike,
    this.onEdit,
    this.onDelete,
  });

  static String formatIndonesianDate(DateTime date) {
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    final local = date.toLocal();
    return '${local.day} ${months[local.month - 1]} ${local.year}';
  }

  @override
  State<PortfolioPostCard> createState() => _PortfolioPostCardState();
}

class _PortfolioPostCardState extends State<PortfolioPostCard> {
  int _activeImageIndex = 0;

  @override
  void didUpdateWidget(covariant PortfolioPostCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final maxIdx = widget.portfolio.imageUrls.length - 1;
    if (maxIdx < 0) {
      _activeImageIndex = 0;
    } else if (_activeImageIndex > maxIdx) {
      _activeImageIndex = maxIdx;
    }
  }

  Future<void> _sharePortfolio() async {
    try {
      await Share.share(
        widget.portfolio.shareText,
        subject: widget.portfolio.title,
      );
    } catch (_) {
      if (!mounted) return;
      await Clipboard.setData(ClipboardData(text: widget.portfolio.shareUrl));
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Link postingan disalin ke clipboard.')),
        );
    }
  }

  Future<void> _copyLink() async {
    await Clipboard.setData(ClipboardData(text: widget.portfolio.shareUrl));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Link postingan disalin ke clipboard.')),
      );
  }

  void _openImageViewer(int initialIndex) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _PortfolioImageViewerScreen(
          imageUrls: widget.portfolio.imageUrls,
          initialIndex: initialIndex,
          title: widget.portfolio.title,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final portfolio = widget.portfolio;
    final avatarUrl = portfolio.authorAvatarUrl?.trim() ?? '';
    final hasAvatar =
        avatarUrl.startsWith('http://') || avatarUrl.startsWith('https://');
    final images = portfolio.imageUrls;

    return RepaintBoundary(
      child: Container(
        color: Colors.white,
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Avatar, Nama, Tanggal, Menu ...
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: const Color(0xFFE3F2FD),
                  backgroundImage: hasAvatar
                      ? ResizeImage(
                          NetworkImage(
                            ImageOptimizer.getOptimizedUrl(
                              avatarUrl,
                              width: 160,
                              quality: 80,
                            ),
                          ),
                          width: 160,
                        )
                      : null,
                  child: !hasAvatar
                      ? Text(
                          _initials(portfolio.authorName),
                          style: const TextStyle(
                            color: Color(0xFF0175C8),
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        portfolio.authorName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF111827),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        PortfolioPostCard.formatIndonesianDate(
                          portfolio.createdAt,
                        ),
                        style: TextStyle(
                          fontSize: 12.5,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  key: Key('portfolio_menu_${portfolio.id}'),
                  icon: const Icon(
                    Icons.more_horiz_rounded,
                    color: Color(0xFF374151),
                  ),
                  onSelected: (value) {
                    if (value == 'edit') {
                      widget.onEdit?.call();
                    } else if (value == 'delete') {
                      widget.onDelete?.call();
                    } else if (value == 'copy_link') {
                      _copyLink();
                    }
                  },
                  itemBuilder: (context) => [
                    if (widget.isOwner && widget.onEdit != null)
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit_outlined, size: 18),
                            SizedBox(width: 10),
                            Text('Edit Portfolio'),
                          ],
                        ),
                      ),
                    const PopupMenuItem(
                      value: 'copy_link',
                      child: Row(
                        children: [
                          Icon(Icons.link_rounded, size: 18),
                          SizedBox(width: 10),
                          Text('Salin Link'),
                        ],
                      ),
                    ),
                    if (widget.isOwner && widget.onDelete != null)
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(
                              Icons.delete_outline,
                              size: 18,
                              color: Colors.redAccent,
                            ),
                            SizedBox(width: 10),
                            Text(
                              'Hapus Portfolio',
                              style: TextStyle(color: Colors.redAccent),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Judul & Deskripsi Karya
            if (portfolio.title.isNotEmpty)
              Text(
                portfolio.title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF111827),
                ),
              ),
            if (portfolio.description.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                portfolio.description,
                style: const TextStyle(
                  fontSize: 13.5,
                  color: Color(0xFF374151),
                  height: 1.45,
                ),
              ),
            ],

            // Gambar Portfolio (1..5 gambar)
            if (images.isNotEmpty) ...[
              const SizedBox(height: 12),
              _buildImageCarousel(images),
            ],

            const SizedBox(height: 10),

            // Baris Aksi: Like (kiri) & Bagikan (kanan)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                InkWell(
                  key: Key('portfolio_like_${portfolio.id}'),
                  borderRadius: BorderRadius.circular(20),
                  onTap: widget.isLiking ? null : widget.onToggleLike,
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          portfolio.isLikedByMe
                              ? Icons.thumb_up_alt_rounded
                              : Icons.thumb_up_alt_outlined,
                          size: 20,
                          color: portfolio.isLikedByMe
                              ? const Color(0xFF0175C8)
                              : const Color(0xFF1F2937),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${portfolio.likeCount}',
                          key: Key('portfolio_like_count_${portfolio.id}'),
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: portfolio.isLikedByMe
                                ? const Color(0xFF0175C8)
                                : const Color(0xFF1F2937),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                InkWell(
                  key: Key('portfolio_share_${portfolio.id}'),
                  borderRadius: BorderRadius.circular(20),
                  onTap: _sharePortfolio,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.send_outlined,
                          size: 19,
                          color: Color(0xFF1F2937),
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Bagikan',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageCarousel(List<String> images) {
    final safeIndex = _activeImageIndex.clamp(0, images.length - 1);

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: AspectRatio(
        aspectRatio: 16 / 10,
        child: Stack(
          children: [
            PageView.builder(
              itemCount: images.length,
              onPageChanged: (idx) {
                if (mounted) setState(() => _activeImageIndex = idx);
              },
              itemBuilder: (context, index) {
                final optimized = ImageOptimizer.getOptimizedUrl(
                  images[index],
                  width: 960,
                  quality: 82,
                );
                return GestureDetector(
                  onTap: () => _openImageViewer(index),
                  child: Container(
                    color: Colors.grey.shade200,
                    child: Image.network(
                      optimized,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                      cacheWidth: 960,
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;
                        return const Center(
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        );
                      },
                      errorBuilder: (_, __, ___) => Center(
                        child: Icon(
                          Icons.broken_image_outlined,
                          size: 36,
                          color: Colors.grey.shade400,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            if (images.length > 1)
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.58),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    '${safeIndex + 1}/${images.length}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
          ],
        ),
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

class _PortfolioImageViewerScreen extends StatefulWidget {
  final List<String> imageUrls;
  final int initialIndex;
  final String title;

  const _PortfolioImageViewerScreen({
    required this.imageUrls,
    required this.initialIndex,
    required this.title,
  });

  @override
  State<_PortfolioImageViewerScreen> createState() =>
      _PortfolioImageViewerScreenState();
}

class _PortfolioImageViewerScreenState
    extends State<_PortfolioImageViewerScreen> {
  late final PageController _controller;
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
    _controller = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(
          widget.imageUrls.length > 1
              ? '${_index + 1} / ${widget.imageUrls.length}'
              : widget.title,
          style: const TextStyle(fontSize: 16),
        ),
      ),
      body: PageView.builder(
        controller: _controller,
        itemCount: widget.imageUrls.length,
        onPageChanged: (i) => setState(() => _index = i),
        itemBuilder: (_, i) => InteractiveViewer(
          minScale: 1.0,
          maxScale: 4.0,
          child: Center(
            child: Image.network(
              widget.imageUrls[i],
              fit: BoxFit.contain,
              cacheWidth: 1440,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.broken_image_outlined,
                color: Colors.white54,
                size: 48,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
