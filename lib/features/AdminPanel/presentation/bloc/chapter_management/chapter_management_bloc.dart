import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:himtika_mobile_information/features/AdminPanel/domain/entities/hicode_chapter.dart';
import 'package:himtika_mobile_information/features/AdminPanel/domain/usecases/hicode/get_chapters_by_material.dart';
import 'package:himtika_mobile_information/features/AdminPanel/domain/usecases/hicode/create_hicode_chapter.dart';
import 'package:himtika_mobile_information/features/AdminPanel/domain/usecases/hicode/update_hicode_chapter.dart';
import 'package:himtika_mobile_information/features/AdminPanel/domain/usecases/hicode/delete_hicode_chapter.dart';
import 'package:himtika_mobile_information/features/AdminPanel/domain/usecases/hicode/reorder_hicode_chapters.dart';

part 'chapter_management_event.dart';
part 'chapter_management_state.dart';

class ChapterManagementBloc extends Bloc<ChapterManagementEvent, ChapterManagementState> {
  final GetChaptersByMaterial _getChaptersByMaterial;
  final CreateHiCodeChapter _createChapter;
  final UpdateHiCodeChapter _updateChapter;
  final DeleteHiCodeChapter _deleteChapter;
  final ReorderHiCodeChapters _reorderChapters;

  ChapterManagementBloc({
    required GetChaptersByMaterial getChaptersByMaterial,
    required CreateHiCodeChapter createChapter,
    required UpdateHiCodeChapter updateChapter,
    required DeleteHiCodeChapter deleteChapter,
    required ReorderHiCodeChapters reorderChapters,
  })  : _getChaptersByMaterial = getChaptersByMaterial,
        _createChapter = createChapter,
        _updateChapter = updateChapter,
        _deleteChapter = deleteChapter,
        _reorderChapters = reorderChapters,
        super(const ChapterManagementState()) {
    on<LoadChapters>(_onLoadChapters, transformer: restartable());
    on<AddChapterSubmitted>(_onAddChapter, transformer: sequential());
    on<UpdateChapterSubmitted>(_onUpdateChapter, transformer: sequential());
    on<DeleteChapterPressed>(_onDeleteChapter, transformer: sequential());
    on<ReorderChapters>(_onReorderChapters, transformer: sequential());
  }

  Future<void> _onLoadChapters(
    LoadChapters event,
    Emitter<ChapterManagementState> emit,
  ) async {
    emit(state.copyWith(status: ChapterManagementStatus.loading));
    try {
      final chapters = await _getChaptersByMaterial(event.materialId);
      if (emit.isDone || isClosed) return;
      emit(state.copyWith(
        status: ChapterManagementStatus.success,
        chapters: chapters,
        currentMaterialId: event.materialId,
      ));
    } catch (e) {
      if (emit.isDone || isClosed) return;
      emit(state.copyWith(
        status: ChapterManagementStatus.failure,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      ));
    }
  }

  Future<void> _onAddChapter(
    AddChapterSubmitted event,
    Emitter<ChapterManagementState> emit,
  ) async {
    // Cek null atau kosong sebelum kirim ke use case
    if (event.content == null || event.content!.isEmpty) {
       emit(state.copyWith(
          status: ChapterManagementStatus.failure,
          errorMessage: 'Konten chapter tidak boleh kosong.',
       ));
       // Revert ke success agar UI tidak stuck
       emit(state.copyWith(status: ChapterManagementStatus.success));
       return;
    }

    emit(state.copyWith(status: ChapterManagementStatus.loading)); // Gunakan loading atau submitting
    try {
      final nextOrder = state.chapters.length + 1;
      await _createChapter(
        materialId: event.materialId,
        title: event.title,
        content: event.content!, // <-- Kirim List<dynamic> (non-null)
        estimatedReadTime: event.estimatedReadTime,
        order: nextOrder,
        isQuizless: event.isQuizless,
      );
      add(LoadChapters(event.materialId)); // Refresh list
    } catch (e) {
      final errorMessage = e.toString().replaceFirst('Exception: ', '');
      emit(state.copyWith(status: ChapterManagementStatus.failure, errorMessage: errorMessage));
       // Revert ke success agar UI tidak stuck
       emit(state.copyWith(status: ChapterManagementStatus.success));
    }
  }

  Future<void> _onUpdateChapter(
    UpdateChapterSubmitted event,
    Emitter<ChapterManagementState> emit,
  ) async {
     // Cek null atau kosong JIKA content dikirim
    if (event.content != null && event.content!.isEmpty) {
       emit(state.copyWith(
          status: ChapterManagementStatus.failure,
          errorMessage: 'Konten chapter tidak boleh kosong jika diubah.',
       ));
       // Revert ke success agar UI tidak stuck
       emit(state.copyWith(status: ChapterManagementStatus.success));
       return;
    }

    emit(state.copyWith(status: ChapterManagementStatus.loading)); // Gunakan loading atau submitting
    try {
      await _updateChapter(
        id: event.id,
        title: event.title,
        content: event.content, // <-- Kirim List<dynamic>?
        estimatedReadTime: event.estimatedReadTime,
        order: event.order,
        isQuizless: event.isQuizless,
      );
       // Refresh list jika ada material ID tersimpan
       if (state.currentMaterialId != null) {
          add(LoadChapters(state.currentMaterialId!));
       } else {
         // Jika tidak ada material ID, setidaknya kembali ke success
         emit(state.copyWith(status: ChapterManagementStatus.success));
       }
    } catch (e) {
      final errorMessage = e.toString().replaceFirst('Exception: ', '');
      emit(state.copyWith(status: ChapterManagementStatus.failure, errorMessage: errorMessage));
      // Revert ke success agar UI tidak stuck
      emit(state.copyWith(status: ChapterManagementStatus.success));
    }
  }

  Future<void> _onDeleteChapter(
    DeleteChapterPressed event,
    Emitter<ChapterManagementState> emit,
  ) async {
    emit(state.copyWith(status: ChapterManagementStatus.loading));
    try {
      await _deleteChapter(id: event.id);
      if (emit.isDone || isClosed) return;
      if (state.currentMaterialId != null) {
        add(LoadChapters(state.currentMaterialId!));
      } else {
        emit(state.copyWith(status: ChapterManagementStatus.success));
      }
    } catch (e) {
      if (emit.isDone || isClosed) return;
      emit(state.copyWith(
        status: ChapterManagementStatus.failure,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      ));
      emit(state.copyWith(status: ChapterManagementStatus.success));
    }
  }

  Future<void> _onReorderChapters(
    ReorderChapters event,
    Emitter<ChapterManagementState> emit,
  ) async {
    if (event.oldIndex < 0 || event.oldIndex >= state.chapters.length) return;
    // 1. Simpan snapshot sebelum drag untuk rollback jika server gagal
    final List<HiCodeChapter> previousChapters = List.from(state.chapters);
    final List<HiCodeChapter> reorderedChapters = List.from(state.chapters);

    // 2. Lakukan logika pemindahan
    int newIndex = event.newIndex;
    if (event.oldIndex < newIndex) {
      newIndex -= 1;
    }
    if (newIndex < 0 || newIndex >= reorderedChapters.length) return;
    final HiCodeChapter item = reorderedChapters.removeAt(event.oldIndex);
    reorderedChapters.insert(newIndex, item);

    // 3. EMIT UI BARU (Optimistic Update)
    emit(state.copyWith(
      status: ChapterManagementStatus.success,
      chapters: reorderedChapters,
    ));

    // 4. Siapkan panggilan Server
    final List<String> sortedChapterIds =
        reorderedChapters.map((c) => c.id).toList();

    // 5. PANGGIL SERVER (di Latar Belakang)
    try {
      await _reorderChapters(event.materialId, sortedChapterIds);
      if (emit.isDone || isClosed) return;

      final chaptersFromDb = await _getChaptersByMaterial(event.materialId);
      if (emit.isDone || isClosed) return;
      emit(state.copyWith(
        status: ChapterManagementStatus.success,
        chapters: chaptersFromDb,
      ));
    } catch (e) {
      if (emit.isDone || isClosed) return;
      // 7. GAGAL: Tampilkan error dan kembalikan ke snapshot SEBELUM drag
      final errorMessage = e.toString().replaceFirst('Exception: ', '');
      emit(state.copyWith(
        status: ChapterManagementStatus.failure,
        errorMessage: errorMessage,
        chapters: previousChapters,
      ));
      emit(state.copyWith(status: ChapterManagementStatus.success));
    }
  }
}