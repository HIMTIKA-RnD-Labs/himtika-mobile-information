part of 'category_management_bloc.dart';

abstract class CategoryManagementEvent extends Equatable {
  const CategoryManagementEvent();
  @override
  List<Object?> get props => [];
}

class LoadCategories extends CategoryManagementEvent {}

class AddCategorySubmitted extends CategoryManagementEvent {
  final String name;
  final File? iconFile;
  final String shortName;
  final String description;
  final String borderColor;
  final int? order;

  const AddCategorySubmitted({
    required this.name,
    this.iconFile,
    this.shortName = '',
    this.description = '',
    this.borderColor = '#0175C8',
    this.order,
  });

  @override
  List<Object?> get props =>
      [name, iconFile, shortName, description, borderColor, order];
}

class UpdateCategorySubmitted extends CategoryManagementEvent {
  final String id;
  final String name;
  final File? iconFile;
  final String? shortName;
  final String? description;
  final String? borderColor;
  final int? order;

  const UpdateCategorySubmitted({
    required this.id,
    required this.name,
    this.iconFile,
    this.shortName,
    this.description,
    this.borderColor,
    this.order,
  });

  @override
  List<Object?> get props =>
      [id, name, iconFile, shortName, description, borderColor, order];
}

class DeleteCategoryPressed extends CategoryManagementEvent {
  final String id;
  const DeleteCategoryPressed({required this.id});
  @override
  List<Object?> get props => [id];
}
