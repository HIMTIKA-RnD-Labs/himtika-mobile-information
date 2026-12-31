import 'dart:async';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:himtika_mobile_information/features/hicode/domain/entities/hicode_chapter.dart';
import 'package:himtika_mobile_information/features/hicode/domain/usecases/get_chapter_list_data.dart';

part 'chapter_detail_event.dart';
part 'chapter_detail_state.dart';

class MaterialDetailBloc
    extends Bloc<MaterialDetailEvent, MaterialDetailState> {
  final GetChapterListData _getChapterListData;
  int _requestToken = 0;

  MaterialDetailBloc({required GetChapterListData getChapterListData})
      : _getChapterListData = getChapterListData,
        super(const MaterialDetailState()) {
    on<FetchDetailData>(_onFetchDetailData);
    on<SearchChaptersChanged>(_onSearchChaptersChanged);
  }

  void _onSearchChaptersChanged(
    SearchChaptersChanged event,
    Emitter<MaterialDetailState> emit,
  ) {
    emit(state.copyWith(searchQuery: event.query));
  }

  Future<void> _onFetchDetailData(
      FetchDetailData event, Emitter<MaterialDetailState> emit) async {
    final requestToken = ++_requestToken;
    emit(state.copyWith(
      status: state.chapters.isEmpty
          ? MaterialDetailStatus.loading
          : MaterialDetailStatus.success,
      clearError: true,
    ));
    try {
      final (title, description, iconPath, chapters, finalPracticeStatus,
          questionCount) = await _getChapterListData(event.materialId);
      if (requestToken != _requestToken || isClosed) return;

      emit(state.copyWith(
        status: MaterialDetailStatus.success,
        title: title,
        description: description,
        materialIconPath: iconPath,
        chapters: chapters,
        finalPracticeStatus: finalPracticeStatus,
        finalPracticeQuestionCount: questionCount,
        clearError: true,
      ));
    } catch (e, stackTrace) {
      if (requestToken != _requestToken || isClosed) return;
      Sentry.captureException(e, stackTrace: stackTrace);
      String message = "Gagal memuat detail materi.";
      if (e.toString().toLowerCase().contains('socket')) {
        message = "Koneksi gagal. Periksa internet Anda.";
      }
      emit(state.copyWith(
        status: MaterialDetailStatus.failure,
        errorMessage: message,
      ));
    } finally {
      if (event.completer != null && !event.completer!.isCompleted) {
        event.completer!.complete();
      }
    }
  }
}
