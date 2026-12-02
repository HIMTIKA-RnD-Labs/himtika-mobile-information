import '../entities/hicode_category_detail.dart';
import '../repositories/hicode_repository.dart';

class GetCategoryDetailData {
  final HiCodeRepository repository;

  GetCategoryDetailData(this.repository);

  Future<HiCodeCategoryDetail> call(String categoryId) {
    return repository.getCategoryDetailData(categoryId);
  }
}
