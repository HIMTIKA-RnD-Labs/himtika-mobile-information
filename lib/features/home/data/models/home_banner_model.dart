import '../../domain/entities/home_banner.dart';

class HomeBannerModel extends HomeBanner {
  const HomeBannerModel({
    required super.id,
    required super.title,
    required super.imageUrl,
    required super.order,
    super.subtitle,
    super.linkUrl,
  });

  factory HomeBannerModel.fromMap(Map<String, dynamic> map) {
    return HomeBannerModel(
      id: map['id']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      imageUrl: map['image_url']?.toString() ?? '',
      order: (map['order'] as num?)?.toInt() ?? 0,
      subtitle: map['subtitle']?.toString(),
      linkUrl: map['link_url']?.toString(),
    );
  }
}