import 'package:flutter/material.dart';
import 'package:himtika_mobile_information/core/helpers/image_optimizer.dart';
import '../../domain/entities/home_banner.dart';

class HomeBannerSection extends StatelessWidget {
  final List<HomeBanner> banners;

  const HomeBannerSection({super.key, required this.banners});

  @override
  Widget build(BuildContext context) {
    if (banners.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Terbaru',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: banners.length,
            itemBuilder: (_, index) {
              final banner = banners[index];
              final optimizedUrl = ImageOptimizer.getOptimizedUrl(
                banner.imageUrl,
                width: 600,
                quality: 80,
              );

              return Container(
                width: 200,
                margin: EdgeInsets.only(
                  left: index == 0 ? 16 : 8,
                  right: index == banners.length - 1 ? 16 : 0,
                ),
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(12),
                ),
                clipBehavior: Clip.antiAlias,
                child: optimizedUrl.isEmpty
                    ? _buildFallback()
                    : Image.network(
                        optimizedUrl,
                        fit: BoxFit.cover,
                        cacheWidth: 600,
                        frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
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
                      ),
              );
            },
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: Colors.grey.shade200,
      alignment: Alignment.center,
      child: SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: Colors.blue.shade300,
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
        size: 28,
      ),
    );
  }
}
