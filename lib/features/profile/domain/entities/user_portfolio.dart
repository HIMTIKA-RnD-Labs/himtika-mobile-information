import 'package:equatable/equatable.dart';

class UserPortfolio extends Equatable {
  final String id;
  final String userId;
  final String authorName;
  final String authorUsername;
  final String? authorAvatarUrl;
  final String title;
  final String description;
  final List<String> imageUrls;
  final int likeCount;
  final bool isLikedByMe;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const UserPortfolio({
    required this.id,
    required this.userId,
    required this.authorName,
    required this.authorUsername,
    this.authorAvatarUrl,
    required this.title,
    required this.description,
    this.imageUrls = const [],
    this.likeCount = 0,
    this.isLikedByMe = false,
    required this.createdAt,
    this.updatedAt,
  });

  String get shareUrl => 'https://himtika.cs.unsika.ac.id/portfolio/$id';

  String get shareText {
    final desc = description.trim();
    final preview = desc.length > 120 ? '${desc.substring(0, 117)}...' : desc;
    final buffer = StringBuffer()
      ..writeln('$title — karya $authorName di HIMFO');
    if (preview.isNotEmpty) {
      buffer.writeln(preview);
    }
    buffer.write(shareUrl);
    return buffer.toString();
  }

  UserPortfolio copyWith({
    String? id,
    String? userId,
    String? authorName,
    String? authorUsername,
    String? authorAvatarUrl,
    String? title,
    String? description,
    List<String>? imageUrls,
    int? likeCount,
    bool? isLikedByMe,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserPortfolio(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      authorName: authorName ?? this.authorName,
      authorUsername: authorUsername ?? this.authorUsername,
      authorAvatarUrl: authorAvatarUrl ?? this.authorAvatarUrl,
      title: title ?? this.title,
      description: description ?? this.description,
      imageUrls: imageUrls ?? this.imageUrls,
      likeCount: likeCount ?? this.likeCount,
      isLikedByMe: isLikedByMe ?? this.isLikedByMe,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        authorName,
        authorUsername,
        authorAvatarUrl,
        title,
        description,
        imageUrls,
        likeCount,
        isLikedByMe,
        createdAt,
        updatedAt,
      ];
}
