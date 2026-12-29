import 'package:himtika_mobile_information/features/hicode/data/models/hicode_category_detail_model.dart';
import 'package:himtika_mobile_information/features/hicode/data/models/hicode_category_model.dart';
import 'package:himtika_mobile_information/features/hicode/data/models/hicode_material_model.dart';
import 'package:himtika_mobile_information/features/hicode/domain/entities/hicode_category.dart';
import 'package:himtika_mobile_information/features/hicode/domain/entities/hicode_category_detail.dart';
import 'package:himtika_mobile_information/features/hicode/domain/entities/hicode_material.dart';
import 'package:himtika_mobile_information/features/hicode/domain/entities/hicode_chapter.dart';
import 'package:himtika_mobile_information/features/hicode/domain/repositories/hicode_repository.dart';
import '../datasources/hicode_remote_datasource.dart';
import '../models/hicode_chapter_content_model.dart';
import '../../domain/entities/hicode_chapter_content.dart';
import '../models/hicode_question_model.dart';
import '../../domain/entities/hicode_question.dart';
import '../models/quiz_result_model.dart';
import '../../domain/entities/quiz_result.dart';
import '../../domain/entities/leaderboard_entry.dart';
import '../models/leaderboard_entry_model.dart';

class HiCodeRepositoryImpl implements HiCodeRepository {
  final HiCodeRemoteDatasource remoteDatasource;
  HiCodeRepositoryImpl({required this.remoteDatasource});

  @override
  Future<(List<HiCodeCategory>, List<HiCodeMaterial>, bool, bool, DateTime?)>
      getMainScreenData() async {
    final data = await remoteDatasource.getMainScreenData();

    final categories = (data['categories'] as List? ?? [])
        .whereType<Map>()
        .map((category) =>
            HiCodeCategoryModel.fromMap(Map<String, dynamic>.from(category)))
        .toList();

    final materials = (data['materials'] as List? ?? [])
        .whereType<Map>()
        .map((material) =>
            HiCodeMaterialModel.fromMap(Map<String, dynamic>.from(material)))
        .toList();

    final allMaterialsComplete =
        data['all_materials_complete'] as bool? ?? false;
    final canTakeExamToday = data['can_take_exam_today'] as bool? ?? false;
    final nextExamAtString = data['next_exam_available_at'] as String?;
    final nextExamAvailableAt =
        nextExamAtString != null ? DateTime.tryParse(nextExamAtString) : null;

    return (
      categories,
      materials,
      allMaterialsComplete,
      canTakeExamToday,
      nextExamAvailableAt,
    );
  }

  @override
  Future<HiCodeCategoryDetail> getCategoryDetailData(String categoryId) async {
    final data = await remoteDatasource.getCategoryDetailData(categoryId);
    return HiCodeCategoryDetailModel.fromMap(data);
  }

  @override
  Future<(
    String title,
    String description,
    String iconPath,
    List<HiCodeChapter> chapters,
    String finalPracticeStatus,
    int finalPracticeQuestionCount
  )> getChapterListData(String materialId) async {
    final data = await remoteDatasource.getChapterListData(materialId);

    final title = data['title'] as String? ?? 'Tanpa Judul';
    final description = data['description'] as String? ?? '';
    final iconPath = data['icon_path'] as String? ?? '';
    final finalPracticeStatus =
        data['final_practice_status'] as String? ?? 'locked';
    final finalPracticeQuestionCount =
        (data['final_practice_question_count'] as num?)?.toInt() ?? 0;

    final chapters = (data['chapters'] as List? ?? [])
        .whereType<Map>()
        .map((chapter) {
          final chapterMap = Map<String, dynamic>.from(chapter);
          return HiCodeChapter(
            id: (chapterMap['id'] ?? '').toString(),
            title: (chapterMap['title'] as String?) ?? 'Tanpa Judul',
            details: chapterMap['details'] as String? ?? 'Info tidak tersedia',
            isCompleted: chapterMap['is_completed'] as bool? ?? false,
            isLocked: chapterMap['is_locked'] as bool? ?? true,
          );
        })
        .toList();

    return (
      title,
      description,
      iconPath,
      chapters,
      finalPracticeStatus,
      finalPracticeQuestionCount,
    );
  }

  @override
  Future<HiCodeChapterContent> getChapterContent(
      String chapterId, String userId) async {
    final data = await remoteDatasource.getChapterContent(chapterId, userId);
    return HiCodeChapterContentModel.fromMap(data);
  }

  @override
  Future<List<HiCodeQuestion>> getQuestions(
      String relatedId, String questionType) async {
    final data = await remoteDatasource.getQuestions(relatedId, questionType);
    return data.map((q) => HiCodeQuestionModel.fromMap(q)).toList();
  }

  @override
  Future<QuizResult> submitAnswers(
    Map<String, String> answers, {
    int? timeTakenSeconds,
  }) async {
    final data = await remoteDatasource.submitAnswers(
      answers,
      timeTakenSeconds: timeTakenSeconds,
    );
    return QuizResultModel.fromMap(data);
  }

  @override
  Future<void> updateScrollPosition(
    String chapterId,
    double position,
    bool hasReachedBottom,
  ) async {
    await remoteDatasource.updateScrollPosition(
      chapterId,
      position,
      hasReachedBottom,
    );
  }

  @override
  Future<List<LeaderboardEntry>> getLeaderboard(
    String filter, {
    String? categoryId,
  }) async {
    final data = await remoteDatasource.getLeaderboard(
      filter,
      categoryId: categoryId,
    );
    return data.map((map) => LeaderboardEntryModel.fromMap(map)).toList();
  }
}
