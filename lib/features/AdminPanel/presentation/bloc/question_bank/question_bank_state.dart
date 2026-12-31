part of 'question_bank_bloc.dart';

enum QuestionBankStatus {
  initial,
  loading,
  success,
  failure,
  submitting,
  fetchingDetails
}

enum QuestionBankFilter { all, quiz, finalPractice, overallExam }

class QuestionBankState extends Equatable {
  final QuestionBankStatus status;
  final List<AdminQuestion> questions;
  final String? errorMessage;
  final Map<String, AdminChapterMapEntry> chaptersMap;
  final Map<String, String> materialsMap;
  final Map<String, String> categoriesMap;
  final bool hasLoadedDropdowns;
  final AdminQuestionDetail? questionDetail;
  final QuestionBankFilter filter;
  final String? selectedCategoryId;
  final String? selectedMaterialId;
  final String? selectedChapterId;

  const QuestionBankState({
    this.status = QuestionBankStatus.initial,
    this.questions = const [],
    this.errorMessage,
    this.chaptersMap = const {},
    this.materialsMap = const {},
    this.categoriesMap = const {},
    this.hasLoadedDropdowns = false,
    this.questionDetail,
    this.filter = QuestionBankFilter.all,
    this.selectedCategoryId,
    this.selectedMaterialId,
    this.selectedChapterId,
  });

  QuestionBankState copyWith({
    QuestionBankStatus? status,
    List<AdminQuestion>? questions,
    String? errorMessage,
    bool clearError = false,
    Map<String, AdminChapterMapEntry>? chaptersMap,
    Map<String, String>? materialsMap,
    Map<String, String>? categoriesMap,
    bool? hasLoadedDropdowns,
    AdminQuestionDetail? questionDetail,
    bool clearDetail = false,
    QuestionBankFilter? filter,
    String? selectedCategoryId,
    String? selectedMaterialId,
    String? selectedChapterId,
    bool clearCategoryFilter = false,
    bool clearMaterialFilter = false,
    bool clearChapterFilter = false,
  }) {
    return QuestionBankState(
      status: status ?? this.status,
      questions: questions ?? this.questions,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      chaptersMap: chaptersMap ?? this.chaptersMap,
      materialsMap: materialsMap ?? this.materialsMap,
      categoriesMap: categoriesMap ?? this.categoriesMap,
      hasLoadedDropdowns: hasLoadedDropdowns ?? this.hasLoadedDropdowns,
      questionDetail:
          clearDetail ? null : (questionDetail ?? this.questionDetail),
      filter: filter ?? this.filter,
      selectedCategoryId: clearCategoryFilter
          ? null
          : (selectedCategoryId ?? this.selectedCategoryId),
      selectedMaterialId: clearMaterialFilter
          ? null
          : (selectedMaterialId ?? this.selectedMaterialId),
      selectedChapterId: clearChapterFilter
          ? null
          : (selectedChapterId ?? this.selectedChapterId),
    );
  }

  @override
  List<Object?> get props => [
        status,
        questions,
        errorMessage,
        chaptersMap,
        materialsMap,
        categoriesMap,
        hasLoadedDropdowns,
        questionDetail,
        filter,
        selectedCategoryId,
        selectedMaterialId,
        selectedChapterId,
      ];
}
