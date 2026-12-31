import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:himtika_mobile_information/features/auth/domain/entities/user.dart';
import 'package:himtika_mobile_information/features/hicode/domain/entities/hicode_resume_data.dart';
import 'package:himtika_mobile_information/features/roles/domain/entities/role.dart';
import 'package:himtika_mobile_information/features/home/domain/entities/home_banner.dart';
import 'package:himtika_mobile_information/features/home/domain/entities/division.dart';
import 'package:himtika_mobile_information/features/auth/domain/usecases/get_current_user.dart';
import 'package:himtika_mobile_information/features/home/domain/repositories/home_repository.dart';
import 'package:himtika_mobile_information/features/home/domain/usecases/get_home_content.dart';
import 'package:himtika_mobile_information/features/roles/domain/usecases/get_my_roles.dart';
import 'home_event.dart';
import 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final GetCurrentUser _getCurrentUser;
  final GetMyRoles _getMyRoles;
  final GetHomeContent _getHomeContent;
  final HomeRepository? _homeRepository;

  HomeBloc({
    required GetCurrentUser getCurrentUser,
    required GetMyRoles getMyRoles,
    required GetHomeContent getHomeContent,
    HomeRepository? homeRepository,
  })  : _getCurrentUser = getCurrentUser,
        _getMyRoles = getMyRoles,
        _getHomeContent = getHomeContent,
        _homeRepository = homeRepository,
        super(const HomeState()) {
    on<LoadHomeData>(_onLoadHomeData, transformer: sequential());
    on<RefreshHiCodeResume>(_onRefreshHiCodeResume, transformer: sequential());
  }

  Future<void> _onRefreshHiCodeResume(
    RefreshHiCodeResume event,
    Emitter<HomeState> emit,
  ) async {
    final userId = state.currentUser?.id;
    if (userId == null || userId.isEmpty) return;
    final activeRepo = _homeRepository ?? _getHomeContent.repository;
    try {
      final resume = await activeRepo.getLatestHiCodeResume(userId);
      if (emit.isDone) return;
      emit(state.copyWith(
        hiCodeResume: resume,
        clearHiCodeResume: resume == null,
      ));
    } catch (_) {
      // Non-fatal: pertahankan resume sebelumnya
    }
  }

  Future<void> _onLoadHomeData(
      LoadHomeData event, Emitter<HomeState> emit) async {
    final bool isInitialLoad =
        state.currentUser == null && state.divisions.isEmpty;
    if (isInitialLoad) {
      emit(state.copyWith(isLoading: true, clearError: true));
    } else if (state.errorMessage != null) {
      emit(state.copyWith(clearError: true));
    }

    User? user = state.currentUser;
    List<Role> roles = state.currentUserRoles;
    bool isPengurus = state.isPengurus;
    List<HomeBanner> banners = state.banners;
    List<Division> divisions = state.divisions;
    bool userFailed = false;
    bool rolesFailed = false;
    bool contentFailed = false;

    Future<User?> fetchUser() async {
      try {
        return await _getCurrentUser();
      } catch (e, st) {
        userFailed = true;
        Sentry.captureException(e, stackTrace: st);
        return null;
      }
    }

    Future<List<Role>> fetchRoles() async {
      try {
        return await _getMyRoles();
      } catch (e, st) {
        rolesFailed = true;
        Sentry.captureException(e, stackTrace: st);
        return const <Role>[];
      }
    }

    Future<(List<HomeBanner>, List<Division>)?> fetchContent() async {
      try {
        return await _getHomeContent();
      } catch (e, st) {
        contentFailed = true;
        Sentry.captureException(e, stackTrace: st);
        return null;
      }
    }

    try {
      final results = await Future.wait<Object?>([
        fetchUser(),
        fetchRoles(),
        fetchContent(),
      ]);

      final fetchedUser = results[0] as User?;
      if (!userFailed && fetchedUser != null) {
        user = fetchedUser;
      }

      final fetchedRoles = results[1] as List<Role>;
      if (!rolesFailed) {
        roles = fetchedRoles;
        isPengurus = roles.any((role) => role.groupName == 'Pengurus');
      }

      final fetchedContent =
          results[2] as (List<HomeBanner>, List<Division>)?;
      if (!contentFailed && fetchedContent != null) {
        banners = fetchedContent.$1;
        divisions = fetchedContent.$2;
      }

      HiCodeResumeData? hiCodeResume = state.hiCodeResume;
      bool clearHiCodeResume = false;
      final activeRepo = _homeRepository ?? _getHomeContent.repository;
      if (user != null && user.id.isNotEmpty) {
        try {
          hiCodeResume = await activeRepo.getLatestHiCodeResume(user.id);
          clearHiCodeResume = hiCodeResume == null;
        } catch (_) {
          // Non-fatal: pertahankan state resume sebelumnya jika pembacaan gagal
        }
      }

      final bool hasFailure = userFailed || rolesFailed || contentFailed;

      emit(state.copyWith(
        isLoading: false,
        currentUser: user,
        isPengurus: isPengurus,
        banners: banners,
        divisions: divisions,
        currentUserRoles: roles,
        hiCodeResume: hiCodeResume,
        clearHiCodeResume: clearHiCodeResume,
        errorMessage: hasFailure
            ? 'Sebagian data gagal diperbarui. Periksa koneksi internet Anda.'
            : null,
        clearError: !hasFailure,
      ));
    } finally {
      if (event.completer != null && !event.completer!.isCompleted) {
        event.completer!.complete();
      }
    }
  }
}