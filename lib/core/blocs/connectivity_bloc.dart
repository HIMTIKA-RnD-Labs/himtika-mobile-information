import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:equatable/equatable.dart';

// --- EVENT ---
abstract class ConnectivityEvent extends Equatable {
  const ConnectivityEvent();
  @override
  List<Object> get props => [];
}

class StartListening extends ConnectivityEvent {}

class ConnectivityChanged extends ConnectivityEvent {
  final ConnectivityResult result;
  const ConnectivityChanged(this.result);
  @override
  List<Object> get props => [result];
}

// --- STATE ---
class ConnectivityState extends Equatable {
  final ConnectivityResult result;
  final bool hasChecked;

  const ConnectivityState(this.result, {this.hasChecked = false});

  bool get isOnline => result != ConnectivityResult.none;

  @override
  List<Object> get props => [result, hasChecked];
}

// --- BLOC ---
class ConnectivityBloc extends Bloc<ConnectivityEvent, ConnectivityState> {
  StreamSubscription<ConnectivityResult>? _connectivitySubscription;

  ConnectivityBloc()
      : super(const ConnectivityState(ConnectivityResult.none, hasChecked: false)) {
    on<StartListening>(_onStartListening);
    on<ConnectivityChanged>(_onConnectivityChanged);
  }

  void _onStartListening(StartListening event, Emitter<ConnectivityState> emit) {
    _connectivitySubscription?.cancel();
    Connectivity().checkConnectivity().then((initialResult) {
      if (!isClosed) {
        add(ConnectivityChanged(initialResult));
      }
    }).catchError((_) {});

    _connectivitySubscription = Connectivity().onConnectivityChanged.listen(
      (result) {
        if (!isClosed) {
          add(ConnectivityChanged(result));
        }
      },
      onError: (_) {},
    );
  }

  void _onConnectivityChanged(
    ConnectivityChanged event,
    Emitter<ConnectivityState> emit,
  ) {
    emit(ConnectivityState(event.result, hasChecked: true));
  }

  @override
  Future<void> close() {
    _connectivitySubscription?.cancel();
    return super.close();
  }
}
