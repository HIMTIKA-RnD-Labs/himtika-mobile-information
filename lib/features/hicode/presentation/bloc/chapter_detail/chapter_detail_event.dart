part of 'chapter_detail_bloc.dart';

abstract class MaterialDetailEvent extends Equatable {
  const MaterialDetailEvent();
  @override
  List<Object?> get props => [];
}

class FetchDetailData extends MaterialDetailEvent {
  final String materialId;
  final Completer<void>? completer;
  const FetchDetailData({required this.materialId, this.completer});
  @override
  List<Object?> get props => [materialId, completer];
}

class SearchChaptersChanged extends MaterialDetailEvent {
  final String query;
  const SearchChaptersChanged({required this.query});
  @override
  List<Object> get props => [query];
}
