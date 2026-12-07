part of 'category_detail_bloc.dart';

enum CategoryDetailStatus { initial, loading, success, failure }

class CategoryDetailState extends Equatable {
  final CategoryDetailStatus status;
  final HiCodeCategoryDetail? detail;
  final String? errorMessage;

  const CategoryDetailState({
    this.status = CategoryDetailStatus.initial,
    this.detail,
    this.errorMessage,
  });

  CategoryDetailState copyWith({
    CategoryDetailStatus? status,
    HiCodeCategoryDetail? detail,
    String? errorMessage,
    bool clearError = false,
  }) {
    return CategoryDetailState(
      status: status ?? this.status,
      detail: detail ?? this.detail,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, detail, errorMessage];
}
