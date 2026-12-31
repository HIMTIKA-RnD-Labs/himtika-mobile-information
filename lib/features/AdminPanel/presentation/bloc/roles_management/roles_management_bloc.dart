// AdminPanel/presentation/bloc/roles_management/roles_management_bloc.dart

import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:himtika_mobile_information/features/AdminPanel/domain/entities/admin_user.dart';
import 'package:himtika_mobile_information/features/AdminPanel/domain/usecases/get_all_roles_grouped.dart';
import 'package:himtika_mobile_information/features/AdminPanel/domain/usecases/get_assignable_roles.dart';
import 'package:himtika_mobile_information/features/AdminPanel/domain/usecases/search_admin_users.dart';
import 'package:himtika_mobile_information/features/AdminPanel/domain/usecases/update_user_roles.dart';
import 'package:himtika_mobile_information/features/roles/domain/entities/role.dart';
import 'roles_management_event.dart';
import 'roles_management_state.dart';

class RolesManagementBloc
    extends Bloc<RolesManagementEvent, RolesManagementState> {
  final SearchAdminUsers _searchAdminUsers;
  final GetAssignableRoles _getAssignableRoles;
  final UpdateUserRoles _updateUserRoles;
  final GetAllRolesGrouped _getAllRolesGrouped;

  RolesManagementBloc({
    required SearchAdminUsers searchAdminUsers,
    required GetAssignableRoles getAssignableRoles,
    required UpdateUserRoles updateUserRoles,
    required GetAllRolesGrouped getAllRolesGrouped,
  })  : _searchAdminUsers = searchAdminUsers,
        _getAssignableRoles = getAssignableRoles,
        _updateUserRoles = updateUserRoles,
        _getAllRolesGrouped = getAllRolesGrouped,
        super(const RolesManagementState()) {
    on<SearchUsersChanged>(_onSearchUsersChanged, transformer: restartable());
    on<LoadAllGroupedRoles>(_onLoadAllGroupedRoles, transformer: droppable());
    on<UpdateUserRolesSubmitted>(
      _onUpdateUserRolesSubmitted,
      transformer: sequential(),
    );
  }

  Future<void> _onSearchUsersChanged(
      SearchUsersChanged event, Emitter<RolesManagementState> emit) async {
    emit(state.copyWith(
      status: RolesManagementStatus.loading,
      currentQuery: event.query,
      currentScope: event.scope,
      clearError: true,
    ));
    try {
      if (state.assignableRoles.isEmpty) {
        final results = await Future.wait<dynamic>([
          _searchAdminUsers(event.query, event.scope),
          _getAssignableRoles(),
        ]);
        if (emit.isDone || isClosed) return;
        emit(state.copyWith(
          status: RolesManagementStatus.loaded,
          users: results[0] as List<AdminUser>,
          assignableRoles: results[1] as List<Role>,
        ));
      } else {
        final users = await _searchAdminUsers(event.query, event.scope);
        if (emit.isDone || isClosed) return;
        emit(state.copyWith(
          status: RolesManagementStatus.loaded,
          users: users,
        ));
      }
    } catch (e) {
      if (emit.isDone || isClosed) return;
      emit(state.copyWith(
        status: RolesManagementStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onLoadAllGroupedRoles(
      LoadAllGroupedRoles event, Emitter<RolesManagementState> emit) async {
    if (state.allGroupedRoles.isNotEmpty) return;
    emit(state.copyWith(isLoadingGroupedRoles: true, clearError: true));
    try {
      final groupedRoles = await _getAllRolesGrouped();
      if (emit.isDone || isClosed) return;
      emit(state.copyWith(
        isLoadingGroupedRoles: false,
        allGroupedRoles: groupedRoles,
      ));
    } catch (e) {
      if (emit.isDone || isClosed) return;
      emit(state.copyWith(
        isLoadingGroupedRoles: false,
        status: RolesManagementStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onUpdateUserRolesSubmitted(
      UpdateUserRolesSubmitted event, Emitter<RolesManagementState> emit) async {
    try {
      await _updateUserRoles(event.userId, event.roleIds);
      if (emit.isDone || isClosed) return;

      // Panggil callback untuk memicu refresh di UI lain
      event.onSuccess();

      // Muat ulang data dengan query & scope yang sedang aktif
      add(SearchUsersChanged(state.currentQuery, scope: state.currentScope));
    } catch (e) {
      if (emit.isDone || isClosed) return;
      emit(state.copyWith(
        status: RolesManagementStatus.failure,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      ));
    }
  }
}