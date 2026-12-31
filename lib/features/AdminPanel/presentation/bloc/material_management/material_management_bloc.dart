import 'dart:io';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:himtika_mobile_information/features/AdminPanel/domain/entities/admin_hicode_material.dart';
import 'package:himtika_mobile_information/features/AdminPanel/domain/usecases/hicode/create_hicode_material.dart';
import 'package:himtika_mobile_information/features/AdminPanel/domain/usecases/hicode/get_admin_hicode_materials.dart';
import 'package:himtika_mobile_information/features/AdminPanel/domain/usecases/hicode/get_hicode_categories.dart';
import 'package:himtika_mobile_information/features/AdminPanel/domain/usecases/hicode/delete_hicode_material.dart';
import 'package:himtika_mobile_information/features/AdminPanel/domain/usecases/hicode/update_hicode_material.dart';
import 'package:himtika_mobile_information/features/hicode/domain/entities/hicode_category.dart';

part 'material_management_event.dart';
part 'material_management_state.dart';

class MaterialManagementBloc
    extends Bloc<MaterialManagementEvent, MaterialManagementState> {
  final GetAdminHiCodeMaterials _getAdminHiCodeMaterials;
  final CreateHiCodeMaterial _createHiCodeMaterial;
  final GetHiCodeCategories _getHiCodeCategories;
  final DeleteHiCodeMaterial _deleteHiCodeMaterial;
  final UpdateHiCodeMaterial _updateHiCodeMaterial;

  MaterialManagementBloc({
    required GetAdminHiCodeMaterials getAdminHiCodeMaterials,
    required CreateHiCodeMaterial createHiCodeMaterial,
    required GetHiCodeCategories getHiCodeCategories,
    required DeleteHiCodeMaterial deleteHiCodeMaterial,
    required UpdateHiCodeMaterial updateHiCodeMaterial,
  })  : _getAdminHiCodeMaterials = getAdminHiCodeMaterials,
        _createHiCodeMaterial = createHiCodeMaterial,
        _getHiCodeCategories = getHiCodeCategories,
        _deleteHiCodeMaterial = deleteHiCodeMaterial,
        _updateHiCodeMaterial = updateHiCodeMaterial,
        super(const MaterialManagementState()) {
    on<LoadAdminMaterials>(_onLoadAdminMaterials, transformer: restartable());
    on<MaterialCategoryFilterChanged>(_onCategoryFilterChanged);
    on<AddMaterialSubmitted>(_onAddMaterial, transformer: sequential());
    on<DeleteMaterialPressed>(_onDeleteMaterial, transformer: sequential());
    on<UpdateMaterialSubmitted>(_onUpdateMaterial, transformer: sequential());
  }

  void _onCategoryFilterChanged(
    MaterialCategoryFilterChanged event,
    Emitter<MaterialManagementState> emit,
  ) {
    emit(state.copyWith(
      selectedCategoryId: event.categoryId,
      clearCategoryFilter: event.categoryId == null,
    ));
  }

  Future<void> _onLoadAdminMaterials(
      LoadAdminMaterials event, Emitter<MaterialManagementState> emit) async {
    emit(state.copyWith(status: MaterialManagementStatus.loading));
    try {
      final materialsFuture = _getAdminHiCodeMaterials();
      final categoriesFuture = _getHiCodeCategories();

      final results = await Future.wait([materialsFuture, categoriesFuture]);
      if (emit.isDone || isClosed) return;

      final materials = results[0] as List<AdminHiCodeMaterial>;
      final categories = results[1] as List<HiCodeCategory>;

      emit(state.copyWith(
        status: MaterialManagementStatus.success,
        materials: materials,
        categories: categories,
      ));
    } catch (e) {
      if (emit.isDone || isClosed) return;
      emit(state.copyWith(
        status: MaterialManagementStatus.failure,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      ));
    }
  }

  Future<void> _reloadMaterialsOnly(
    Emitter<MaterialManagementState> emit,
  ) async {
    if (state.categories.isEmpty) {
      add(LoadAdminMaterials());
      return;
    }
    final materials = await _getAdminHiCodeMaterials();
    if (emit.isDone || isClosed) return;
    emit(state.copyWith(
      status: MaterialManagementStatus.success,
      materials: materials,
    ));
  }

  Future<void> _onAddMaterial(
      AddMaterialSubmitted event, Emitter<MaterialManagementState> emit) async {
    emit(state.copyWith(status: MaterialManagementStatus.loading));
    try {
      await _createHiCodeMaterial(
        categoryId: event.categoryId,
        title: event.title,
        description: event.description,
        imageFile: event.imageFile,
        borderColor: event.borderColor,
        order: event.order,
      );
      if (emit.isDone || isClosed) return;
      await _reloadMaterialsOnly(emit);
    } catch (e) {
      if (emit.isDone || isClosed) return;
      emit(state.copyWith(
        status: MaterialManagementStatus.failure,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      ));
      emit(state.copyWith(status: MaterialManagementStatus.success));
    }
  }

  Future<void> _onDeleteMaterial(
      DeleteMaterialPressed event, Emitter<MaterialManagementState> emit) async {
    emit(state.copyWith(status: MaterialManagementStatus.loading));
    try {
      await _deleteHiCodeMaterial(id: event.id);
      if (emit.isDone || isClosed) return;
      await _reloadMaterialsOnly(emit);
    } catch (e) {
      if (emit.isDone || isClosed) return;
      emit(state.copyWith(
        status: MaterialManagementStatus.failure,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      ));
      emit(state.copyWith(status: MaterialManagementStatus.success));
    }
  }

  Future<void> _onUpdateMaterial(UpdateMaterialSubmitted event,
      Emitter<MaterialManagementState> emit) async {
    emit(state.copyWith(status: MaterialManagementStatus.loading));
    try {
      await _updateHiCodeMaterial(
        id: event.id,
        categoryId: event.categoryId,
        title: event.title,
        description: event.description,
        imageFile: event.imageFile,
        borderColor: event.borderColor,
        order: event.order,
      );
      if (emit.isDone || isClosed) return;
      await _reloadMaterialsOnly(emit);
    } catch (e) {
      if (emit.isDone || isClosed) return;
      emit(state.copyWith(
        status: MaterialManagementStatus.failure,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      ));
      emit(state.copyWith(status: MaterialManagementStatus.success));
    }
  }
}
