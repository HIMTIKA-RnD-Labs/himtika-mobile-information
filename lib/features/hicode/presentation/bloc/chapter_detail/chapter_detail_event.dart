part of 'chapter_detail_bloc.dart';

abstract class MaterialDetailEvent extends Equatable {
  const MaterialDetailEvent();
  @override
  List<Object> get props => [];
}

class FetchDetailData extends MaterialDetailEvent {
  final String materialId;
  const FetchDetailData({required this.materialId});
  @override
  List<Object> get props => [materialId];
}

class SearchChaptersChanged extends MaterialDetailEvent {
  final String query;
  const SearchChaptersChanged({required this.query});
  @override
  List<Object> get props => [query];
}
