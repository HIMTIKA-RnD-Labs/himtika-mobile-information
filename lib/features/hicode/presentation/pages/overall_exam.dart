import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/bloc/overall_exam/overall_exam_bloc.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/pages/quiz_screen.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/utils/hicode_ui_helpers.dart';

class OverallExamScreen extends StatefulWidget {
  final String userName;
  final String? categoryId;
  final String? categoryName;
  final List<String> materialTitles;
  final int examQuestionCount;

  const OverallExamScreen({
    super.key,
    required this.userName,
    this.categoryId,
    this.categoryName,
    this.materialTitles = const [],
    this.examQuestionCount = 30,
  });

  @override
  State<OverallExamScreen> createState() => _OverallExamScreenState();
}

class _OverallExamScreenState extends State<OverallExamScreen> {
  bool _didStartExam = false;

  int get _displayQuestionCount =>
      (widget.examQuestionCount > 0 && widget.examQuestionCount < 30)
          ? widget.examQuestionCount
          : 30;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        Navigator.of(context).pop(_didStartExam);
      },
      child: BlocProvider(
        create: (context) => OverallExamBloc()
          ..add(FetchDetails(categoryName: widget.categoryName)),
        child: Scaffold(
          backgroundColor: const Color(0xFFF5F5F5),
          body: SafeArea(
            top: false,
            child: BlocBuilder<OverallExamBloc, OverallExamState>(
              builder: (context, state) {
                if (state.status == OverallExamStatus.loading ||
                    state.title == null) {
                  return const Center(child: CircularProgressIndicator());
                }

                final String scopeText = widget.materialTitles.isNotEmpty
                    ? 'Ujian ini mencakup seluruh materi bidang ${widget.categoryName ?? 'ini'}: ${widget.materialTitles.join(', ')}.'
                    : 'Ujian ini mencakup seluruh materi pada bidang ${widget.categoryName ?? 'HiCode'}.';

              return Column(
                children: [
                  _buildBlueHeader(context, state),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 80),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionTitle('Tentang Ujian Ini:'),
                          const SizedBox(height: 16),
                          _buildInfoRow(
                            Icons.timer_outlined,
                            'Waktu pengerjaan 30 menit',
                          ),
                          _buildInfoRow(
                            Icons.article_outlined,
                            '$_displayQuestionCount Soal Pilihan Ganda',
                          ),
                          _buildInfoRow(
                            Icons.workspace_premium_outlined,
                            'Minimal 15 jawaban benar untuk lulus',
                          ),
                          const SizedBox(height: 24),
                          _buildSectionTitle('Petunjuk:'),
                          const SizedBox(height: 16),
                          _buildBulletPoint(scopeText),
                          _buildBulletPoint(
                            'Ujian akhir bidang ini dapat diambil kembali setelah periode cooldown mingguan.',
                          ),
                          _buildBulletPoint(
                            'Pastikan koneksi internet stabil selama mengerjakan.',
                          ),
                          _buildBulletPoint(
                            'Dilarang membuka tab atau aplikasi lain selama ujian berlangsung.',
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        bottomNavigationBar: _buildBottomButton(context),
      ),
      ),
    );
  }

  Widget _buildBlueHeader(BuildContext context, OverallExamState state) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Color(0xFF0175C8),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
        image: DecorationImage(
          image: AssetImage('src/features/hicode/images/pattern_card.png'),
          fit: BoxFit.cover,
          opacity: 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: MediaQuery.of(context).padding.top),
          _buildTopIconBar(context),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),
                Text(
                  state.title!,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.85,
                  child: Text(
                    state.description!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopIconBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).pop(_didStartExam),
            icon: Image.asset(
              'src/features/hicode/materi/kembali.png',
              width: 32,
              height: 32,
              color: Colors.white,
            ),
          ),
          const Expanded(
            child: Text(
              'Ujian Akhir',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.blue, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBulletPoint(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 6.0, right: 12.0),
            child: Text(
              '•',
              style: TextStyle(
                color: Colors.grey.shade700,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade700,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: ElevatedButton(
        onPressed: () async {
          final bool? shouldStart = await _showStartConfirmationDialog(context);
          if (shouldStart == true && context.mounted) {
            _didStartExam = true;
            final targetQuizId =
                (widget.categoryId != null && widget.categoryId!.isNotEmpty)
                    ? buildOverallExamQuizId(widget.categoryId!)
                    : kLegacyOverallExamUuid;
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => QuizScreen(
                  quizId: targetQuizId,
                  chapterTitle: widget.categoryName,
                  userName: widget.userName,
                ),
              ),
            );
          }
        },
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          backgroundColor: const Color(0xFF0175C8),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Kerjakan Sekarang',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(width: 8),
            Icon(Icons.arrow_forward, color: Colors.white),
          ],
        ),
      ),
    );
  }

  Future<bool?> _showStartConfirmationDialog(BuildContext context) {
    final trackLabel =
        (widget.categoryName != null && widget.categoryName!.isNotEmpty)
            ? 'bidang ${widget.categoryName}'
            : 'semua materi';
    return showDialog<bool>(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.0),
          ),
          backgroundColor: const Color(0xFFF5F9FF),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Siap Memulai Ujian?',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Ujian berdurasi 30 menit dengan $_displayQuestionCount soal dari $trackLabel. Waktu langsung berjalan saat kamu mulai.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 15,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop(true);
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      backgroundColor: const Color(0xFF0175C8),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: const Text('Mulai Kerjakan'),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop(false);
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      backgroundColor: Colors.grey.shade200,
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
}
