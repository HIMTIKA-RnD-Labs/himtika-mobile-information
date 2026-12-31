import 'package:flutter/material.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/bloc/quiz/quiz_bloc.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/pages/score_screen.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/utils/hicode_ui_helpers.dart';

void showQuizResultDialog({
  required BuildContext context,
  required QuizBloc quizBloc,
  required QuizState state,
  required String currentQuizId,
  required String? currentChapterTitle,
  required String userName,
}) {
  final result = state.result;
  if (result == null) return;

  final int correctAnswers = result.correctCount;
  final int totalQuestions = result.totalQuestions;
  final String quizId = currentQuizId;
  final String? displayTitle = currentChapterTitle;

  bool isPassed = false;
  String title = '';
  String subtitle = '';
  List<Widget> buttons = [];

  if (quizId.startsWith('FINAL_')) {
    final materialNameForDisplay = displayTitle ?? quizId;
    isPassed = totalQuestions > 0 && (correctAnswers / totalQuestions) >= 0.6;

    if (isPassed) {
      title = 'Latihan Final Selesai!';
      subtitle =
          'Hebat! Kamu lulus latihan final untuk "$materialNameForDisplay".';
      buttons = [
        _buildDialogButton(
          text: 'Kembali ke Chapter',
          isPrimary: true,
          onPressed: () {
            Navigator.of(context).pop();
            Navigator.of(context)
              ..pop()
              ..pop(true);
          },
        ),
      ];
    } else {
      title = 'Latihan Final Belum Tuntas';
      subtitle =
          'Kamu menjawab benar $correctAnswers dari $totalQuestions soal ($materialNameForDisplay). Minimal 60% benar diperlukan...';
      buttons = [
        _buildDialogButton(
          text: 'Kembali ke Detail Latihan',
          isPrimary: false,
          onPressed: () {
            Navigator.of(context).pop();
            Navigator.of(context).pop();
          },
        ),
        const SizedBox(height: 8),
        _buildDialogButton(
          text: 'Ulangi Latihan Final',
          isPrimary: true,
          onPressed: () {
            Navigator.of(context).pop();
            quizBloc.add(FetchQuiz(quizId: quizId));
          },
        ),
      ];
    }
  } else if (isOverallExamQuizId(quizId)) {
    isPassed = correctAnswers >= 15;
    title = 'Ujian Akhir Selesai!';
    subtitle =
        'Kamu menjawab benar $correctAnswers dari $totalQuestions soal. Skor akhirmu adalah ${result.score} poin...';
    if (!isPassed) {
      subtitle +=
          '\n\nSayangnya, kamu belum memenuhi syarat kelulusan (minimal 15 benar)...';
    }

    buttons = [
      _buildDialogButton(
        text: 'Lihat Detail Skor',
        isPrimary: true,
        onPressed: () {
          Navigator.of(context).pop();
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => ScoreScreen(
                score: result.score,
                correctAnswers: correctAnswers,
                totalQuestions: totalQuestions,
                timeTaken: state.timeTaken ?? Duration.zero,
                userName: userName,
                categoryId: extractOverallExamCategoryId(quizId),
                categoryName: displayTitle,
              ),
            ),
          );
        },
      ),
    ];
  } else {
    final chapterNameForDisplay = displayTitle ?? 'Chapter';
    isPassed = (correctAnswers == totalQuestions && totalQuestions > 0);
    if (isPassed) {
      title = 'Kuis $chapterNameForDisplay Selesai!';
      subtitle = 'Kamu menjawab semua soal dengan benar...';
      buttons = [
        _buildDialogButton(
          text: 'Lanjut Belajar',
          isPrimary: true,
          onPressed: () {
            Navigator.of(context).pop();
            Navigator.of(context).pop(true);
          },
        ),
      ];
    } else {
      title = 'Kuis $chapterNameForDisplay Belum Tuntas';
      subtitle =
          'Kamu menjawab benar $correctAnswers dari $totalQuestions soal...';
      buttons = [
        _buildDialogButton(
          text: 'Pelajari Ulang',
          isPrimary: true,
          onPressed: () {
            Navigator.of(context).pop();
            Navigator.of(context).pop(false);
          },
        ),
      ];
    }
  }

  final imagePath = isPassed
      ? 'src/features/hicode/images/success.png'
      : 'src/features/hicode/images/failed.png';

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) {
      return Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(imagePath, height: 100),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: Colors.black54),
              ),
              const SizedBox(height: 24),
              ...buttons,
            ],
          ),
        ),
      );
    },
  );
}

Widget _buildDialogButton({
  required String text,
  required bool isPrimary,
  required VoidCallback onPressed,
}) {
  return SizedBox(
    width: double.infinity,
    child: ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 12),
        backgroundColor: isPrimary ? Colors.blue : Colors.grey.shade200,
        foregroundColor: isPrimary ? Colors.white : Colors.black54,
        elevation: isPrimary ? 2 : 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),
      child: Text(text),
    ),
  );
}

Future<bool?> showExitQuizDialog(BuildContext context, String quizId) {
  String title = 'Yakin Ingin Keluar?';
  String subtitle =
      'Anda sedang mengerjakan kuis. Keluar sekarang akan mengulang dari awal. Yakin ingin keluar?';
  String primaryButtonText = 'Keluar';
  const String secondaryButtonText = 'Tetap di halaman';

  if (quizId.startsWith('FINAL_')) {
    subtitle =
        'Anda sedang mengerjakan Latihan Soal Final. Keluar sekarang akan mengulang seluruh soal. Yakin ingin keluar?';
    primaryButtonText = 'Keluar Latihan';
  } else if (isOverallExamQuizId(quizId)) {
    subtitle =
        'Anda sedang mengerjakan Ujian Akhir. Keluar sekarang akan mengulang seluruh soal-soal. Yakin ingin keluar?';
    primaryButtonText = 'Keluar Ujian';
  } else {
    title = 'Keluar dari Kuis';
    subtitle =
        'Kamu sedang mengerjakan kuis chapter ini. Jika keluar sekarang, akan diulang dari awal. Yakin ingin keluar?';
    primaryButtonText = 'Keluar Kuis';
  }

  return showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
        backgroundColor: const Color(0xFFF5F9FF),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset('src/features/hicode/icon/sirine.png', height: 80),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: Colors.black54),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: Text(primaryButtonText),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    backgroundColor: const Color(0xFFE0E0E0),
                    foregroundColor: Colors.black54,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text(secondaryButtonText),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

Future<bool?> showSubmitQuizConfirmationDialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
        backgroundColor: const Color(0xFFF5F9FF),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Kirim Jawaban',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              const Text(
                'Kamu yakin ingin mengirim jawaban kuis ini sekarang? Jawaban yang sudah dikirim tidak bisa diubah kembali.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.black54),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text('Submit Kuis'),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    backgroundColor: const Color(0xFFE0E0E0),
                    foregroundColor: Colors.black54,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text('Kembali'),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

Future<bool?> showExitFinalExamDialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      return Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
        backgroundColor: const Color(0xFFF5F9FF),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset('src/features/hicode/icon/sirine.png', height: 80),
              const SizedBox(height: 16),
              const Text(
                'Keluar dari Ujian?',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              const Text(
                'Keluar dari halaman ini akan otomatis menyelesaikan ujian dan men-submit jawaban Anda. Aksi ini tidak bisa dibatalkan.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.black54),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text('Keluar & Submit'),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    backgroundColor: const Color(0xFFE0E0E0),
                    foregroundColor: Colors.black54,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text('Batal'),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
