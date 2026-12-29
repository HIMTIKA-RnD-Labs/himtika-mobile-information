import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:himtika_mobile_information/core/blocs/connectivity_bloc.dart';
import 'package:himtika_mobile_information/core/injection_container.dart';
import 'package:himtika_mobile_information/features/auth/domain/entities/user.dart';
import 'package:himtika_mobile_information/features/auth/domain/repositories/auth_repository.dart';
import 'package:himtika_mobile_information/features/auth/domain/usecases/get_current_user.dart';
import 'package:himtika_mobile_information/features/hicode/data/models/leaderboard_entry_model.dart';
import 'package:himtika_mobile_information/features/hicode/domain/entities/hicode_category.dart';
import 'package:himtika_mobile_information/features/hicode/domain/entities/hicode_category_detail.dart';
import 'package:himtika_mobile_information/features/hicode/domain/entities/hicode_chapter.dart';
import 'package:himtika_mobile_information/features/hicode/domain/entities/hicode_chapter_content.dart';
import 'package:himtika_mobile_information/features/hicode/domain/entities/hicode_material.dart';
import 'package:himtika_mobile_information/features/hicode/domain/entities/hicode_option.dart';
import 'package:himtika_mobile_information/features/hicode/domain/entities/hicode_question.dart';
import 'package:himtika_mobile_information/features/hicode/domain/entities/leaderboard_entry.dart';
import 'package:himtika_mobile_information/features/hicode/domain/entities/quiz_result.dart';
import 'package:himtika_mobile_information/features/hicode/domain/repositories/hicode_repository.dart';
import 'package:himtika_mobile_information/features/hicode/domain/usecases/get_category_detail_data.dart';
import 'package:himtika_mobile_information/features/hicode/domain/usecases/get_chapter_content.dart';
import 'package:himtika_mobile_information/features/hicode/domain/usecases/get_chapter_list_data.dart';
import 'package:himtika_mobile_information/features/hicode/domain/usecases/get_leaderboard.dart';
import 'package:himtika_mobile_information/features/hicode/domain/usecases/get_main_screen_data.dart';
import 'package:himtika_mobile_information/features/hicode/domain/usecases/get_questions.dart';
import 'package:himtika_mobile_information/features/hicode/domain/usecases/submit_quiz_answers.dart';
import 'package:himtika_mobile_information/features/hicode/domain/usecases/update_scroll_position.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/bloc/category_detail/category_detail_bloc.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/bloc/chapter_detail/chapter_detail_bloc.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/bloc/leaderboard/leaderboard_bloc.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/bloc/main_screen/main_screen_bloc.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/bloc/quiz/quiz_bloc.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/bloc/sub_chapter_detail/sub_chapter_detail_bloc.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/pages/chapter_detail.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/pages/leaderboard_screen.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/pages/quiz_screen.dart';
import 'package:himtika_mobile_information/features/hicode/presentation/pages/sub_chapter_detail.dart';

class _FakeAuthRepo implements AuthRepository {
  User? user;
  bool shouldFail = false;

  @override
  Future<User?> getCurrentUser() async {
    if (shouldFail) throw Exception('socket error');
    return user;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _FakeHiCodeRepo implements HiCodeRepository {
  List<HiCodeQuestion> questions = [];
  QuizResult submitResult = const QuizResult(
    correctCount: 0,
    totalQuestions: 1,
    score: 0,
  );
  List<HiCodeChapter> chapters = [];
  List<LeaderboardEntry> leaderboard = [];

  int getQuestionsCalls = 0;
  bool failSubmit = false;
  bool failChapters = false;
  bool failLeaderboard = false;

  @override
  Future<(List<HiCodeCategory>, List<HiCodeMaterial>, bool, bool, DateTime?)>
      getMainScreenData() async {
    return (const <HiCodeCategory>[], const <HiCodeMaterial>[], false, false, null);
  }

  @override
  Future<HiCodeCategoryDetail> getCategoryDetailData(String categoryId) async {
    return HiCodeCategoryDetail(id: categoryId, name: 'Web Development');
  }

  @override
  Future<(String, String, String, List<HiCodeChapter>, String, int)>
      getChapterListData(String materialId) async {
    if (failChapters) throw Exception('socket offline');
    return ('HTML Dasar', 'Belajar HTML', '', chapters, 'locked', 10);
  }

  @override
  Future<HiCodeChapterContent> getChapterContent(
    String chapterId,
    String userId,
  ) async {
    return const HiCodeChapterContent(
      title: 'Pengenalan HTML',
      readTime: '5 Menit',
      quizCount: '2 Soal',
      contentBlocks: [
        {'insert': 'Halo dunia HTML\n'}
      ],
      lastScrollPosition: 0,
      isQuizUnlocked: false,
      isQuizless: false,
    );
  }

  @override
  Future<List<HiCodeQuestion>> getQuestions(
    String relatedId,
    String questionType,
  ) async {
    getQuestionsCalls++;
    return questions;
  }

  @override
  Future<QuizResult> submitAnswers(
    Map<String, String> answers, {
    int? timeTakenSeconds,
  }) async {
    if (failSubmit) throw Exception('socket timeout');
    return submitResult;
  }

  @override
  Future<void> updateScrollPosition(
    String chapterId,
    double position,
    bool hasReachedBottom,
  ) async {}

  @override
  Future<List<LeaderboardEntry>> getLeaderboard(
    String filter, {
    String? categoryId,
  }) async {
    if (failLeaderboard) throw Exception('socket offline');
    return leaderboard;
  }
}

void main() {
  const sampleUuid = '11111111-1111-1111-1111-111111111111';
  const sampleQuestion = HiCodeQuestion(
    id: 'q-1',
    questionText: 'Tag HTML untuk paragraf adalah?',
    options: [
      HiCodeOption(id: 'opt-a', optionText: '<p>'),
      HiCodeOption(id: 'opt-b', optionText: '<div>'),
    ],
  );

  group('LeaderboardEntryModel null-safety & BLoC Completer refresh', () {
    test('handles null fields and invalid date cleanly', () {
      final entry = LeaderboardEntryModel.fromMap({
        'rank': null,
        'user_id': null,
        'username': null,
        'full_name': null,
        'highest_score': null,
        'last_exam_timestamp': 'not-a-date',
      });
      expect(entry.rank, 0);
      expect(entry.userId, '');
      expect(entry.username, 'Pengguna');
      expect(entry.highestScore, 0);
      expect(entry.lastExamTimestamp, isNull);
    });

    test('completes RefreshIndicator Completers across HiCode BLoCs', () async {
      final repo = _FakeHiCodeRepo();
      final conn = ConnectivityBloc();

      final mainBloc = HicodeBloc(
        getMainScreenData: GetMainScreenData(repo),
        connectivityBloc: conn,
      );
      final c1 = Completer<void>();
      mainBloc.add(HicodeDataFetched(completer: c1));
      await c1.future;

      final catBloc = CategoryDetailBloc(
        getCategoryDetailData: GetCategoryDetailData(repo),
        connectivityBloc: conn,
      );
      catBloc.add(const FetchCategoryDetail(categoryId: sampleUuid));
      await catBloc.stream
          .firstWhere((s) => s.status == CategoryDetailStatus.success);
      final c2 = Completer<void>();
      catBloc.add(RefreshCategoryDetail(completer: c2));
      await c2.future;

      final lbBloc = LeaderboardBloc(
        getLeaderboard: GetLeaderboard(repo),
        connectivityBloc: conn,
      );
      final c3 = Completer<void>();
      lbBloc.add(RefreshLeaderboard(completer: c3));
      await c3.future;

      await mainBloc.close();
      await catBloc.close();
      await lbBloc.close();
      await conn.close();
    });
  });

  group('HiCode critical bug fixes (widget tests)', () {
    late _FakeHiCodeRepo repo;
    late _FakeAuthRepo authRepo;
    late ConnectivityBloc connBloc;

    setUp(() async {
      await sl.reset();
      repo = _FakeHiCodeRepo();
      authRepo = _FakeAuthRepo()
        ..user = User(
          id: 'u-1',
          authId: 'a-1',
          fullName: 'Fajar',
          username: 'fajar',
          email: 'fajar@example.com',
          isEmailVerified: true,
          isFromUnsika: true,
          createdAt: DateTime(2026, 1, 1),
        );
      connBloc = ConnectivityBloc();
      connBloc.add(const ConnectivityChanged(ConnectivityResult.wifi));

      sl.registerFactory(() => GetCurrentUser(authRepo));
      sl.registerFactory(() => UpdateScrollPosition(repo));
      sl.registerFactory(() => QuizBloc(
            getQuestions: GetQuestions(repo),
            submitQuizAnswers: SubmitQuizAnswers(repo),
          ));
      sl.registerFactory(() => MaterialDetailBloc(
            getChapterListData: GetChapterListData(repo),
          ));
      sl.registerFactory(() => SubChapterDetailBloc(
            getChapterContent: GetChapterContent(repo),
          ));
      sl.registerFactory(() => LeaderboardBloc(
            getLeaderboard: GetLeaderboard(repo),
            connectivityBloc: connBloc,
          ));
    });

    tearDown(() async {
      await connBloc.close();
      await sl.reset();
    });

    testWidgets(
        'QuizScreen: "Ulangi Latihan Final" reloads quiz without ProviderNotFoundException',
        (tester) async {
      repo.questions = [sampleQuestion];
      repo.submitResult = const QuizResult(
        correctCount: 0,
        totalQuestions: 1,
        score: 0,
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: QuizScreen(
            quizId: 'FINAL_$sampleUuid',
            chapterTitle: 'Latihan Final: HTML',
            userName: 'fajar',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(repo.getQuestionsCalls, 1);

      // Select wrong option and submit
      await tester.tap(find.text('<div>'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kirim Jawaban'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Submit Kuis'));
      await tester.pumpAndSettle();

      // Result dialog shows "Ulangi Latihan Final"
      expect(find.text('Ulangi Latihan Final'), findsOneWidget);
      await tester.tap(find.text('Ulangi Latihan Final'));
      await tester.pumpAndSettle();

      // Must refetch without throwing ProviderNotFoundException!
      expect(repo.getQuestionsCalls, 2);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'FinalExamView: shows dynamic category title and recovers cleanly if submit fails (no infinite spinner)',
        (tester) async {
      repo.questions = [sampleQuestion];
      repo.failSubmit = true;

      await tester.pumpWidget(
        const MaterialApp(
          home: QuizScreen(
            quizId: 'OVERALL_$sampleUuid',
            chapterTitle: 'Web Development',
            userName: 'fajar',
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Dynamic category title instead of hardcoded 'Ujian Akhir HiCode'
      expect(find.text('Ujian Akhir Web Development'), findsOneWidget);

      // Select an answer, tap back -> Keluar & Submit -> submit fails!
      await tester.tap(find.text('<p>'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(IconButton).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Keluar & Submit'));
      await tester.pumpAndSettle();

      // Must NOT stay stuck on "Sedang men-submit jawaban..."!
      expect(find.text('Sedang men-submit jawaban...'), findsNothing);
      expect(find.text('Tag HTML untuk paragraf adalah?'), findsOneWidget);
      expect(find.textContaining('Gagal submit'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'MaterialDetailScreen keeps chapters visible if refresh fails (no white screen)',
        (tester) async {
      repo.chapters = const [
        HiCodeChapter(
          id: 'ch-1',
          title: 'Chapter 1: Pengenalan',
          details: '5 Menit',
          isCompleted: false,
          isLocked: false,
        ),
      ];

      await tester.pumpWidget(
        const MaterialApp(
          home: MaterialDetailScreen(
            materialId: sampleUuid,
            userName: 'fajar',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Chapter 1: Pengenalan'), findsOneWidget);

      // Simulate offline refresh failure
      repo.failChapters = true;
      await tester.drag(find.text('Chapter 1: Pengenalan'), const Offset(0, 300));
      await tester.pumpAndSettle();

      // Chapter list MUST still be visible + error SnackBar shown
      expect(find.text('Chapter 1: Pengenalan'), findsOneWidget);
      expect(find.text('Koneksi gagal. Periksa internet Anda.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'LeaderboardScreen shows Retry button when initial load fails',
        (tester) async {
      repo.failLeaderboard = true;

      await tester.pumpWidget(
        const MaterialApp(
          home: LeaderboardScreen(
            categoryId: sampleUuid,
            categoryName: 'Web Development',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Coba Lagi'), findsOneWidget);
      expect(find.text('Web Development'), findsOneWidget);

      // Recover on retry
      repo.failLeaderboard = false;
      repo.leaderboard = const [
        LeaderboardEntry(
          rank: 1,
          userId: 'u-1',
          username: 'fajar',
          fullName: 'Fajar',
          highestScore: 95,
        ),
      ];
      await tester.tap(find.text('Coba Lagi'));
      await tester.pumpAndSettle();

      expect(find.text('@fajar'), findsOneWidget);
      expect(find.text('95 PTS'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'SubChapterDetailScreen shows Retry UI instead of infinite spinner when getCurrentUser fails',
        (tester) async {
      authRepo.shouldFail = true;

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider(
            create: (_) => sl<SubChapterDetailBloc>(),
            child: const SubChapterDetailScreen(
              subChapterId: sampleUuid,
              userName: 'fajar',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Coba Lagi'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
