import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:himtika_mobile_information/core/blocs/connectivity_bloc.dart';
import 'package:himtika_mobile_information/features/hicode/domain/entities/hicode_category_detail.dart';
import 'package:himtika_mobile_information/features/hicode/domain/usecases/get_category_detail_data.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

part 'category_detail_event.dart';
part 'category_detail_state.dart';

class CategoryDetailBloc
    extends Bloc<CategoryDetailEvent, CategoryDetailState> {
  final GetCategoryDetailData _getCategoryDetailData;
  final ConnectivityBloc _connectivityBloc;
  StreamSubscription? _connectivitySubscription;
  bool _wasOffline = false;
  String? _currentCategoryId;
  int _requestToken = 0;

  CategoryDetailBloc({
    required GetCategoryDetailData getCategoryDetailData,
    required ConnectivityBloc connectivityBloc,
  })  : _getCategoryDetailData = getCategoryDetailData,
        _connectivityBloc = connectivityBloc,
        super(const CategoryDetailState()) {
    on<FetchCategoryDetail>(_onFetchCategoryDetail);
    on<RefreshCategoryDetail>(_onRefreshCategoryDetail);

    _listenToConnectivity();
  }

  void _listenToConnectivity() {
    if (_connectivityBloc.state.result == ConnectivityResult.none) {
      _wasOffline = true;
    }

    _connectivitySubscription =
        _connectivityBloc.stream.listen((connectivityState) {
      final isOnline = connectivityState.result != ConnectivityResult.none;
      if (isOnline && _wasOffline && _currentCategoryId != null && !isClosed) {
        add(const RefreshCategoryDetail());
      }
      _wasOffline = !isOnline;
    });
  }

  @override
  Future<void> close() {
    _connectivitySubscription?.cancel();
    return super.close();
  }

  Future<void> _onFetchCategoryDetail(
    FetchCategoryDetail event,
    Emitter<CategoryDetailState> emit,
  ) async {
    _currentCategoryId = event.categoryId;
    await _loadCategoryDetail(event.categoryId, emit);
  }

  Future<void> _onRefreshCategoryDetail(
    RefreshCategoryDetail event,
    Emitter<CategoryDetailState> emit,
  ) async {
    try {
      final categoryId = _currentCategoryId;
      if (categoryId == null || categoryId.isEmpty) return;
      await _loadCategoryDetail(categoryId, emit);
    } finally {
      if (event.completer != null && !event.completer!.isCompleted) {
        event.completer!.complete();
      }
    }
  }

  Future<void> _loadCategoryDetail(
    String categoryId,
    Emitter<CategoryDetailState> emit,
  ) async {
    final requestToken = ++_requestToken;

    emit(state.copyWith(
      status: state.detail == null
          ? CategoryDetailStatus.loading
          : CategoryDetailStatus.success,
      clearError: true,
    ));

    try {
      final detail = await _getCategoryDetailData(categoryId);
      if (requestToken != _requestToken || isClosed) return;

      emit(state.copyWith(
        status: CategoryDetailStatus.success,
        detail: detail,
        clearError: true,
      ));
    } catch (e, stackTrace) {
      if (requestToken != _requestToken || isClosed) return;

      Sentry.captureException(e, stackTrace: stackTrace);
      String message = 'Gagal memuat detail bidang.';
      if (e.toString().toLowerCase().contains('socket')) {
        message = 'Koneksi gagal. Periksa internet Anda.';
      }
      emit(state.copyWith(
        status: CategoryDetailStatus.failure,
        errorMessage: message,
      ));
    }
  }
}
