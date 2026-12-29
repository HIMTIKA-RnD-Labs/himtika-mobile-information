import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:himtika_mobile_information/core/helpers/image_optimizer.dart';
import 'package:himtika_mobile_information/core/theme/app_colors.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/bloc/quiz/quiz_bloc.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/utils/hicode_ui_helpers.dart';
import 'quiz_common_widgets.dart';
import 'quiz_dialogs.dart';

class QuizView extends StatelessWidget {
  final QuizState state;
  final String quizId;
  final String? chapterTitle;

  const QuizView({
    super.key,
    required this.state,
    required this.quizId,
    this.chapterTitle,
  });

  @override
  Widget build(BuildContext context) {
    final currentQuestion = state.questions[state.currentQuestionIndex];

    return Column(
      children: [
        _buildTopBar(context, quizId, chapterTitle),
        const SizedBox(height: 24),
        QuizProgressIndicator(
          currentIndex: state.currentQuestionIndex,
          total: state.questions.length,
        ),
        const SizedBox(height: 32),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (currentQuestion.imageUrl != null &&
                      currentQuestion.imageUrl!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: Center(
                        child: GestureDetector(
                          onTap: () => showZoomableQuizImage(
                            context,
                            currentQuestion.imageUrl!,
                          ),
                          child: Image.network(
                            ImageOptimizer.getOptimizedUrl(
                              currentQuestion.imageUrl,
                            ),
                            cacheWidth: 900,
                            height: MediaQuery.of(context).size.height * 0.25,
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
                              return const SizedBox(
                                height: 100,
                                child: Center(
                                  child: Icon(
                                    Icons.broken_image,
                                    color: Colors.grey,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  Text(
                    currentQuestion.questionText,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ...currentQuestion.options.asMap().entries.map((entry) {
                    final optIndex = entry.key;
                    final option = entry.value;
                    final optionLetter = String.fromCharCode(65 + optIndex);
                    final isSelected =
                        state.selectedAnswers[state.currentQuestionIndex] ==
                            option.id;
                    return QuizOptionTile(
                      optionKey: optionLetter,
                      optionText: option.optionText,
                      imageUrl: option.imageUrl,
                      isSelected: isSelected,
                      onTap: () {
                        context.read<QuizBloc>().add(AnswerSelected(
                              questionIndex: state.currentQuestionIndex,
                              answerKey: option.id,
                            ));
                      },
                    );
                  }),
                ],
              ),
            ),
          ),
        ),
        QuizBottomNavBar(state: state),
      ],
    );
  }

  Widget _buildTopBar(
    BuildContext context,
    String quizId,
    String? chapterTitle,
  ) {
    String title = 'Kuis';
    if (chapterTitle != null &&
        !isOverallExamQuizId(quizId) &&
        !quizId.startsWith('FINAL_')) {
      title = 'Kuis: $chapterTitle';
    } else if (chapterTitle != null && quizId.startsWith('FINAL_')) {
      title = chapterTitle;
    } else if (isOverallExamQuizId(quizId)) {
      title = (chapterTitle != null && chapterTitle.isNotEmpty)
          ? 'Ujian Akhir $chapterTitle'
          : 'Ujian Akhir HiCode';
    }

    return Container(
      color: const Color(0xFFDBF7FF),
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
      child: Row(
        children: [
          IconButton(
            onPressed: () async {
              final bool? shouldExit = await showExitQuizDialog(context, quizId);
              if (shouldExit == true && context.mounted) {
                Navigator.of(context).pop();
              }
            },
            icon: Image.asset(
              'src/features/hicode/icon/kembali.png',
              width: 32,
              height: 32,
              color: AppColors.himfoBlue,
            ),
          ),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.himfoBlue,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }
}
