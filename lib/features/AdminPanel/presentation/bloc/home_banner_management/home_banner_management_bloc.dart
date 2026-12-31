import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:himtika_mobile_information/features/home/domain/entities/home_banner.dart';
import '../../../domain/repositories/home_banner_management_repository.dart';
import 'home_banner_management_event.dart';
import 'home_banner_management_state.dart';

class HomeBannerManagementBloc
    extends Bloc<HomeBannerManagementEvent, HomeBannerManagementState> {
  final HomeBannerManagementRepository repository;

  HomeBannerManagementBloc({required this.repository})
      : super(const HomeBannerManagementState()) {
    // Gunakan sequential() untuk semua event agar mutasi/fetch tidak saling balapan (race condition)
    on<HomeBannerManagementEvent>(
      (event, emit) async {
        if (event is FetchHomeBanners) {
          await _onFetchBanners(event, emit);
        } else if (event is CreateHomeBannerEvent) {
          await _onCreateBanner(event, emit);
        } else if (event is UpdateHomeBannerEvent) {
          await _onUpdateBanner(event, emit);
        } else if (event is DeleteHomeBannerEvent) {
          await _onDeleteBanner(event, emit);
        } else if (event is MoveHomeBannerEvent) {
          await _onMoveBanner(event, emit);
        }
      },
      transformer: sequential(),
    );
  }

  Future<void> _onFetchBanners(
    FetchHomeBanners event,
    Emitter<HomeBannerManagementState> emit,
  ) async {
    emit(state.copyWith(
      status: HomeBannerManagementStatus.loading,
      clearMessages: true,
    ));
    try {
      final banners = await repository.getBanners();
      emit(state.copyWith(
        status: HomeBannerManagementStatus.loaded,
        banners: banners,
        clearMessages: true,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: HomeBannerManagementStatus.failure,
        errorMessage: 'Gagal memuat banner: ${_cleanError(e)}',
      ));
    } finally {
      if (event.completer != null && !event.completer!.isCompleted) {
        event.completer!.complete();
      }
    }
  }

  Future<void> _onCreateBanner(
    CreateHomeBannerEvent event,
    Emitter<HomeBannerManagementState> emit,
  ) async {
    emit(state.copyWith(
      status: HomeBannerManagementStatus.submitting,
      clearMessages: true,
    ));
    try {
      final nextOrder = state.banners.isEmpty
          ? 0
          : state.banners
                  .map((b) => b.order)
                  .reduce((a, b) => a > b ? a : b) +
              1;

      await repository.createBanner(
        imageFile: event.imageFile,
        title: event.title,
        subtitle: event.subtitle,
        linkUrl: event.linkUrl,
        order: nextOrder,
      );

      final refreshed = await repository.getBanners();
      emit(state.copyWith(
        status: HomeBannerManagementStatus.loaded,
        banners: refreshed,
        successMessage: 'Banner berhasil ditambahkan.',
      ));
    } catch (e) {
      emit(state.copyWith(
        status: HomeBannerManagementStatus.loaded,
        errorMessage: 'Gagal menambah banner: ${_cleanError(e)}',
      ));
    }
  }

  Future<void> _onUpdateBanner(
    UpdateHomeBannerEvent event,
    Emitter<HomeBannerManagementState> emit,
  ) async {
    emit(state.copyWith(
      status: HomeBannerManagementStatus.submitting,
      clearMessages: true,
    ));
    try {
      await repository.updateBanner(
        banner: event.banner,
        newImageFile: event.newImageFile,
      );

      final refreshed = await repository.getBanners();
      emit(state.copyWith(
        status: HomeBannerManagementStatus.loaded,
        banners: refreshed,
        successMessage: 'Banner berhasil diperbarui.',
      ));
    } catch (e) {
      emit(state.copyWith(
        status: HomeBannerManagementStatus.loaded,
        errorMessage: 'Gagal memperbarui banner: ${_cleanError(e)}',
      ));
    }
  }

  Future<void> _onDeleteBanner(
    DeleteHomeBannerEvent event,
    Emitter<HomeBannerManagementState> emit,
  ) async {
    emit(state.copyWith(
      status: HomeBannerManagementStatus.submitting,
      clearMessages: true,
    ));
    try {
      await repository.deleteBanner(event.banner);
      final refreshed = await repository.getBanners();
      emit(state.copyWith(
        status: HomeBannerManagementStatus.loaded,
        banners: refreshed,
        successMessage: 'Banner berhasil dihapus.',
      ));
    } catch (e) {
      emit(state.copyWith(
        status: HomeBannerManagementStatus.loaded,
        errorMessage: 'Gagal menghapus banner: ${_cleanError(e)}',
      ));
    }
  }

  Future<void> _onMoveBanner(
    MoveHomeBannerEvent event,
    Emitter<HomeBannerManagementState> emit,
  ) async {
    if (event.oldIndex < 0 ||
        event.oldIndex >= state.banners.length ||
        event.newIndex < 0 ||
        event.newIndex >= state.banners.length ||
        event.oldIndex == event.newIndex) {
      return;
    }

    final previousBanners = List<HomeBanner>.from(state.banners);
    final reordered = List<HomeBanner>.from(state.banners);
    final moved = reordered.removeAt(event.oldIndex);
    reordered.insert(event.newIndex, moved);

    final updatedOrderList = [
      for (int i = 0; i < reordered.length; i++)
        HomeBanner(
          id: reordered[i].id,
          title: reordered[i].title,
          imageUrl: reordered[i].imageUrl,
          order: i,
          subtitle: reordered[i].subtitle,
          linkUrl: reordered[i].linkUrl,
        ),
    ];

    emit(state.copyWith(
      status: HomeBannerManagementStatus.submitting,
      banners: updatedOrderList,
      clearMessages: true,
    ));

    try {
      await repository.reorderBanners(updatedOrderList);
      final refreshed = await repository.getBanners();
      emit(state.copyWith(
        status: HomeBannerManagementStatus.loaded,
        banners: refreshed,
        successMessage: 'Urutan banner diperbarui.',
      ));
    } catch (e) {
      emit(state.copyWith(
        status: HomeBannerManagementStatus.loaded,
        banners: previousBanners,
        errorMessage: 'Gagal mengubah urutan banner: ${_cleanError(e)}',
      ));
    }
  }

  String _cleanError(Object e) {
    return e.toString().replaceFirst('Exception: ', '');
  }
}
