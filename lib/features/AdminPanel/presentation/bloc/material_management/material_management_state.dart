part of 'material_management_bloc.dart';

enum MaterialManagementStatus { initial, loading, success, failure }

class MaterialManagementState extends Equatable {
  final MaterialManagementStatus status;
  final List<AdminHiCodeMaterial> materials;
  final List<HiCodeCategory> categories;
  final String? selectedCategoryId;
  final String? errorMessage;

  const MaterialManagementState({
    this.status = MaterialManagementStatus.initial,
    this.materials = const [],
    this.categories = const [],
    this.selectedCategoryId,
    this.errorMessage,
  });

  List<AdminHiCodeMaterial> get filteredMaterials {
    if (selectedCategoryId == null || selectedCategoryId!.isEmpty) {
      return materials;
    }
    return materials
        .where((m) => m.categoryId == selectedCategoryId)
        .toList();
  }

  MaterialManagementState copyWith({
    MaterialManagementStatus? status,
    List<AdminHiCodeMaterial>? materials,
    List<HiCodeCategory>? categories,
    String? selectedCategoryId,
    bool clearCategoryFilter = false,
    String? errorMessage,
  }) {
    return MaterialManagementState(
      status: status ?? this.status,
      materials: materials ?? this.materials,
      categories: categories ?? this.categories,
      selectedCategoryId: clearCategoryFilter
          ? null
          : (selectedCategoryId ?? this.selectedCategoryId),
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props =>
      [status, materials, categories, selectedCategoryId, errorMessage];
}
