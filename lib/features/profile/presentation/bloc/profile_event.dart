import 'dart:async';
import 'dart:io';
import 'package:equatable/equatable.dart';
import '../../domain/entities/user_portfolio.dart';

abstract class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object?> get props => [];
}

class LoadMyProfile extends ProfileEvent {
  final bool forceRefresh;
  final Completer<void>? completer;

  const LoadMyProfile({this.forceRefresh = false, this.completer});

  @override
  List<Object?> get props => [forceRefresh];
}

class UpdateMyProfileEvent extends ProfileEvent {
  final String fullName;
  final String username;
  final String? bio;
  final List<String> interests;
  final File? newAvatarFile;

  const UpdateMyProfileEvent({
    required this.fullName,
    required this.username,
    this.bio,
    required this.interests,
    this.newAvatarFile,
  });

  @override
  List<Object?> get props => [
        fullName,
        username,
        bio,
        interests,
        newAvatarFile?.path,
      ];
}

class CreatePortfolioEvent extends ProfileEvent {
  final String title;
  final String description;
  final List<File> imageFiles;

  const CreatePortfolioEvent({
    required this.title,
    required this.description,
    required this.imageFiles,
  });

  @override
  List<Object?> get props => [
        title,
        description,
        imageFiles.map((f) => f.path).toList(),
      ];
}

class UpdatePortfolioEvent extends ProfileEvent {
  final UserPortfolio existing;
  final String title;
  final String description;
  final List<String> keptImageUrls;
  final List<File> newImageFiles;

  const UpdatePortfolioEvent({
    required this.existing,
    required this.title,
    required this.description,
    required this.keptImageUrls,
    required this.newImageFiles,
  });

  @override
  List<Object?> get props => [
        existing,
        title,
        description,
        keptImageUrls,
        newImageFiles.map((f) => f.path).toList(),
      ];
}

class DeletePortfolioEvent extends ProfileEvent {
  final UserPortfolio portfolio;

  const DeletePortfolioEvent(this.portfolio);

  @override
  List<Object?> get props => [portfolio];
}

class TogglePortfolioLikeEvent extends ProfileEvent {
  final String portfolioId;

  const TogglePortfolioLikeEvent(this.portfolioId);

  @override
  List<Object?> get props => [portfolioId];
}
