import 'package:himtika_mobile_information/features/AdminPanel/domain/entities/admin_hicode_material.dart';
import 'package:himtika_mobile_information/features/AdminPanel/domain/repositories/hicode_management_repository.dart';

class GetAdminHiCodeMaterials {
  final HiCodeManagementRepository repository;
  GetAdminHiCodeMaterials(this.repository);

  Future<List<AdminHiCodeMaterial>> call({String? categoryId}) {
    return repository.getAdminMaterials(categoryId: categoryId);
  }
}
