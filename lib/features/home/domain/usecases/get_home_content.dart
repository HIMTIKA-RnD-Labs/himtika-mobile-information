import '../repositories/home_repository.dart';
import '../entities/home_banner.dart';
import '../entities/division.dart';

class GetHomeContent {
  final HomeRepository repository;

  GetHomeContent(this.repository);

  Future<(List<HomeBanner>, List<Division>)> call() async {
    final results = await Future.wait([
      repository.getHomeBanners(),
      repository.getDivisions(),
    ]);
    return (
      results[0] as List<HomeBanner>,
      results[1] as List<Division>,
    );
  }
}