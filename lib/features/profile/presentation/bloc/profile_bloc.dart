import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/user_portfolio.dart';
import '../../domain/repositories/profile_repository.dart';
import 'profile_event.dart';
import 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final ProfileRepository repository;

  ProfileBloc({required this.repository}) : super(const ProfileState()) {
    on<LoadMyProfile>(_onLoadMyProfile, transformer: sequential());
    on<UpdateMyProfileEvent>(_onUpdateMyProfile, transformer: sequential());
    on<CreatePortfolioEvent>(_onCreatePortfolio, transformer: sequential());
    on<UpdatePortfolioEvent>(_onUpdatePortfolio, transformer: sequential());
    on<DeletePortfolioEvent>(_onDeletePortfolio, transformer: sequential());
    // Like diproses concurrent agar like beberapa postingan berbeda tidak saling menunggu,
    // sementara spam like pada postingan yang sama dicegah oleh likingPortfolioIds.
    on<TogglePortfolioLikeEvent>(_onToggleLike, transformer: concurrent());
  }

  Future<void> _onLoadMyProfile(
    LoadMyProfile event,
    Emitter<ProfileState> emit,
  ) async {
    if (state.user == null) {
      emit(state.copyWith(status: ProfileStatus.loading, clearMessages: true));
    } else {
      emit(state.copyWith(clearMessages: true));
    }

    try {
      final data =
          await repository.getMyProfile(forceRefresh: event.forceRefresh);
      emit(state.copyWith(
        status: ProfileStatus.loaded,
        user: data.user,
        portfolios: data.portfolios,
        clearMessages: true,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: state.user == null ? ProfileStatus.failure : ProfileStatus.loaded,
        errorMessage: 'Gagal memuat profil: ${_cleanError(e)}',
      ));
    } finally {
      if (event.completer != null && !event.completer!.isCompleted) {
        event.completer!.complete();
      }
    }
  }

  Future<void> _onUpdateMyProfile(
    UpdateMyProfileEvent event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(status: ProfileStatus.submitting, clearMessages: true));
    try {
      final updatedUser = await repository.updateMyProfile(
        fullName: event.fullName,
        username: event.username,
        bio: event.bio,
        interests: event.interests,
        newAvatarFile: event.newAvatarFile,
      );

      final updatedPortfolios = state.portfolios
          .map(
            (p) => p.copyWith(
              authorName: updatedUser.fullName,
              authorUsername: updatedUser.username,
              authorAvatarUrl: updatedUser.profileUrl,
            ),
          )
          .toList();

      emit(state.copyWith(
        status: ProfileStatus.loaded,
        user: updatedUser,
        portfolios: updatedPortfolios,
        successMessage: 'Profil berhasil diperbarui.',
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ProfileStatus.loaded,
        errorMessage: 'Gagal memperbarui profil: ${_cleanError(e)}',
      ));
    }
  }

  Future<void> _onCreatePortfolio(
    CreatePortfolioEvent event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(status: ProfileStatus.submitting, clearMessages: true));
    try {
      final created = await repository.createPortfolio(
        title: event.title,
        description: event.description,
        imageFiles: event.imageFiles,
      );
      emit(state.copyWith(
        status: ProfileStatus.loaded,
        portfolios: [created, ...state.portfolios],
        successMessage: 'Portfolio berhasil disimpan.',
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ProfileStatus.loaded,
        errorMessage: 'Gagal menyimpan portfolio: ${_cleanError(e)}',
      ));
    }
  }

  Future<void> _onUpdatePortfolio(
    UpdatePortfolioEvent event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(status: ProfileStatus.submitting, clearMessages: true));
    try {
      final updated = await repository.updatePortfolio(
        existing: event.existing,
        title: event.title,
        description: event.description,
        keptImageUrls: event.keptImageUrls,
        newImageFiles: event.newImageFiles,
      );

      final list = state.portfolios
          .map((p) => p.id == updated.id ? updated : p)
          .toList();

      emit(state.copyWith(
        status: ProfileStatus.loaded,
        portfolios: list,
        successMessage: 'Portfolio berhasil diperbarui.',
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ProfileStatus.loaded,
        errorMessage: 'Gagal memperbarui portfolio: ${_cleanError(e)}',
      ));
    }
  }

  Future<void> _onDeletePortfolio(
    DeletePortfolioEvent event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(status: ProfileStatus.submitting, clearMessages: true));
    try {
      await repository.deletePortfolio(event.portfolio);
      final remaining =
          state.portfolios.where((p) => p.id != event.portfolio.id).toList();
      emit(state.copyWith(
        status: ProfileStatus.loaded,
        portfolios: remaining,
        successMessage: 'Portfolio berhasil dihapus.',
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ProfileStatus.loaded,
        errorMessage: 'Gagal menghapus portfolio: ${_cleanError(e)}',
      ));
    }
  }

  Future<void> _onToggleLike(
    TogglePortfolioLikeEvent event,
    Emitter<ProfileState> emit,
  ) async {
    final index =
        state.portfolios.indexWhere((p) => p.id == event.portfolioId);
    if (index == -1) return;
    if (state.likingPortfolioIds.contains(event.portfolioId)) return;

    final target = state.portfolios[index];

    final nextLiked = !target.isLikedByMe;
    final nextCount =
        (target.likeCount + (nextLiked ? 1 : -1)).clamp(0, 1 << 30);

    final optimisticList = List<UserPortfolio>.from(state.portfolios);
    optimisticList[index] = target.copyWith(
      isLikedByMe: nextLiked,
      likeCount: nextCount,
    );

    final nextLiking = Set<String>.from(state.likingPortfolioIds)
      ..add(event.portfolioId);

    emit(state.copyWith(
      portfolios: optimisticList,
      likingPortfolioIds: nextLiking,
      clearMessages: true,
    ));

    try {
      await repository.togglePortfolioLike(
        portfolioId: target.id,
        currentlyLiked: target.isLikedByMe,
      );
      final doneLiking = Set<String>.from(state.likingPortfolioIds)
        ..remove(event.portfolioId);
      emit(state.copyWith(likingPortfolioIds: doneLiking));
    } catch (e) {
      // Rollback hanya field like pada item yang gagal agar tidak menimpa edit terbaru
      final rolledBack = state.portfolios
          .map(
            (p) => p.id == target.id
                ? p.copyWith(
                    isLikedByMe: target.isLikedByMe,
                    likeCount: target.likeCount,
                  )
                : p,
          )
          .toList();
      final doneLiking = Set<String>.from(state.likingPortfolioIds)
        ..remove(event.portfolioId);
      emit(state.copyWith(
        portfolios: rolledBack,
        likingPortfolioIds: doneLiking,
        errorMessage: 'Gagal memperbarui like: ${_cleanError(e)}',
      ));
    }
  }

  String _cleanError(Object e) {
    return e.toString().replaceFirst('Exception: ', '');
  }
}
