import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/hicode_question.dart';
import '../../../domain/entities/quiz_result.dart';
import '../../../domain/usecases/get_questions.dart';
import '../../../domain/usecases/submit_quiz_answers.dart';
import '../../utils/hicode_ui_helpers.dart';

part 'quiz_event.dart';
part 'quiz_state.dart';

class QuizBloc extends Bloc<QuizEvent, QuizState> {
  final GetQuestions _getQuestions;
  final SubmitQuizAnswers _submitQuizAnswers;

  QuizBloc({required GetQuestions getQuestions, required SubmitQuizAnswers submitQuizAnswers})
      : _getQuestions = getQuestions,
        _submitQuizAnswers = submitQuizAnswers,
        super(const QuizState()) {
    on<FetchQuiz>(_onFetchQuiz);
    on<AnswerSelected>(_onAnswerSelected);
    on<NextQuestion>(_onNextQuestion);
    on<PreviousQuestion>(_onPreviousQuestion);
    on<SubmitQuiz>(_onSubmitQuiz);
  }

  Future<void> _onFetchQuiz(FetchQuiz event, Emitter<QuizState> emit) async {
    emit(state.copyWith(status: QuizStatus.loading, clearError: true));
    try {
      String questionType;
      String relatedId; // Tipe tetap String, tapi isinya UUID

      if (event.quizId.startsWith('FINAL_')) {
        questionType = 'FINAL_PRACTICE';
        // Ekstrak UUID setelah "FINAL_"
        relatedId = event.quizId.substring(6); // Ambil string setelah "FINAL_"
        // Validasi sederhana apakah itu UUID (opsional tapi bagus)
        if (relatedId.length != 36) { // Panjang UUID
           throw Exception('Format quizId untuk Latihan Final tidak valid.');
        }
      } else if (isOverallExamQuizId(event.quizId)) {
        questionType = 'OVERALL_EXAM';
        relatedId = extractOverallExamCategoryId(event.quizId) ??
            kLegacyOverallExamUuid;
        if (relatedId.length != 36) {
          throw Exception('Format quizId untuk Ujian Akhir tidak valid.');
        }
      } else {
        // Asumsi ini adalah UUID chapter untuk tipe QUIZ
        questionType = 'QUIZ';
        relatedId = event.quizId;
         // Validasi sederhana apakah itu UUID (opsional tapi bagus)
        if (relatedId.length != 36) { // Panjang UUID
           throw Exception('Format quizId untuk Kuis Chapter tidak valid (bukan UUID).');
        }
      }

      // Panggil use case dengan relatedId (yang sekarang seharusnya UUID) dan questionType
      final questions = await _getQuestions(relatedId, questionType);
      if (isClosed) return;

      // --- Periksa apakah soal kosong SETELAH fetch ---
      if (questions.isEmpty) {
         emit(state.copyWith(
           status: QuizStatus.success, // Tetap success, tapi list kosong
           quizId: event.quizId,
           questions: [], // Kirim list kosong
           currentQuestionIndex: 0,
           selectedAnswers: {},
           quizStartTime: DateTime.now(), // Tetap set start time
           clearError: true,
         ));
         // Tidak perlu throw error, biarkan UI menampilkan pesan "soal belum tersedia"
      } else {
         // --- Jika soal ADA, lanjutkan seperti biasa ---
         emit(state.copyWith(
           status: QuizStatus.success,
           quizId: event.quizId,
           questions: questions,
           currentQuestionIndex: 0,
           selectedAnswers: {},
           quizStartTime: DateTime.now(),
           clearError: true,
         ));
      }

    } catch (e, stackTrace) { // <-- UBAH
      if (isClosed) return;
      // 1. Log Licik
      Sentry.captureException(e, stackTrace: stackTrace);
      // 2. Pesan Profesional
      String message = "Gagal memuat soal kuis.";
      if (e.toString().toLowerCase().contains('socket')) {
        message = "Koneksi gagal. Periksa internet Anda.";
      } else if (e.toString().contains('Exception:')) {
         message = e.toString().replaceFirst('Exception: ', '');
      }
      emit(state.copyWith(status: QuizStatus.failure, error: message));
    }
  }

  void _onAnswerSelected(AnswerSelected event, Emitter<QuizState> emit) {
    if (state.status != QuizStatus.success) return;
    if (event.questionIndex < 0 ||
        event.questionIndex >= state.questions.length) {
      return;
    }
    final newAnswers = Map<int, String>.from(state.selectedAnswers);
    newAnswers[event.questionIndex] = event.answerKey;
    emit(state.copyWith(selectedAnswers: newAnswers));
  }
  
  void _onNextQuestion(NextQuestion event, Emitter<QuizState> emit) {
    if (state.status != QuizStatus.success) return;
    if (state.currentQuestionIndex < state.questions.length - 1) {
      emit(state.copyWith(currentQuestionIndex: state.currentQuestionIndex + 1));
    }
  }

  void _onPreviousQuestion(PreviousQuestion event, Emitter<QuizState> emit) {
    if (state.status != QuizStatus.success) return;
    if (state.currentQuestionIndex > 0) {
      emit(state.copyWith(currentQuestionIndex: state.currentQuestionIndex - 1));
    }
  }

  Future<void> _onSubmitQuiz(SubmitQuiz event, Emitter<QuizState> emit) async {
    if (state.status == QuizStatus.submitting ||
        state.status == QuizStatus.submitted) {
      return;
    }

    emit(state.copyWith(status: QuizStatus.submitting, clearError: true));
    try {
       final Map<String, String> answersToSubmit = {};
        state.selectedAnswers.forEach((questionIndex, optionId) {
          if (questionIndex >= 0 && questionIndex < state.questions.length) {
            final questionId = state.questions[questionIndex].id;
            answersToSubmit[questionId] = optionId;
          }
        });

        // Validasi "Tidak ada jawaban" dari use case
        if (answersToSubmit.isEmpty) {
          throw Exception('Tidak ada jawaban yang dipilih.');
        }

        final endTime = DateTime.now();
        final timeTakenDuration = state.quizStartTime != null ? endTime.difference(state.quizStartTime!) : Duration.zero;
        int? timeTakenSeconds;

        if (isOverallExamQuizId(state.quizId)) {
          timeTakenSeconds =
              timeTakenDuration.inSeconds <= 0 ? 1 : timeTakenDuration.inSeconds;
        }

        final result = await _submitQuizAnswers(
          answersToSubmit,
          timeTakenSeconds: timeTakenSeconds,
        );
        if (isClosed) return;

      emit(state.copyWith(
        status: QuizStatus.submitted,
        result: result,
        timeTaken: timeTakenDuration,
      ));
    } catch (e, stackTrace) { // <-- UBAH
      // 1. Log Licik
      // JANGAN log error validasi yang disengaja (dari RPC atau use case)
      final errorMessage = e.toString().replaceFirst('Exception: ', '').replaceFirst('PostgrestException', '');
      if (!errorMessage.contains('Tidak ada jawaban') && !errorMessage.contains('Anda harus menjawab')) {
         Sentry.captureException(e, stackTrace: stackTrace);
      }
      
      // 2. Pesan Profesional
      String message = "Gagal mengirim jawaban.";
      if (e.toString().toLowerCase().contains('socket')) {
        message = "Koneksi gagal. Periksa internet Anda.";
      } else if (errorMessage.contains('Tidak ada jawaban') || errorMessage.contains('Anda harus menjawab')) {
         message = errorMessage; // Tampilkan error validasi ini ke user
      }
      
      if (isClosed) return;
      emit(state.copyWith(status: QuizStatus.failure, error: message));
      // Kembalikan ke success agar user tidak stuck di loading
      emit(state.copyWith(status: QuizStatus.success));
    }
  }
}