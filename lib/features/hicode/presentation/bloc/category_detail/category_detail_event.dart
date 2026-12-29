part of 'category_detail_bloc.dart';

abstract class CategoryDetailEvent extends Equatable {
  const CategoryDetailEvent();

  @override
  List<Object?> get props => [];
}

class FetchCategoryDetail extends CategoryDetailEvent {
  final String categoryId;

  const FetchCategoryDetail({required this.categoryId});

  @override
  List<Object?> get props => [categoryId];
}

class RefreshCategoryDetail extends CategoryDetailEvent {
  final Completer<void>? completer;
  const RefreshCategoryDetail({this.completer});
  @override
  List<Object?> get props => [completer];
}
