import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:himtika_mobile_information/core/helpers/image_optimizer.dart';

/// Prefix standar untuk quizId Ujian Akhir Bidang (HiCode V2).
const String kOverallExamPrefix = 'OVERALL_';

/// UUID placeholder Ujian Akhir lama (dipertahankan demi backward compatibility).
const String kLegacyOverallExamUuid = '00000000-0000-0000-0000-000000000000';

/// Membuat quizId Ujian Akhir untuk suatu bidang (`OVERALL_<categoryId>`).
String buildOverallExamQuizId(String categoryId) =>
    '$kOverallExamPrefix$categoryId';

/// Mengecek apakah [quizId] merupakan sesi Ujian Akhir (`OVERALL_EXAM`).
bool isOverallExamQuizId(String quizId) =>
    quizId.startsWith(kOverallExamPrefix) || quizId == kLegacyOverallExamUuid;

/// Mengekstrak UUID kategori dari [quizId] Ujian Akhir (null jika UUID legacy).
String? extractOverallExamCategoryId(String quizId) {
  if (quizId.startsWith(kOverallExamPrefix)) {
    final extracted = quizId.substring(kOverallExamPrefix.length);
    return extracted.isNotEmpty ? extracted : null;
  }
  return null;
}

/// Parsing hex color secara aman tanpa melempar FormatException.
Color parseHiCodeColor(
  String? hexColor, {
  Color fallback = const Color(0xFF0175C8),
}) {
  if (hexColor == null || hexColor.trim().isEmpty) {
    return fallback;
  }
  final cleaned = hexColor.trim().replaceFirst('#', '');
  final normalized = cleaned.length == 6 ? 'FF$cleaned' : cleaned;
  final parsed = int.tryParse(normalized, radix: 16);
  if (parsed == null) {
    return fallback;
  }
  return Color(parsed);
}

/// Memilih aset logo SVG lokal untuk bidang pembelajaran HiCode V2.
String? resolveCategorySvgAsset(String categoryName) {
  final lower = categoryName.toLowerCase();
  if (lower.contains('web')) {
    return 'src/features/hicode/svg/cat_web_dev.svg';
  }
  if (lower.contains('network') || lower.contains('jaringan')) {
    return 'src/features/hicode/svg/cat_networking.svg';
  }
  if (lower.contains('data') || lower.contains('science')) {
    return 'src/features/hicode/svg/cat_data_science.svg';
  }
  if (lower.contains('artificial') ||
      lower.contains('ai') ||
      lower.contains('iot')) {
    return 'src/features/hicode/svg/cat_ai.svg';
  }
  return null;
}

/// Memilih aset logo SVG lokal untuk masing-masing materi HiCode V2.
String? resolveMaterialSvgAsset(String materialTitle) {
  final lower = materialTitle.toLowerCase();
  if (lower.contains('html')) return 'src/features/hicode/svg/mat_html.svg';
  if (lower.contains('css')) return 'src/features/hicode/svg/mat_css.svg';
  if (lower.contains('javascript') || lower.contains('js')) {
    return 'src/features/hicode/svg/mat_js.svg';
  }
  if (lower.contains('git')) return 'src/features/hicode/svg/mat_git.svg';
  if (lower.contains('api') || lower.contains('rest')) {
    return 'src/features/hicode/svg/mat_rest_api.svg';
  }
  if (lower.contains('dasar jaringan')) {
    return 'src/features/hicode/svg/mat_net_basic.svg';
  }
  if (lower.contains('osi')) return 'src/features/hicode/svg/mat_osi.svg';
  if (lower.contains('tcp')) return 'src/features/hicode/svg/mat_tcpip.svg';
  if (lower.contains('subnet') || lower.contains('ip address')) {
    return 'src/features/hicode/svg/mat_subnet.svg';
  }
  if (lower.contains('routing')) {
    return 'src/features/hicode/svg/mat_routing.svg';
  }
  if (lower.contains('security')) {
    return 'src/features/hicode/svg/mat_net_security.svg';
  }
  if (lower.contains('python')) return 'src/features/hicode/svg/mat_python.svg';
  if (lower.contains('numpy')) return 'src/features/hicode/svg/mat_numpy.svg';
  if (lower.contains('pandas')) return 'src/features/hicode/svg/mat_pandas.svg';
  if (lower.contains('visual')) {
    return 'src/features/hicode/svg/mat_dataviz.svg';
  }
  if (lower.contains('statistik')) {
    return 'src/features/hicode/svg/mat_stats.svg';
  }
  if (lower.contains('machine')) return 'src/features/hicode/svg/mat_ml.svg';
  if (lower.contains('c++')) return 'src/features/hicode/svg/mat_cpp.svg';
  if (lower.contains('arduino')) {
    return 'src/features/hicode/svg/mat_arduino.svg';
  }
  if (lower.contains('sensor') || lower.contains('aktuator')) {
    return 'src/features/hicode/svg/mat_sensor.svg';
  }
  if (lower.contains('iot') || lower.contains('internet of things')) {
    return 'src/features/hicode/svg/mat_iot.svg';
  }
  if (lower.contains('artificial') || lower.contains('ai')) {
    return 'src/features/hicode/svg/mat_ai_basic.svg';
  }
  return null;
}

/// Memilih ikon vektor fallback yang relevan berdasarkan nama bidang.
IconData resolveCategoryFallbackIcon(String categoryName) {
  final lower = categoryName.toLowerCase();
  if (lower.contains('web')) {
    return Icons.web_outlined;
  }
  if (lower.contains('network') || lower.contains('jaringan')) {
    return Icons.hub_outlined;
  }
  if (lower.contains('data') || lower.contains('science')) {
    return Icons.storage_rounded;
  }
  if (lower.contains('artificial') ||
      lower.contains('ai') ||
      lower.contains('iot')) {
    return Icons.memory_rounded;
  }
  return Icons.school_outlined;
}

/// Memilih ikon vektor fallback yang relevan berdasarkan judul materi.
IconData resolveMaterialFallbackIcon(String materialTitle) {
  final lower = materialTitle.toLowerCase();
  if (lower.contains('html')) return Icons.html_rounded;
  if (lower.contains('css')) return Icons.css_rounded;
  if (lower.contains('javascript') || lower.contains('js')) {
    return Icons.javascript_rounded;
  }
  if (lower.contains('git')) return Icons.account_tree_outlined;
  if (lower.contains('api') || lower.contains('rest')) {
    return Icons.cloud_sync_outlined;
  }
  if (lower.contains('jaringan') ||
      lower.contains('osi') ||
      lower.contains('tcp') ||
      lower.contains('ip') ||
      lower.contains('routing')) {
    return Icons.lan_outlined;
  }
  if (lower.contains('security')) return Icons.shield_outlined;
  if (lower.contains('python')) return Icons.code_rounded;
  if (lower.contains('numpy') ||
      lower.contains('pandas') ||
      lower.contains('statistik')) {
    return Icons.table_chart_outlined;
  }
  if (lower.contains('visual')) return Icons.bar_chart_rounded;
  if (lower.contains('machine') || lower.contains('artificial')) {
    return Icons.psychology_outlined;
  }
  if (lower.contains('c++') || lower.contains('arduino')) {
    return Icons.developer_board_rounded;
  }
  if (lower.contains('sensor') || lower.contains('iot')) {
    return Icons.sensors_rounded;
  }
  return Icons.menu_book_rounded;
}

bool _isHttpUrl(String? url) {
  if (url == null) return false;
  final trimmed = url.trim();
  return trimmed.startsWith('http://') || trimmed.startsWith('https://');
}

/// Kotak ikon bidang dengan dukungan gambar dari server atau fallback vektor.
class HiCodeCategoryIconBox extends StatelessWidget {
  final String categoryName;
  final String? iconUrl;
  final Color themeColor;
  final double size;
  final bool filled;
  final double borderRadius;

  const HiCodeCategoryIconBox({
    super.key,
    required this.categoryName,
    this.iconUrl,
    required this.themeColor,
    this.size = 64,
    this.filled = false,
    this.borderRadius = 16,
  });

  @override
  Widget build(BuildContext context) {
    final svgAsset = resolveCategorySvgAsset(categoryName);

    Widget buildFallback() {
      if (svgAsset != null) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius),
          child: SvgPicture.asset(
            svgAsset,
            width: size,
            height: size,
            fit: BoxFit.cover,
          ),
        );
      }

      return Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(size * 0.18),
        decoration: BoxDecoration(
          color: filled ? themeColor : themeColor.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(borderRadius),
          border: filled
              ? null
              : Border.all(
                  color: themeColor.withValues(alpha: 0.35),
                  width: 1.2,
                ),
        ),
        child: Center(
          child: Icon(
            resolveCategoryFallbackIcon(categoryName),
            size: size * 0.48,
            color: filled ? Colors.white : themeColor,
          ),
        ),
      );
    }

    if (!_isHttpUrl(iconUrl)) {
      return buildFallback();
    }

    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.14),
      decoration: BoxDecoration(
        color: filled ? themeColor : themeColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(borderRadius),
        border: filled
            ? null
            : Border.all(
                color: themeColor.withValues(alpha: 0.35),
                width: 1.2,
              ),
      ),
      child: Image.network(
        ImageOptimizer.getOptimizedUrl(iconUrl, width: 180, quality: 80),
        fit: BoxFit.contain,
        cacheWidth: 180,
        loadingBuilder: (_, child, progress) =>
            progress == null ? child : buildFallback(),
        errorBuilder: (_, __, ___) => buildFallback(),
      ),
    );
  }
}

/// Kotak ikon materi dengan dukungan gambar dari server atau fallback vektor.
class HiCodeMaterialIconBox extends StatelessWidget {
  final String materialTitle;
  final String? imageUrl;
  final Color themeColor;
  final double size;
  final double borderRadius;

  const HiCodeMaterialIconBox({
    super.key,
    required this.materialTitle,
    this.imageUrl,
    required this.themeColor,
    this.size = 76,
    this.borderRadius = 14,
  });

  @override
  Widget build(BuildContext context) {
    final svgAsset = resolveMaterialSvgAsset(materialTitle);

    Widget buildFallback() {
      if (svgAsset != null) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius),
          child: SvgPicture.asset(
            svgAsset,
            width: size,
            height: size,
            fit: BoxFit.cover,
          ),
        );
      }

      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: themeColor.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        child: Center(
          child: Icon(
            resolveMaterialFallbackIcon(materialTitle),
            size: size * 0.46,
            color: themeColor,
          ),
        ),
      );
    }

    if (!_isHttpUrl(imageUrl)) {
      return buildFallback();
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image.network(
        ImageOptimizer.getOptimizedUrl(imageUrl, width: 200, quality: 75),
        width: size,
        height: size,
        fit: BoxFit.cover,
        cacheWidth: 200,
        loadingBuilder: (_, child, progress) =>
            progress == null ? child : buildFallback(),
        errorBuilder: (_, __, ___) => buildFallback(),
      ),
    );
  }
}

/// Widget countdown timer aman untuk cooldown Ujian Akhir Bidang.
class HiCodeCountdownTimer extends StatefulWidget {
  final DateTime? targetTime;
  final VoidCallback? onFinished;

  const HiCodeCountdownTimer({
    super.key,
    this.targetTime,
    this.onFinished,
  });

  @override
  State<HiCodeCountdownTimer> createState() => _HiCodeCountdownTimerState();
}

class _HiCodeCountdownTimerState extends State<HiCodeCountdownTimer> {
  Timer? _timer;
  Duration _remaining = Duration.zero;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void didUpdateWidget(covariant HiCodeCountdownTimer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.targetTime != widget.targetTime) {
      _startTimer();
    }
  }

  void _startTimer() {
    _timer?.cancel();
    if (widget.targetTime == null) {
      _remaining = Duration.zero;
      return;
    }

    _remaining = widget.targetTime!.difference(DateTime.now());
    if (_remaining.isNegative) {
      _remaining = Duration.zero;
      return;
    }

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      final updated = widget.targetTime!.difference(DateTime.now());
      if (updated.inSeconds > 0) {
        setState(() {
          _remaining = updated;
        });
      } else {
        timer.cancel();
        setState(() {
          _remaining = Duration.zero;
        });
        widget.onFinished?.call();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatDuration(Duration d) {
    if (d.isNegative || d.inSeconds <= 0) return 'Segera tersedia...';

    final days = d.inDays;
    final hours = d.inHours.remainder(24);
    final minutes = d.inMinutes.remainder(60);
    final seconds = d.inSeconds.remainder(60);

    if (days > 0) {
      return 'Buka dalam: ${days}h ${hours}j';
    } else if (hours > 0) {
      return 'Buka dalam: ${hours}j ${minutes}m';
    } else {
      return 'Buka dalam: ${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.targetTime == null) {
      return const Text(
        'Menghitung cooldown...',
        style: TextStyle(color: Colors.white, fontSize: 12),
      );
    }
    return Text(
      _formatDuration(_remaining),
      style: const TextStyle(
        color: Colors.white,
        fontSize: 12,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}
