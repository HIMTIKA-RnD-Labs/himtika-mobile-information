import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:himtika_mobile_information/features/AdminPanel/domain/entities/admin_question.dart';
import 'package:himtika_mobile_information/features/AdminPanel/domain/entities/admin_question_detail.dart';
import 'package:himtika_mobile_information/features/AdminPanel/domain/entities/question_option_input.dart';
import 'package:himtika_mobile_information/features/AdminPanel/domain/entities/admin_chapter_map_entry.dart';
import 'package:himtika_mobile_information/features/AdminPanel/domain/usecases/hicode/create_question_with_options.dart';
import 'package:himtika_mobile_information/features/AdminPanel/domain/usecases/hicode/get_admin_questions.dart';
import 'package:himtika_mobile_information/features/AdminPanel/domain/usecases/hicode/get_hicode_categories.dart';
import 'package:himtika_mobile_information/features/AdminPanel/domain/usecases/hicode/update_question_with_options.dart';
import 'package:himtika_mobile_information/features/AdminPanel/domain/usecases/hicode/delete_question.dart';
import 'package:himtika_mobile_information/features/AdminPanel/domain/usecases/hicode/get_question_details.dart';
import 'package:himtika_mobile_information/features/AdminPanel/domain/usecases/hicode/get_all_admin_chapters_map.dart';
import 'package:himtika_mobile_information/features/AdminPanel/domain/usecases/hicode/get_all_admin_materials_map.dart';
import 'package:himtika_mobile_information/features/hicode/domain/entities/hicode_category.dart';

part 'question_bank_event.dart';
part 'question_bank_state.dart';

class QuestionBankBloc extends Bloc<QuestionBankEvent, QuestionBankState> {
  final GetAdminQuestions _getAdminQuestions;
  final CreateQuestionWithOptions _createQuestionWithOptions;
  final UpdateQuestionWithOptions _updateQuestionWithOptions;
  final DeleteQuestion _deleteQuestion;
  final GetQuestionDetails _getQuestionDetails;
  final GetAllAdminChaptersMap _getAllAdminChaptersMap;
  final GetAllAdminMaterialsMap _getAllAdminMaterialsMap;
  final GetHiCodeCategories _getHiCodeCategories;

  QuestionBankBloc({
    required GetAdminQuestions getAdminQuestions,
    required CreateQuestionWithOptions createQuestionWithOptions,
    required UpdateQuestionWithOptions updateQuestionWithOptions,
    required DeleteQuestion deleteQuestion,
    required GetQuestionDetails getQuestionDetails,
    required GetAllAdminChaptersMap getAllAdminChaptersMap,
    required GetAllAdminMaterialsMap getAllAdminMaterialsMap,
    required GetHiCodeCategories getHiCodeCategories,
  })  : _getAdminQuestions = getAdminQuestions,
        _createQuestionWithOptions = createQuestionWithOptions,
        _updateQuestionWithOptions = updateQuestionWithOptions,
        _deleteQuestion = deleteQuestion,
        _getQuestionDetails = getQuestionDetails,
        _getAllAdminChaptersMap = getAllAdminChaptersMap,
        _getAllAdminMaterialsMap = getAllAdminMaterialsMap,
        _getHiCodeCategories = getHiCodeCategories,
        super(const QuestionBankState()) {
    on<LoadAdminQuestions>(_onLoadAdminQuestions, transformer: restartable());
    on<FilterChanged>(_onFilterChanged);
    on<CategoryFilterChanged>(_onCategoryFilterChanged);
    on<MaterialFilterChanged>(_onMaterialFilterChanged);
    on<ChapterFilterChanged>(_onChapterFilterChanged);

    on<AddQuestionSubmitted>(_onAddQuestionSubmitted, transformer: sequential());
    on<LoadDropdownData>(_onLoadDropdownData, transformer: droppable());
    on<EditQuestionSubmitted>(_onEditQuestionSubmitted, transformer: sequential());
    on<DeleteQuestionPressed>(_onDeleteQuestionPressed, transformer: sequential());
    on<FetchQuestionDetailsForEdit>(
      _onFetchQuestionDetailsForEdit,
      transformer: sequential(),
    );
  }

  Future<void> _onLoadAdminQuestions(
    LoadAdminQuestions event,
    Emitter<QuestionBankState> emit,
  ) async {
    final filterToUse = state.filter;
    final categoryIdToUse = state.selectedCategoryId;
    final materialIdToUse = state.selectedMaterialId;
    final chapterIdToUse = state.selectedChapterId;

    String? filterString;
    if (filterToUse == QuestionBankFilter.quiz) filterString = 'QUIZ';
    if (filterToUse == QuestionBankFilter.finalPractice) {
      filterString = 'FINAL_PRACTICE';
    }
    if (filterToUse == QuestionBankFilter.overallExam) {
      filterString = 'OVERALL_EXAM';
    }

    String? relatedIdToUse;
    String? rpcCategoryId;

    if (filterToUse == QuestionBankFilter.quiz) {
      relatedIdToUse = chapterIdToUse ?? materialIdToUse;
    } else if (filterToUse == QuestionBankFilter.finalPractice) {
      relatedIdToUse = materialIdToUse;
    } else if (filterToUse == QuestionBankFilter.overallExam ||
        filterToUse == QuestionBankFilter.all) {
      rpcCategoryId = categoryIdToUse;
    }

    emit(state.copyWith(status: QuestionBankStatus.loading, clearError: true));

    try {
      if (!state.hasLoadedDropdowns) {
        add(const LoadDropdownData());
      }

      final questions = await _getAdminQuestions(
        questionType: filterString,
        relatedId: relatedIdToUse,
        categoryId: rpcCategoryId,
      );
      if (emit.isDone || isClosed) return;

      emit(state.copyWith(
        status: QuestionBankStatus.success,
        questions: questions,
      ));
    } catch (e) {
      if (emit.isDone || isClosed) return;
      emit(state.copyWith(
        status: QuestionBankStatus.failure,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      ));
    }
  }

  Future<void> _onFilterChanged(
    FilterChanged event,
    Emitter<QuestionBankState> emit,
  ) async {
    emit(state.copyWith(
      filter: event.filter,
      clearCategoryFilter: true,
      clearMaterialFilter: true,
      clearChapterFilter: true,
    ));
    add(const LoadAdminQuestions());
  }

  Future<void> _onCategoryFilterChanged(
    CategoryFilterChanged event,
    Emitter<QuestionBankState> emit,
  ) async {
    emit(state.copyWith(
      selectedCategoryId: event.categoryId,
      clearCategoryFilter: event.categoryId == null,
    ));
    add(const LoadAdminQuestions());
  }

  Future<void> _onMaterialFilterChanged(
    MaterialFilterChanged event,
    Emitter<QuestionBankState> emit,
  ) async {
    emit(state.copyWith(
      selectedMaterialId: event.materialId,
      clearChapterFilter: true,
      clearMaterialFilter: event.materialId == null,
    ));
    add(const LoadAdminQuestions());
  }

  Future<void> _onChapterFilterChanged(
    ChapterFilterChanged event,
    Emitter<QuestionBankState> emit,
  ) async {
    emit(state.copyWith(
      selectedChapterId: event.chapterId,
      clearChapterFilter: event.chapterId == null,
    ));
    add(const LoadAdminQuestions());
  }

  Future<void> _onLoadDropdownData(
    LoadDropdownData event,
    Emitter<QuestionBankState> emit,
  ) async {
    try {
      final results = await Future.wait([
        _getAllAdminChaptersMap(),
        _getAllAdminMaterialsMap(),
        _getHiCodeCategories(),
      ]);

      final chaptersMap = results[0] as Map<String, AdminChapterMapEntry>;
      final materialsMap = results[1] as Map<String, String>;
      final categoriesList = results[2] as List<HiCodeCategory>;
      final categoriesMap = {
        for (final cat in categoriesList) cat.id: cat.name,
      };
      if (emit.isDone || isClosed) return;

      emit(state.copyWith(
        chaptersMap: chaptersMap,
        materialsMap: materialsMap,
        categoriesMap: categoriesMap,
        hasLoadedDropdowns: true,
      ));
    } catch (e) {
      if (emit.isDone || isClosed) return;
      emit(state.copyWith(
        status: QuestionBankStatus.failure,
        errorMessage: 'Gagal memuat data bidang/materi/chapter: $e',
      ));
    }
  }

  Future<void> _onAddQuestionSubmitted(
    AddQuestionSubmitted event,
    Emitter<QuestionBankState> emit,
  ) async {
    emit(
        state.copyWith(status: QuestionBankStatus.submitting, clearError: true));
    try {
      if (event.relatedId.trim().isEmpty) {
        throw Exception('Target Bidang/Materi/Chapter wajib dipilih.');
      }

      await _createQuestionWithOptions(
        relatedId: event.relatedId,
        questionType: event.questionType,
        difficulty: event.difficulty,
        questionText: event.questionText,
        imageUrl: event.imageUrl,
        options: event.options,
      );
      add(const LoadAdminQuestions());
    } catch (e) {
      emit(state.copyWith(
        status: QuestionBankStatus.failure,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      ));
      emit(state.copyWith(status: QuestionBankStatus.success));
    }
  }

  Future<void> _onFetchQuestionDetailsForEdit(
    FetchQuestionDetailsForEdit event,
    Emitter<QuestionBankState> emit,
  ) async {
    emit(state.copyWith(
      status: QuestionBankStatus.fetchingDetails,
      clearError: true,
      clearDetail: true,
    ));
    try {
      final detail = await _getQuestionDetails(questionId: event.questionId);
      emit(state.copyWith(
        status: QuestionBankStatus.success,
        questionDetail: detail,
      ));
    } catch (e) {
      final errorMessage = e.toString().replaceFirst('Exception: ', '');
      emit(state.copyWith(
        status: QuestionBankStatus.failure,
        errorMessage: errorMessage,
      ));
      emit(state.copyWith(status: QuestionBankStatus.success));
    }
  }

  Future<void> _onEditQuestionSubmitted(
    EditQuestionSubmitted event,
    Emitter<QuestionBankState> emit,
  ) async {
    emit(
        state.copyWith(status: QuestionBankStatus.submitting, clearError: true));
    try {
      if (event.relatedId.trim().isEmpty) {
        throw Exception('Target Bidang/Materi/Chapter wajib dipilih.');
      }

      await _updateQuestionWithOptions(
        questionId: event.questionId,
        relatedId: event.relatedId,
        questionType: event.questionType,
        difficulty: event.difficulty,
        questionText: event.questionText,
        imageUrl: event.imageUrl,
        options: event.options,
      );
      add(const LoadAdminQuestions());
    } catch (e) {
      final errorMessage = e.toString().replaceFirst('Exception: ', '');
      emit(state.copyWith(
        status: QuestionBankStatus.failure,
        errorMessage: errorMessage,
      ));
      emit(state.copyWith(status: QuestionBankStatus.success));
    }
  }

  Future<void> _onDeleteQuestionPressed(
    DeleteQuestionPressed event,
    Emitter<QuestionBankState> emit,
  ) async {
    emit(
        state.copyWith(status: QuestionBankStatus.submitting, clearError: true));
    try {
      await _deleteQuestion(questionId: event.questionId);
      add(const LoadAdminQuestions());
    } catch (e) {
      final errorMessage = e.toString().replaceFirst('Exception: ', '');
      emit(state.copyWith(
        status: QuestionBankStatus.failure,
        errorMessage: errorMessage,
      ));
      emit(state.copyWith(status: QuestionBankStatus.success));
    }
  }
}
