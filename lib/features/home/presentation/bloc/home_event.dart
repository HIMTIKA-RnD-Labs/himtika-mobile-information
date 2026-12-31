import 'dart:async';
import 'package:equatable/equatable.dart';

abstract class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => [];
}

class LoadHomeData extends HomeEvent {
  final Completer<void>? completer;

  const LoadHomeData({this.completer});

  @override
  List<Object?> get props => [completer];
}

class RefreshHiCodeResume extends HomeEvent {
  const RefreshHiCodeResume();
}
