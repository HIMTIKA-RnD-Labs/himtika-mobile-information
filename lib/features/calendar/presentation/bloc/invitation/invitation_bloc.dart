import 'dart:async';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:himtika_mobile_information/core/blocs/connectivity_bloc.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/invitation.dart';
import '../../../domain/usecases/get_my_invitations.dart';
import '../../../domain/usecases/accept_invitation_by_id.dart'; // Perbarui import
import '../../../domain/usecases/accept_invitation_by_token.dart'; // Import baru
import '../../../domain/usecases/decline_invitation.dart';

part 'invitation_event.dart';
part 'invitation_state.dart';

class InvitationBloc extends Bloc<InvitationEvent, InvitationState> {
  final GetMyInvitations _getMyInvitations;
  final AcceptInvitationById _acceptInvitationById;
  final AcceptInvitationByToken _acceptInvitationByToken;
  final DeclineInvitation _declineInvitation;

  final ConnectivityBloc _connectivityBloc;
  StreamSubscription? _connectivitySubscription;
  bool _wasOffline = false;
  bool _hasLoadedInvitations = false;

  InvitationBloc({
    required GetMyInvitations getMyInvitations,
    required AcceptInvitationById acceptInvitationById, // Perbarui tipe
    required AcceptInvitationByToken acceptInvitationByToken,
    required DeclineInvitation declineInvitation,
    required ConnectivityBloc connectivityBloc,
  })  : _getMyInvitations = getMyInvitations,
        _acceptInvitationById = acceptInvitationById,
        _acceptInvitationByToken = acceptInvitationByToken,
        _declineInvitation = declineInvitation,
        _connectivityBloc = connectivityBloc,
        super(const InvitationState()) {
    on<LoadMyInvitations>(_onLoadMyInvitations, transformer: restartable());
    on<AcceptInvitationByIdPressed>(_onAcceptInvitationById);
    on<AcceptInvitationByTokenPressed>(_onAcceptInvitationByToken);
    on<DeclineInvitationPressed>(_onDeclineInvitation);

    _listenToConnectivity();
  }

  void _listenToConnectivity() {
    if (_connectivityBloc.state.result == ConnectivityResult.none) {
      _wasOffline = true;
    }
    _connectivitySubscription = _connectivityBloc.stream.listen((connectivityState) {
      final isOnline = connectivityState.result != ConnectivityResult.none;
      if (isOnline && _wasOffline && _hasLoadedInvitations && !isClosed) {
        add(const LoadMyInvitations());
      }
      _wasOffline = !isOnline;
    });
  }

  // --- 8. Tambahkan dispose ---
  @override
  Future<void> close() {
    _connectivitySubscription?.cancel();
    return super.close();
  }

  Future<void> _onLoadMyInvitations(
    LoadMyInvitations event,
    Emitter<InvitationState> emit,
  ) async {
    _hasLoadedInvitations = true;
    if (state.invitations.isEmpty) {
      emit(state.copyWith(status: InvitationStatus.loading));
    }
    try {
      final invitations = await _getMyInvitations();
      if (emit.isDone || isClosed) return;
      emit(state.copyWith(
        status: InvitationStatus.loaded,
        invitations: invitations,
        clearActionMessage: true,
      ));
    } catch (e, stackTrace) {
      if (emit.isDone || isClosed) return;
      Sentry.captureException(e, stackTrace: stackTrace);
      String message = 'Gagal memuat undangan.';
      if (e.toString().toLowerCase().contains('socket')) {
        message = 'Koneksi gagal. Periksa internet Anda.';
      }
      emit(state.copyWith(
        status: InvitationStatus.failure,
        errorMessage: message,
      ));
    } finally {
      if (event.completer != null && !event.completer!.isCompleted) {
        event.completer!.complete();
      }
    }
  }

  Future<void> _onAcceptInvitationById(
    AcceptInvitationByIdPressed event,
    Emitter<InvitationState> emit,
  ) async {
    if (state.processingIds.contains(event.invitationId)) return;
    emit(state.copyWith(
      processingIds: {...state.processingIds, event.invitationId},
      clearActionMessage: true,
    ));
    try {
      await _acceptInvitationById(event.invitationId);
      if (emit.isDone || isClosed) return;
      final updated = state.invitations
          .where((inv) => inv.id != event.invitationId)
          .toList();
      final nextProcessing = Set<String>.from(state.processingIds)
        ..remove(event.invitationId);
      emit(state.copyWith(
        status: InvitationStatus.actionSuccess,
        invitations: updated,
        processingIds: nextProcessing,
        actionMessage: 'Berhasil bergabung ke workspace!',
      ));
    } catch (e, stackTrace) {
      if (emit.isDone || isClosed) return;
      Sentry.captureException(e, stackTrace: stackTrace);
      String message = 'Gagal menerima undangan. Coba lagi nanti.';
      if (e.toString().toLowerCase().contains('socket')) {
        message = 'Koneksi gagal. Periksa internet Anda.';
      }
      final nextProcessing = Set<String>.from(state.processingIds)
        ..remove(event.invitationId);
      emit(state.copyWith(
        status: InvitationStatus.failure,
        processingIds: nextProcessing,
        errorMessage: message,
      ));
    }
  }

  Future<void> _onAcceptInvitationByToken(
    AcceptInvitationByTokenPressed event,
    Emitter<InvitationState> emit,
  ) async {
    if (event.token.trim().isEmpty) {
      emit(state.copyWith(
        status: InvitationStatus.failure,
        errorMessage: 'Link undangan tidak valid.',
      ));
      return;
    }
    emit(state.copyWith(status: InvitationStatus.loading));
    try {
      await _acceptInvitationByToken(event.token.trim());
      if (emit.isDone || isClosed) return;
      emit(state.copyWith(
        status: InvitationStatus.actionSuccess,
        actionMessage: 'Berhasil bergabung ke workspace!',
      ));
    } catch (e, stackTrace) {
      if (emit.isDone || isClosed) return;
      Sentry.captureException(e, stackTrace: stackTrace);
      String message =
          'Gagal bergabung. Link mungkin tidak valid atau kedaluwarsa.';
      if (e.toString().toLowerCase().contains('socket')) {
        message = 'Koneksi gagal. Periksa internet Anda.';
      }
      emit(state.copyWith(
        status: InvitationStatus.failure,
        errorMessage: message,
      ));
    }
  }

  Future<void> _onDeclineInvitation(
    DeclineInvitationPressed event,
    Emitter<InvitationState> emit,
  ) async {
    if (state.processingIds.contains(event.invitationId)) return;
    emit(state.copyWith(
      processingIds: {...state.processingIds, event.invitationId},
      clearActionMessage: true,
    ));
    try {
      await _declineInvitation(event.invitationId);
      if (emit.isDone || isClosed) return;
      final updated = state.invitations
          .where((inv) => inv.id != event.invitationId)
          .toList();
      final nextProcessing = Set<String>.from(state.processingIds)
        ..remove(event.invitationId);
      emit(state.copyWith(
        status: InvitationStatus.actionSuccess,
        invitations: updated,
        processingIds: nextProcessing,
        actionMessage: 'Undangan ditolak.',
      ));
    } catch (e, stackTrace) {
      if (emit.isDone || isClosed) return;
      Sentry.captureException(e, stackTrace: stackTrace);
      String message = 'Gagal menolak undangan.';
      if (e.toString().toLowerCase().contains('socket')) {
        message = 'Koneksi gagal. Periksa internet Anda.';
      }
      final nextProcessing = Set<String>.from(state.processingIds)
        ..remove(event.invitationId);
      emit(state.copyWith(
        status: InvitationStatus.failure,
        processingIds: nextProcessing,
        errorMessage: message,
      ));
    }
  }
}