import 'package:flutter/material.dart';
import 'package:himtika_mobile_information/features/hicode/domain/entities/hicode_resume_data.dart';

class HomeHicodeCard extends StatelessWidget {
  final HiCodeResumeData? resumeData;
  final VoidCallback onStartLearning;
  final VoidCallback onContinueLearning;

  const HomeHicodeCard({
    super.key,
    required this.resumeData,
    required this.onStartLearning,
    required this.onContinueLearning,
  });

  bool get _hasProgress =>
      resumeData != null && resumeData!.chapterId.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final bool hasProgress = _hasProgress;
    final String title = hasProgress
        ? 'Lanjutkan Belajar di HiCode'
        : 'Mulai Belajar di HiCode';
    final String buttonLabel = hasProgress ? 'Lanjutkan' : 'Mulai Belajar';
    final VoidCallback action =
        hasProgress ? onContinueLearning : onStartLearning;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: const Color(0xFF42A5F5),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0175C8).withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            key: const Key('home_hicode_cta_card'),
            onTap: action,
            borderRadius: BorderRadius.circular(18),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _buildHiCodeBadge(),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF111827),
                          ),
                        ),
                        const SizedBox(height: 4),
                        _buildSubtitle(hasProgress),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          key: const Key('home_hicode_cta_button'),
                          onPressed: action,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0175C8),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            minimumSize: const Size(0, 34),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  buttonLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.chevron_right_rounded,
                                size: 18,
                                color: Colors.white,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSubtitle(bool hasProgress) {
    if (!hasProgress) {
      return const Text(
        'Siap upgrade skill? Temukan berbagai kelas menarik di sini.',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 12.5,
          color: Color(0xFF6B7280),
          height: 1.35,
        ),
      );
    }

    final data = resumeData!;
    final material = data.materialTitle?.trim() ?? '';
    final chapter = data.chapterTitle?.trim() ?? '';

    if (material.isNotEmpty && chapter.isNotEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            material,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: Color(0xFF4B5563),
              height: 1.35,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '$chapter (${data.slideLabel})',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF6B7280),
              height: 1.35,
            ),
          ),
        ],
      );
    }

    return Text(
      data.displaySubtitle,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        fontSize: 12.5,
        color: Color(0xFF6B7280),
        height: 1.35,
      ),
    );
  }

  Widget _buildHiCodeBadge() {
    return Image.asset(
      'src/features/home/icons/roket.png',
      width: 76,
      height: 76,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
    );
  }
}
