import 'package:himtika_mobile_information/features/hicode/domain/entities/hicode_resume_data.dart';
import '../entities/home_banner.dart';
import '../entities/division.dart';

abstract class HomeRepository {
  Future<List<HomeBanner>> getHomeBanners();
  Future<List<Division>> getDivisions();
  Future<HiCodeResumeData?> getLatestHiCodeResume(String userId);
}