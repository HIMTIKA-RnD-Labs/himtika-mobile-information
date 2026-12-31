import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:himtika_mobile_information/features/auth/domain/entities/user.dart';
import 'package:himtika_mobile_information/features/roles/domain/entities/role.dart';
import '../../../domain/usecases/invite_by_role.dart';
import '../../../domain/usecases/create_invitation_link.dart';
import '../../../domain/usecases/invite_user_to_workspace.dart';
import '../../../domain/usecases/search_users.dart';

part 'share_workspace_event.dart';
part 'share_workspace_state.dart';

class ShareWorkspaceBloc extends Bloc<ShareWorkspaceEvent, ShareWorkspaceState> {
  final InviteUserToWorkspace _inviteUserToWorkspace;
  final SearchUsers _searchUsers;
  final CreateInvitationLink _createInvitationLink;
  final InviteByRole _inviteByRole;

  static const Duration _searchDebounceDuration = Duration(milliseconds: 350);

  ShareWorkspaceBloc({
    required InviteUserToWorkspace inviteUserToWorkspace,
    required SearchUsers searchUsers,
    required CreateInvitationLink createInvitationLink,
    required InviteByRole inviteByRole,
  })  : _inviteUserToWorkspace = inviteUserToWorkspace,
        _searchUsers = searchUsers,
        _createInvitationLink = createInvitationLink,
        _inviteByRole = inviteByRole,
        super(const ShareWorkspaceState()) {
    on<SearchUserChanged>(
      _onSearchUserChanged,
      transformer: restartable(),
    );
    on<InviteUserSubmitted>(_onInviteUserSubmitted, transformer: droppable());
    on<CreateAndCopyInvitationLink>(_onCreateAndCopyLink, transformer: droppable());
    on<ClearSearch>(_onClearSearch);
    on<InviteByRoleSubmitted>(_onInviteByRoleSubmitted, transformer: droppable());
  }

  Future<void> _onSearchUserChanged(
    SearchUserChanged event,
    Emitter<ShareWorkspaceState> emit,
  ) async {
    final trimmedQuery = event.query.trim();
    if (trimmedQuery.isEmpty) {
      emit(state.copyWith(
        searchResults: const [],
        searchStatus: SearchStatus.initial,
      ));
      return;
    }

    await Future<void>.delayed(_searchDebounceDuration);
    if (emit.isDone) return;

    emit(state.copyWith(searchStatus: SearchStatus.loading));
    try {
      final users = await _searchUsers(trimmedQuery);
      if (emit.isDone) return;
      emit(state.copyWith(
        searchStatus: SearchStatus.loaded,
        searchResults: users,
      ));
    } catch (e, stackTrace) {
      Sentry.captureException(e, stackTrace: stackTrace);
      String message = 'Gagal mencari pengguna.';
      if (e.toString().toLowerCase().contains('socket')) {
        message = 'Koneksi gagal. Periksa internet Anda.';
      }
      if (!emit.isDone && !isClosed) {
        emit(state.copyWith(
          searchStatus: SearchStatus.failure,
          searchResults: const [],
          searchErrorMessage: message,
        ));
      }
    }
  }

  void _onClearSearch(ClearSearch event, Emitter<ShareWorkspaceState> emit) {
    emit(state.copyWith(
      searchResults: const [],
      searchStatus: SearchStatus.initial,
    ));
  }

  Future<void> _onInviteUserSubmitted(
      InviteUserSubmitted event, Emitter<ShareWorkspaceState> emit) async {
    emit(state.copyWith(
      shareStatus: ShareStatus.loading,
      clearShareError: true,
      clearShareSuccess: true,
    ));
    try {
      await _inviteUserToWorkspace(
        workspaceId: event.workspaceId,
        inviteeEmail: event.email,
        role: event.role,
      );
      if (emit.isDone || isClosed) return;
      emit(state.copyWith(
        shareStatus: ShareStatus.success,
        shareSuccessMessage: 'Undangan berhasil dikirim!',
      ));
    } catch (e, stackTrace) {
      if (emit.isDone || isClosed) return;
      Sentry.captureException(e, stackTrace: stackTrace);
      String message = e.toString().replaceFirst('Exception: ', '');
      if (e.toString().toLowerCase().contains('socket')) {
        message = 'Koneksi gagal. Periksa internet Anda.';
      } else if (!message.contains('email tidak valid') &&
          !message.contains('tidak ditemukan') &&
          !message.contains('diri sendiri')) {
        message = 'Gagal mengirim undangan. Coba lagi nanti.';
      }
      emit(state.copyWith(
        shareStatus: ShareStatus.failure,
        shareErrorMessage: message,
      ));
    }
    if (!emit.isDone && !isClosed) {
      emit(state.copyWith(shareStatus: ShareStatus.initial));
    }
  }

  Future<void> _onCreateAndCopyLink(
      CreateAndCopyInvitationLink event, Emitter<ShareWorkspaceState> emit) async {
    emit(state.copyWith(
      shareStatus: ShareStatus.loading,
      clearShareError: true,
      clearShareSuccess: true,
    ));
    try {
      final token = await _createInvitationLink(
        workspaceId: event.workspaceId,
        role: event.role,
      );
      final link = 'https://himtika.cs.unsika.ac.id/join-workspace?token=$token';
      await Clipboard.setData(ClipboardData(text: link));
      if (emit.isDone || isClosed) return;
      emit(state.copyWith(
        shareStatus: ShareStatus.success,
        shareSuccessMessage: 'Link undangan berhasil disalin!',
      ));
    } catch (e, stackTrace) {
      if (emit.isDone || isClosed) return;
      Sentry.captureException(e, stackTrace: stackTrace);
      String message = 'Gagal membuat link undangan.';
      if (e.toString().toLowerCase().contains('socket')) {
        message = 'Koneksi gagal. Periksa internet Anda.';
      }
      emit(state.copyWith(
        shareStatus: ShareStatus.failure,
        shareErrorMessage: message,
      ));
    }
    if (!emit.isDone && !isClosed) {
      emit(state.copyWith(shareStatus: ShareStatus.initial));
    }
  }

  Future<void> _onInviteByRoleSubmitted(
    InviteByRoleSubmitted event,
    Emitter<ShareWorkspaceState> emit,
  ) async {
    emit(state.copyWith(
      shareStatus: ShareStatus.loading,
      clearShareError: true,
      clearShareSuccess: true,
    ));
    try {
      await _inviteByRole(
        workspaceId: event.workspaceId,
        targetRoles: event.targetRoles,
        roleToGrant: event.roleToGrant,
      );
      if (emit.isDone || isClosed) return;
      emit(state.copyWith(
        shareStatus: ShareStatus.success,
        shareSuccessMessage: 'Undangan berbasis role berhasil dikirim!',
      ));
    } catch (e, stackTrace) {
      if (emit.isDone || isClosed) return;
      Sentry.captureException(e, stackTrace: stackTrace);
      String message = e.toString().replaceFirst('Exception: ', '');
      if (e.toString().toLowerCase().contains('socket')) {
        message = 'Koneksi gagal. Periksa internet Anda.';
      } else if (!message.contains('Kelas') &&
          !message.contains('minimal satu role')) {
        message = 'Gagal membagikan ke role. Coba lagi nanti.';
      }
      emit(state.copyWith(
        shareStatus: ShareStatus.failure,
        shareErrorMessage: message,
      ));
    }
    if (!emit.isDone && !isClosed) {
      emit(state.copyWith(shareStatus: ShareStatus.initial));
    }
  }
}