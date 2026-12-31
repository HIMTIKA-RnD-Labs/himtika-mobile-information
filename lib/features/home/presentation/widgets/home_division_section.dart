import 'package:flutter/material.dart';
import 'package:himtika_mobile_information/core/helpers/image_optimizer.dart';
import 'package:himtika_mobile_information/features/himtika/presentation/pages/divisi_detail_screen.dart';
import '../../domain/entities/division.dart';

class HomeDivisionSection extends StatelessWidget {
  final List<Division> divisions;

  const HomeDivisionSection({super.key, required this.divisions});

  @override
  Widget build(BuildContext context) {
    if (divisions.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Divisi',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 8),
        RepaintBoundary(
          child: SizedBox(
            height: 100,
            child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: divisions.length,
            itemBuilder: (_, index) {
              final division = divisions[index];
              final isNetwork = division.logoUrl.startsWith('http://') ||
                  division.logoUrl.startsWith('https://');
              final optimizedUrl = isNetwork
                  ? ImageOptimizer.getOptimizedUrl(
                      division.logoUrl,
                      width: 400,
                      quality: 80,
                    )
                  : division.logoUrl;

              return Container(
                width: 200,
                margin: EdgeInsets.only(
                  left: index == 0 ? 16 : 8,
                  right: index == divisions.length - 1 ? 16 : 0,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF0175C8),
                  borderRadius: BorderRadius.circular(12),
                ),
                clipBehavior: Clip.antiAlias,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              DivisiDetailScreen(divisiId: division.name),
                        ),
                      );
                    },
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (isNetwork)
                          Image.network(
                            optimizedUrl,
                            fit: BoxFit.cover,
                            cacheWidth: 400,
                            frameBuilder: (context, child, frame,
                                wasSynchronouslyLoaded) {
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
                            errorBuilder: (_, __, ___) =>
                                _buildFallback(division.name),
                          )
                        else
                          Image.asset(
                            division.logoUrl,
                            fit: BoxFit.cover,
                            cacheWidth: 400,
                            errorBuilder: (_, __, ___) =>
                                _buildFallback(division.name),
                          ),
                        if (division.isCustom)
                          Align(
                            alignment: Alignment.bottomLeft,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              child: Text(
                                division.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  shadows: [
                                    Shadow(
                                      offset: Offset(0, 1),
                                      blurRadius: 4,
                                      color: Colors.black87,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        ),
      ],
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: const Color(0xFF0175C8),
      alignment: Alignment.center,
      child: const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: Colors.white70,
        ),
      ),
    );
  }

  Widget _buildFallback(String name) {
    return Container(
      color: const Color(0xFF0175C8),
      padding: const EdgeInsets.all(12),
      alignment: Alignment.centerLeft,
      child: Row(
        children: [
          const Icon(Icons.groups_rounded, color: Colors.white70, size: 28),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
