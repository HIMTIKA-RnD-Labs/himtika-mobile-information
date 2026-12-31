import 'dart:async';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:himtika_mobile_information/core/blocs/connectivity_bloc.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/entities/leaderboard_entry.dart';
import '../../../domain/usecases/get_leaderboard.dart';

part 'leaderboard_event.dart';
part 'leaderboard_state.dart';

class LeaderboardBloc extends Bloc<LeaderboardEvent, LeaderboardState> {
  final GetLeaderboard _getLeaderboard;
  final ConnectivityBloc _connectivityBloc;
  StreamSubscription? _connectivitySubscription;
  bool _wasOffline = false;
  int _requestToken = 0;

  LeaderboardBloc({
    required GetLeaderboard getLeaderboard,
    required ConnectivityBloc connectivityBloc,
  })  : _getLeaderboard = getLeaderboard,
        _connectivityBloc = connectivityBloc,
        super(const LeaderboardState()) {
    on<FetchLeaderboard>(_onFetchLeaderboard);
    on<FilterChanged>(_onFilterChanged);
    on<RefreshLeaderboard>(_onRefreshLeaderboard);

    _listenToConnectivity();
  }

  void _listenToConnectivity() {
    if (_connectivityBloc.state.result == ConnectivityResult.none) {
      _wasOffline = true;
    }
    _connectivitySubscription =
        _connectivityBloc.stream.listen((connectivityState) {
      final isOnline = connectivityState.result != ConnectivityResult.none;
      if (isOnline && _wasOffline && !isClosed) {
        add(const RefreshLeaderboard());
      }
      _wasOffline = !isOnline;
    });
  }

  @override
  Future<void> close() {
    _connectivitySubscription?.cancel();
    return super.close();
  }

  Future<void> _onFetchLeaderboard(
    FetchLeaderboard event,
    Emitter<LeaderboardState> emit,
  ) async {
    final requestToken = ++_requestToken;
    emit(state.copyWith(
      status: LeaderboardStatus.loading,
      categoryId: event.categoryId,
      selectedFilter: LeaderboardFilter.allTime,
      clearError: true,
    ));
    try {
      final users = await _getLeaderboard(
        'all',
        categoryId: event.categoryId,
      );
      if (requestToken != _requestToken || isClosed) return;

      emit(state.copyWith(
        status: LeaderboardStatus.success,
        users: users,
        selectedFilter: LeaderboardFilter.allTime,
        clearError: true,
      ));
    } catch (e, stackTrace) {
      if (requestToken != _requestToken || isClosed) return;
      Sentry.captureException(e, stackTrace: stackTrace);
      String message = 'Gagal memuat leaderboard.';
      if (e.toString().toLowerCase().contains('socket')) {
        message = 'Gagal memuat. Periksa koneksi internet Anda.';
      }
      emit(state.copyWith(
        status: LeaderboardStatus.failure,
        errorMessage: message,
      ));
    }
  }

  Future<void> _onRefreshLeaderboard(
    RefreshLeaderboard event,
    Emitter<LeaderboardState> emit,
  ) async {
    final requestToken = ++_requestToken;
    final filterString =
        state.selectedFilter == LeaderboardFilter.allTime ? 'all' : 'weekly';
    emit(state.copyWith(status: LeaderboardStatus.loading, clearError: true));
    try {
      final users = await _getLeaderboard(
        filterString,
        categoryId: state.categoryId,
      );
      if (requestToken != _requestToken || isClosed) return;

      emit(state.copyWith(
        status: LeaderboardStatus.success,
        users: users,
        clearError: true,
      ));
    } catch (e, stackTrace) {
      if (requestToken != _requestToken || isClosed) return;
      Sentry.captureException(e, stackTrace: stackTrace);
      String message = 'Gagal menyegarkan data.';
      if (e.toString().toLowerCase().contains('socket')) {
        message = 'Koneksi gagal. Periksa internet Anda.';
      }
      emit(state.copyWith(
        status: LeaderboardStatus.failure,
        errorMessage: message,
      ));
    } finally {
      if (event.completer != null && !event.completer!.isCompleted) {
        event.completer!.complete();
      }
    }
  }

  Future<void> _onFilterChanged(
    FilterChanged event,
    Emitter<LeaderboardState> emit,
  ) async {
    if (event.filter == state.selectedFilter &&
        state.status == LeaderboardStatus.success) {
      return;
    }
    final requestToken = ++_requestToken;
    final filterString =
        event.filter == LeaderboardFilter.allTime ? 'all' : 'weekly';
    emit(state.copyWith(
      status: LeaderboardStatus.loading,
      selectedFilter: event.filter,
      clearError: true,
    ));
    try {
      final users = await _getLeaderboard(
        filterString,
        categoryId: state.categoryId,
      );
      if (requestToken != _requestToken || isClosed) return;

      emit(state.copyWith(
        status: LeaderboardStatus.success,
        users: users,
        clearError: true,
      ));
    } catch (e, stackTrace) {
      if (requestToken != _requestToken || isClosed) return;
      Sentry.captureException(e, stackTrace: stackTrace);
      String message = 'Gagal memuat leaderboard.';
      if (e.toString().toLowerCase().contains('socket')) {
        message = 'Gagal memuat. Periksa koneksi internet Anda.';
      }
      emit(state.copyWith(
        status: LeaderboardStatus.failure,
        errorMessage: message,
      ));
    }
  }
}
