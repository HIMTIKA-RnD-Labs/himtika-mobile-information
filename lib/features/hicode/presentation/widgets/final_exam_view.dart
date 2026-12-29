import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:himtika_mobile_information/core/helpers/image_optimizer.dart';
import 'package:himtika_mobile_information/core/theme/app_colors.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/bloc/quiz/quiz_bloc.dart';
import 'package:no_screenshot/no_screenshot.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'quiz_common_widgets.dart';
import 'quiz_dialogs.dart';

class FinalExamView extends StatefulWidget {
  final QuizState state;
  final String? categoryTitle;

  const FinalExamView({
    super.key,
    required this.state,
    this.categoryTitle,
  });

  @override
  State<FinalExamView> createState() => _FinalExamViewState();
}

class _FinalExamViewState extends State<FinalExamView>
    with WidgetsBindingObserver {
  Timer? _timer;
  Duration _timeRemaining = const Duration(minutes: 30);
  bool _isSubmitted = false;
  final NoScreenshot _noScreenshot = NoScreenshot.instance;

  @override
  void initState() {
    super.initState();
    _startTimer();
    _setupExamSecurity();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _releaseExamSecurity();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _setupExamSecurity() async {
    try {
      await WakelockPlus.enable();
      await _noScreenshot.screenshotOff();
    } catch (_) {}
  }

  Future<void> _releaseExamSecurity() async {
    try {
      await WakelockPlus.disable();
      await _noScreenshot.screenshotOn();
    } catch (_) {}
  }

  void _triggerAutoSubmit({bool allowPopIfEmpty = false}) {
    if (_isSubmitted || !mounted) return;
    if (allowPopIfEmpty && widget.state.selectedAnswers.isEmpty) {
      Navigator.of(context).pop();
      return;
    }
    setState(() => _isSubmitted = true);
    context.read<QuizBloc>().add(SubmitQuiz());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      if (!_isSubmitted && widget.state.selectedAnswers.isNotEmpty) {
        _triggerAutoSubmit();
      }
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) {
        _timer?.cancel();
        return;
      }
      if (_timeRemaining.inSeconds > 0) {
        setState(() {
          _timeRemaining -= const Duration(seconds: 1);
        });
      } else {
        _timer?.cancel();
        _triggerAutoSubmit(allowPopIfEmpty: true);
      }
    });
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<QuizBloc, QuizState>(
      listenWhen: (prev, curr) =>
          curr.status == QuizStatus.failure && _isSubmitted,
      listener: (context, state) {
        if (mounted && _isSubmitted) {
          setState(() => _isSubmitted = false);
        }
      },
      child: _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    if (_isSubmitted) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Sedang men-submit jawaban...'),
          ],
        ),
      );
    }

    final currentQuestion =
        widget.state.questions[widget.state.currentQuestionIndex];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;

        final bool? shouldExit = await showExitFinalExamDialog(context);
        if (shouldExit == true && mounted && !_isSubmitted) {
          _triggerAutoSubmit(allowPopIfEmpty: true);
        }
      },
      child: Column(
        children: [
          _buildFinalExamTopBar(context),
          const SizedBox(height: 16),
          _buildFinalExamProgressBar(widget.state),
          const SizedBox(height: 16),
          _buildTimer(),
          const SizedBox(height: 24),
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
                      final isSelected = widget.state.selectedAnswers[
                              widget.state.currentQuestionIndex] ==
                          option.id;
                      return QuizOptionTile(
                        optionKey: optionLetter,
                        optionText: option.optionText,
                        imageUrl: option.imageUrl,
                        isSelected: isSelected,
                        onTap: () {
                          context.read<QuizBloc>().add(AnswerSelected(
                                questionIndex:
                                    widget.state.currentQuestionIndex,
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
          QuizBottomNavBar(state: widget.state, isFinalExam: true),
        ],
      ),
    );
  }

  Widget _buildFinalExamTopBar(BuildContext context) {
    final title =
        (widget.categoryTitle != null && widget.categoryTitle!.trim().isNotEmpty)
            ? 'Ujian Akhir ${widget.categoryTitle}'
            : 'Ujian Akhir HiCode';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
      child: Row(
        children: [
          IconButton(
            onPressed: () async {
              final bool? shouldExit = await showExitFinalExamDialog(context);
              if (shouldExit == true && mounted && !_isSubmitted) {
                _triggerAutoSubmit(allowPopIfEmpty: true);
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
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.himfoBlue,
              ),
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildFinalExamProgressBar(QuizState state) {
    final double progress = state.questions.isEmpty
        ? 0
        : (state.currentQuestionIndex + 1) / state.questions.length;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Row(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 12,
                backgroundColor: Colors.grey.shade300,
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '${state.currentQuestionIndex + 1}/${state.questions.length}',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.blue,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimer() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.timer_outlined, size: 18, color: Colors.black54),
          const SizedBox(width: 8),
          Text(
            '${_formatDuration(_timeRemaining)} Waktu Tersisa',
            style: const TextStyle(color: Colors.black54),
          ),
        ],
      ),
    );
  }
}
