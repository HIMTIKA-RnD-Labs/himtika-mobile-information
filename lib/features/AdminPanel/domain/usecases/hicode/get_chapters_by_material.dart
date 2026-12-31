import 'package:himtika_mobile_information/features/AdminPanel/domain/entities/hicode_chapter.dart';
import 'package:himtika_mobile_information/features/AdminPanel/domain/repositories/hicode_management_repository.dart';

class GetChaptersByMaterial {
  final HiCodeManagementRepository repository;

  GetChaptersByMaterial(this.repository);

  Future<List<HiCodeChapter>> call(String materialId) {
    return repository.getChaptersByMaterial(materialId);
  }
}