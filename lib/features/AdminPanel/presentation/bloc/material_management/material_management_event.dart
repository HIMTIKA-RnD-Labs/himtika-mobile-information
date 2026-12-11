part of 'material_management_bloc.dart';

abstract class MaterialManagementEvent extends Equatable {
  const MaterialManagementEvent();
  @override
  List<Object?> get props => [];
}

class LoadAdminMaterials extends MaterialManagementEvent {}

class MaterialCategoryFilterChanged extends MaterialManagementEvent {
  final String? categoryId;
  const MaterialCategoryFilterChanged(this.categoryId);

  @override
  List<Object?> get props => [categoryId];
}

class AddMaterialSubmitted extends MaterialManagementEvent {
  final String categoryId;
  final String title;
  final String description;
  final File? imageFile;
  final String borderColor;
  final int? order;

  const AddMaterialSubmitted({
    required this.categoryId,
    required this.title,
    required this.description,
    this.imageFile,
    required this.borderColor,
    this.order,
  });

  @override
  List<Object?> get props =>
      [categoryId, title, description, imageFile, borderColor, order];
}

class UpdateMaterialSubmitted extends MaterialManagementEvent {
  final String id;
  final String categoryId;
  final String title;
  final String description;
  final File? imageFile;
  final String borderColor;
  final int? order;

  const UpdateMaterialSubmitted({
    required this.id,
    required this.categoryId,
    required this.title,
    required this.description,
    this.imageFile,
    required this.borderColor,
    this.order,
  });

  @override
  List<Object?> get props =>
      [id, categoryId, title, description, imageFile, borderColor, order];
}

class DeleteMaterialPressed extends MaterialManagementEvent {
  final String id;
  const DeleteMaterialPressed({required this.id});

  @override
  List<Object?> get props => [id];
}
