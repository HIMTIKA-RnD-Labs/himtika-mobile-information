import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/event.dart';
import '../../../domain/usecases/get_events.dart';
import '../../../domain/usecases/create_event.dart';
import '../../../domain/usecases/update_event.dart';
import '../../../domain/usecases/delete_event.dart';
import '../../../domain/usecases/create_recurring_event.dart';

part 'event_event.dart';
part 'event_state.dart';

class EventBloc extends Bloc<EventEvent, EventState> {
  final GetEvents _getEvents;
  final CreateEvent _createEvent;
  final UpdateEvent _updateEvent;
  final DeleteEvent _deleteEvent;
  final CreateRecurringEvent _createRecurringEvent;

  DateTime? _lastLoadedStartDate;
  DateTime? _lastLoadedEndDate;

  EventBloc({
    required GetEvents getEvents,
    required CreateEvent createEvent,
    required UpdateEvent updateEvent,
    required DeleteEvent deleteEvent,
    required CreateRecurringEvent createRecurringEvent,
  })  : _getEvents = getEvents,
        _createEvent = createEvent,
        _updateEvent = updateEvent,
        _deleteEvent = deleteEvent,
        _createRecurringEvent = createRecurringEvent,
        super(const EventState()) {
    on<LoadEventsInRange>(
      _onLoadEventsInRange,
      transformer: restartable(),
    );
    on<CreateEventSubmitted>(_onCreateEventSubmitted, transformer: sequential());
    on<CreateRecurringEventSubmitted>(_onCreateRecurringEvent, transformer: sequential());
    on<UpdateEventSubmitted>(_onUpdateEventSubmitted, transformer: sequential());
    on<DeleteEventPressed>(_onDeleteEventPressed, transformer: sequential());
  }

  Future<void> _onLoadEventsInRange(
    LoadEventsInRange event,
    Emitter<EventState> emit,
  ) async {
    emit(state.copyWith(status: EventStatus.loading));
    try {
      _lastLoadedStartDate = event.startDate;
      _lastLoadedEndDate = event.endDate;
      final events = await _getEvents(event.workspaceId, event.startDate, event.endDate);
      if (emit.isDone || isClosed) return;
      emit(state.copyWith(
        status: EventStatus.loaded,
        events: events,
      ));
    } catch (e, stackTrace) {
      if (emit.isDone || isClosed) return;
      Sentry.captureException(e, stackTrace: stackTrace);
      String message = "Gagal memuat jadwal.";
      if (e.toString().toLowerCase().contains('socket')) {
        message = "Koneksi gagal. Periksa internet Anda.";
      }
      emit(state.copyWith(
        status: EventStatus.failure,
        errorMessage: message,
        errorNonce: state.errorNonce + 1,
      ));
    }
  }

  void _refreshEvents(String workspaceId) {
    if (isClosed) return;
    if (_lastLoadedStartDate != null && _lastLoadedEndDate != null) {
      add(LoadEventsInRange(
        workspaceId: workspaceId,
        startDate: _lastLoadedStartDate!,
        endDate: _lastLoadedEndDate!,
      ));
    }
  }
  
  Future<void> _onCreateEventSubmitted(
    CreateEventSubmitted event,
    Emitter<EventState> emit,
  ) async {
    try {
      await _createEvent(
        workspaceId: event.workspaceId,
        title: event.title,
        description: event.description,
        startTime: event.startTime,
        endTime: event.endTime,
        reminderMinutesBefore: event.reminderMinutesBefore,
      );
      if (emit.isDone || isClosed) return;
      _refreshEvents(event.workspaceId);
    } catch (e, stackTrace) {
      if (emit.isDone || isClosed) return;
      Sentry.captureException(e, stackTrace: stackTrace);
      String message = e.toString().replaceFirst('Exception: ', '');
      if (e.toString().toLowerCase().contains('socket')) {
        message = "Koneksi gagal. Periksa internet Anda.";
      } else if (!message.contains('Judul event') && !message.contains('Waktu selesai')) {
        message = "Gagal membuat event. Coba lagi nanti.";
      }
      emit(state.copyWith(
        status: EventStatus.failure,
        errorMessage: message,
        errorNonce: state.errorNonce + 1,
      ));
    }
  }

  Future<void> _onCreateRecurringEvent(
    CreateRecurringEventSubmitted event,
    Emitter<EventState> emit,
  ) async {
    try {
      await _createRecurringEvent(
        workspaceId: event.workspaceId,
        title: event.title,
        description: event.description,
        startTime: event.startTime,
        endTime: event.endTime,
        byDay: event.byDay,
        untilDate: event.untilDate,
        reminderMinutesBefore: event.reminderMinutesBefore,
      );
      if (emit.isDone || isClosed) return;
      _refreshEvents(event.workspaceId);
    } catch (e, stackTrace) {
      if (emit.isDone || isClosed) return;
      Sentry.captureException(e, stackTrace: stackTrace);
      String message = e.toString().replaceFirst('Exception: ', '');
      if (e.toString().toLowerCase().contains('socket')) {
        message = "Koneksi gagal. Periksa internet Anda.";
      } else if (!message.contains('Judul event') && !message.contains('Pilih minimal satu hari')) {
        message = "Gagal membuat event berulang. Coba lagi nanti.";
      }
      emit(state.copyWith(
        status: EventStatus.failure,
        errorMessage: message,
        errorNonce: state.errorNonce + 1,
      ));
    }
  }

  Future<void> _onUpdateEventSubmitted(
    UpdateEventSubmitted event,
    Emitter<EventState> emit,
  ) async {
    try {
      await _updateEvent(event.event);
      if (emit.isDone || isClosed) return;
      _refreshEvents(event.event.workspaceId);
    } catch (e, stackTrace) {
      if (emit.isDone || isClosed) return;
      Sentry.captureException(e, stackTrace: stackTrace);
      String message = e.toString().replaceFirst('Exception: ', '');
      if (e.toString().toLowerCase().contains('socket')) {
        message = "Koneksi gagal. Periksa internet Anda.";
      } else if (!message.contains('Judul event') && !message.contains('Waktu selesai')) {
        message = "Gagal memperbarui event. Coba lagi nanti.";
      }
      emit(state.copyWith(
        status: EventStatus.failure,
        errorMessage: message,
        errorNonce: state.errorNonce + 1,
      ));
    }
  }

  Future<void> _onDeleteEventPressed(
    DeleteEventPressed event,
    Emitter<EventState> emit,
  ) async {
    try {
      await _deleteEvent(event.eventId);
      if (emit.isDone || isClosed) return;
      _refreshEvents(event.workspaceId);
    } catch (e, stackTrace) {
      if (emit.isDone || isClosed) return;
      Sentry.captureException(e, stackTrace: stackTrace);
      String message = "Gagal menghapus event.";
      if (e.toString().toLowerCase().contains('socket')) {
        message = "Koneksi gagal. Periksa internet Anda.";
      }
      emit(state.copyWith(
        status: EventStatus.failure,
        errorMessage: message,
        errorNonce: state.errorNonce + 1,
      ));
    }
  }
}