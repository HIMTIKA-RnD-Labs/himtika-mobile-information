import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:himtika_mobile_information/core/helpers/image_optimizer.dart';
import 'package:himtika_mobile_information/core/theme/app_colors.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/bloc/quiz/quiz_bloc.dart';
import 'quiz_dialogs.dart';

void showZoomableQuizImage(BuildContext context, String imageUrl) {
  final zoomableUrl =
      ImageOptimizer.getOptimizedUrl(imageUrl, width: 1200, quality: 90);

  showDialog(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.8),
    builder: (ctx) {
      return Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          alignment: Alignment.center,
          children: [
            InteractiveViewer(
              panEnabled: true,
              minScale: 1.0,
              maxScale: 4.0,
              child: Image.network(
                zoomableUrl,
                cacheWidth: 1400,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return const Center(
                    child: Icon(Icons.broken_image, color: Colors.grey, size: 50),
                  );
                },
              ),
            ),
            Positioned(
              top: 0,
              right: 0,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 30),
                onPressed: () => Navigator.of(ctx).pop(),
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.all(
                    Colors.black.withValues(alpha: 0.5),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

class QuizLoadingView extends StatelessWidget {
  const QuizLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) {
              return Container(
                width: 20,
                height: 80,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: Colors.blue,
                  borderRadius: BorderRadius.circular(4),
                ),
              );
            })
                .animate(
                  interval: 200.ms,
                  onPlay: (controller) => controller.repeat(),
                )
                .rotate(
                  begin: 0,
                  end: -0.2,
                  duration: 600.ms,
                  curve: Curves.easeOutBack,
                )
                .then(delay: 400.ms)
                .rotate(
                  begin: -0.2,
                  end: 0,
                  duration: 600.ms,
                  curve: Curves.easeIn,
                ),
          ),
          const SizedBox(height: 32),
          const Text(
            'Menyiapkan Kuis...',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

/// Menampilkan daftar nomor soal horizontal dengan garis bawah biru yang
/// mengikuti posisi soal yang sedang aktif.
class QuizProgressIndicator extends StatelessWidget {
  final int currentIndex;
  final int total;

  const QuizProgressIndicator({
    super.key,
    required this.currentIndex,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(total, (index) {
            final isActive = index == currentIndex;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 34,
                  height: 34,
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    color: isActive
                        ? const Color(0xFF1A82E2)
                        : const Color(0xFFD0D5DD),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 46,
                  height: 2.5,
                  decoration: BoxDecoration(
                    color: isActive
                        ? AppColors.himfoBlue
                        : const Color(0xFFE5E7EB),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}

/// Menampilkan satu opsi jawaban pilihan ganda berlabel huruf (A, B, C, ...)
/// beserta gambar opsional yang bisa diperbesar saat diketuk.
class QuizOptionTile extends StatelessWidget {
  final String optionKey;
  final String optionText;
  final String? imageUrl;
  final bool isSelected;
  final VoidCallback onTap;

  const QuizOptionTile({
    super.key,
    required this.optionKey,
    required this.optionText,
    this.imageUrl,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasImage = imageUrl != null && imageUrl!.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14.0),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 4.0),
          child: Row(
            crossAxisAlignment:
                hasImage ? CrossAxisAlignment.start : CrossAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                margin:
                    hasImage ? const EdgeInsets.only(top: 2) : EdgeInsets.zero,
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFF1A82E2)
                      : const Color(0xFFD0D5DD),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    optionKey,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (hasImage)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: GestureDetector(
                            onTap: () =>
                                showZoomableQuizImage(context, imageUrl!),
                            child: Image.network(
                              ImageOptimizer.getOptimizedUrl(
                                imageUrl,
                                width: 600,
                                quality: 75,
                              ),
                              cacheWidth: 600,
                              height: 100,
                              width: double.infinity,
                              fit: BoxFit.contain,
                              loadingBuilder: (context, child, progress) {
                                if (progress == null) return child;
                                return const SizedBox(
                                  height: 100,
                                  child: Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                );
                              },
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  height: 100,
                                  color: Colors.grey[200],
                                  child: const Center(
                                    child: Icon(Icons.broken_image),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    Text(
                      optionText,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.45,
                        fontWeight:
                            isSelected ? FontWeight.w500 : FontWeight.w400,
                        color: isSelected
                            ? const Color(0xFF1A82E2)
                            : const Color(0xFF374151),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bar navigasi bawah halaman kuis untuk berpindah antar-soal (`<` / `Lanjut`)
/// dan memicu dialog konfirmasi pengiriman jawaban pada soal terakhir.
class QuizBottomNavBar extends StatelessWidget {
  final QuizState state;
  final bool isFinalExam;

  const QuizBottomNavBar({
    super.key,
    required this.state,
    this.isFinalExam = false,
  });

  @override
  Widget build(BuildContext context) {
    final isFirstQuestion = state.currentQuestionIndex == 0;
    final isLastQuestion =
        state.currentQuestionIndex == state.questions.length - 1;
    final isSubmitting = state.status == QuizStatus.submitting;

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
      child: Row(
        children: [
          Material(
            color: isFirstQuestion
                ? const Color(0xFFD9D9D9)
                : const Color(0xFFE3F0FC),
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: isFirstQuestion || isSubmitting
                  ? null
                  : () => context.read<QuizBloc>().add(PreviousQuestion()),
              child: SizedBox(
                width: 52,
                height: 52,
                child: Icon(
                  Icons.chevron_left_rounded,
                  size: 30,
                  color: isFirstQuestion
                      ? const Color(0xFF6B7280)
                      : AppColors.himfoBlue,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: isSubmitting
                    ? null
                    : () async {
                        if (!isLastQuestion) {
                          context.read<QuizBloc>().add(NextQuestion());
                        } else {
                          final bool? shouldSubmit =
                              await showSubmitQuizConfirmationDialog(context);
                          if (shouldSubmit == true && context.mounted) {
                            context.read<QuizBloc>().add(SubmitQuiz());
                          }
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.himfoBlue,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
                child: isSubmitting
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : !isLastQuestion
                        ? const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Lanjut',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(width: 8),
                              Icon(
                                Icons.arrow_forward,
                                size: 20,
                                color: Colors.white,
                              ),
                            ],
                          )
                        : const Text(
                            'Kirim Jawaban',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
