import 'dart:async';
import 'dart:io';
import 'package:equatable/equatable.dart';
import 'package:himtika_mobile_information/features/home/domain/entities/home_banner.dart';

abstract class HomeBannerManagementEvent extends Equatable {
  const HomeBannerManagementEvent();

  @override
  List<Object?> get props => [];
}

class FetchHomeBanners extends HomeBannerManagementEvent {
  final Completer<void>? completer;

  const FetchHomeBanners({this.completer});
}

class CreateHomeBannerEvent extends HomeBannerManagementEvent {
  final File imageFile;
  final String title;
  final String? subtitle;
  final String? linkUrl;

  const CreateHomeBannerEvent({
    required this.imageFile,
    this.title = '',
    this.subtitle,
    this.linkUrl,
  });

  @override
  List<Object?> get props => [imageFile.path, title, subtitle, linkUrl];
}

class UpdateHomeBannerEvent extends HomeBannerManagementEvent {
  final HomeBanner banner;
  final File? newImageFile;

  const UpdateHomeBannerEvent({
    required this.banner,
    this.newImageFile,
  });

  @override
  List<Object?> get props => [banner, newImageFile?.path];
}

class DeleteHomeBannerEvent extends HomeBannerManagementEvent {
  final HomeBanner banner;

  const DeleteHomeBannerEvent(this.banner);

  @override
  List<Object?> get props => [banner];
}

class MoveHomeBannerEvent extends HomeBannerManagementEvent {
  final int oldIndex;
  final int newIndex;

  const MoveHomeBannerEvent({
    required this.oldIndex,
    required this.newIndex,
  });

  @override
  List<Object?> get props => [oldIndex, newIndex];
}
