part of 'event_bloc.dart';

enum EventStatus { initial, loading, loaded, failure }

class EventState extends Equatable {
  final EventStatus status;
  final List<Event> events;
  final String? errorMessage;
  final int errorNonce;

  const EventState({
    this.status = EventStatus.initial,
    this.events = const [],
    this.errorMessage,
    this.errorNonce = 0,
  });

  EventState copyWith({
    EventStatus? status,
    List<Event>? events,
    String? errorMessage,
    int? errorNonce,
  }) {
    return EventState(
      status: status ?? this.status,
      events: events ?? this.events,
      errorMessage: errorMessage ?? this.errorMessage,
      errorNonce: errorNonce ?? this.errorNonce,
    );
  }

  @override
  List<Object?> get props => [status, events, errorMessage, errorNonce];
}