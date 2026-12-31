import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:himtika_mobile_information/core/injection_container.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/bloc/quiz/quiz_bloc.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/utils/hicode_ui_helpers.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/widgets/final_exam_view.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/widgets/quiz_common_widgets.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/widgets/quiz_dialogs.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/widgets/quiz_view.dart';

class QuizScreen extends StatelessWidget {
  final String quizId;
  final String? chapterTitle;
  final String userName;

  const QuizScreen({
    super.key,
    required this.quizId,
    this.chapterTitle,
    required this.userName,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<QuizBloc>()..add(FetchQuiz(quizId: quizId)),
      child: BlocListener<QuizBloc, QuizState>(
        listenWhen: (prev, curr) => prev.status != curr.status,
        listener: (listenerContext, state) {
          if (state.status == QuizStatus.submitted) {
            showQuizResultDialog(
              context: listenerContext,
              quizBloc: listenerContext.read<QuizBloc>(),
              state: state,
              currentQuizId: quizId,
              currentChapterTitle: chapterTitle,
              userName: userName,
            );
          } else if (state.status == QuizStatus.failure &&
              state.error != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (listenerContext.mounted) {
                ScaffoldMessenger.of(listenerContext)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text('Gagal submit: ${state.error}'),
                      backgroundColor: Colors.red,
                    ),
                  );
              }
            });
          }
        },
        child: Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: BlocBuilder<QuizBloc, QuizState>(
              builder: (context, state) {
                if (state.status == QuizStatus.loading ||
                    state.status == QuizStatus.initial) {
                  return const QuizLoadingView();
                }

                if (state.questions.isEmpty &&
                    state.status == QuizStatus.success) {
                  final label = state.quizId.startsWith('FINAL_')
                      ? 'latihan final'
                      : isOverallExamQuizId(state.quizId)
                          ? 'ujian akhir'
                          : 'kuis';
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Soal untuk $label ini belum tersedia.',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('Kembali'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (state.status == QuizStatus.success ||
                    state.status == QuizStatus.submitting) {
                  if (isOverallExamQuizId(state.quizId)) {
                    return FinalExamView(
                      state: state,
                      categoryTitle: chapterTitle,
                    );
                  }
                  return QuizView(
                    state: state,
                    quizId: state.quizId,
                    chapterTitle: chapterTitle,
                  );
                }

                if (state.status == QuizStatus.failure) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            state.error ?? 'Gagal memuat kuis.',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: () => context
                                .read<QuizBloc>()
                                .add(FetchQuiz(quizId: quizId)),
                            icon: const Icon(Icons.refresh_rounded, size: 18),
                            label: const Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      ),
    );
  }
}
