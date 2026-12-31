import '../../domain/entities/user_portfolio.dart';

class UserPortfolioModel extends UserPortfolio {
  const UserPortfolioModel({
    required super.id,
    required super.userId,
    required super.authorName,
    required super.authorUsername,
    super.authorAvatarUrl,
    required super.title,
    required super.description,
    super.imageUrls = const [],
    super.likeCount = 0,
    super.isLikedByMe = false,
    required super.createdAt,
    super.updatedAt,
  });

  factory UserPortfolioModel.fromMap(
    Map<String, dynamic> map, {
    String? currentUserId,
    String? fallbackAuthorName,
    String? fallbackAuthorUsername,
    String? fallbackAuthorAvatarUrl,
  }) {
    final userMap = map['users'] is Map
        ? Map<String, dynamic>.from(map['users'] as Map)
        : null;

    final rawImages = map['image_urls'];
    final List<String> imageUrls = rawImages is List
        ? rawImages
            .map((e) => e?.toString().trim() ?? '')
            .where((e) => e.isNotEmpty)
            .toList()
        : const [];

    final rawLikes = map['user_portfolio_likes'];
    int likeCount = 0;
    bool isLikedByMe = false;
    if (rawLikes is List) {
      likeCount = rawLikes.length;
      if (currentUserId != null && currentUserId.isNotEmpty) {
        isLikedByMe = rawLikes.any(
          (item) => item is Map && item['user_id']?.toString() == currentUserId,
        );
      }
    }

    final createdAtRaw = map['created_at']?.toString();
    final updatedAtRaw = map['updated_at']?.toString();

    return UserPortfolioModel(
      id: map['id']?.toString() ?? '',
      userId: map['user_id']?.toString() ?? '',
      authorName: userMap?['full_name']?.toString() ??
          fallbackAuthorName ??
          'Pengguna HIMFO',
      authorUsername: userMap?['username']?.toString() ??
          fallbackAuthorUsername ??
          '',
      authorAvatarUrl:
          userMap?['profile_url']?.toString() ?? fallbackAuthorAvatarUrl,
      title: map['title']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      imageUrls: imageUrls,
      likeCount: likeCount,
      isLikedByMe: isLikedByMe,
      createdAt: (createdAtRaw != null ? DateTime.tryParse(createdAtRaw) : null)
              ?.toLocal() ??
          DateTime.now(),
      updatedAt: (updatedAtRaw != null ? DateTime.tryParse(updatedAtRaw) : null)
          ?.toLocal(),
    );
  }
}
