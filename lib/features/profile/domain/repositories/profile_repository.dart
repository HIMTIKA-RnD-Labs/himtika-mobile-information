import 'dart:io';
import 'package:himtika_mobile_information/features/auth/domain/entities/user.dart';
import '../entities/user_portfolio.dart';
import '../entities/user_profile_data.dart';

abstract class ProfileRepository {
  Future<UserProfileData> getMyProfile({bool forceRefresh = false});

  Future<User> updateMyProfile({
    required String fullName,
    required String username,
    String? bio,
    required List<String> interests,
    File? newAvatarFile,
  });

  Future<UserPortfolio> createPortfolio({
    required String title,
    required String description,
    required List<File> imageFiles,
  });

  Future<UserPortfolio> updatePortfolio({
    required UserPortfolio existing,
    required String title,
    required String description,
    required List<String> keptImageUrls,
    required List<File> newImageFiles,
  });

  Future<void> deletePortfolio(UserPortfolio portfolio);

  /// Mengembalikan status like terbaru (`true` jika sekarang di-like).
  Future<bool> togglePortfolioLike({
    required String portfolioId,
    required bool currentlyLiked,
  });

  Future<UserPortfolio?> getPortfolioById(String portfolioId);
}
