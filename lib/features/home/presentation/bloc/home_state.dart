import 'package:equatable/equatable.dart';
import 'package:himtika_mobile_information/features/roles/domain/entities/role.dart';
import 'package:himtika_mobile_information/features/auth/domain/entities/user.dart';
import 'package:himtika_mobile_information/features/hicode/domain/entities/hicode_resume_data.dart';
import 'package:himtika_mobile_information/features/home/domain/entities/division.dart';
import 'package:himtika_mobile_information/features/home/domain/entities/home_banner.dart';

class HomeState extends Equatable {
  final User? currentUser;
  final bool isPengurus;
  final bool isLoading;
  final List<HomeBanner> banners;
  final List<Division> divisions;
  final List<Role> currentUserRoles;
  final HiCodeResumeData? hiCodeResume;
  final String? errorMessage;

  const HomeState({
    this.currentUser,
    this.isPengurus = false,
    this.isLoading = false,
    this.banners = const [],
    this.divisions = const [],
    this.currentUserRoles = const [],
    this.hiCodeResume,
    this.errorMessage,
  });

  HomeState copyWith({
    User? currentUser,
    bool? isPengurus,
    bool? isLoading,
    List<HomeBanner>? banners,
    List<Division>? divisions,
    List<Role>? currentUserRoles,
    HiCodeResumeData? hiCodeResume,
    bool clearHiCodeResume = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return HomeState(
      currentUser: currentUser ?? this.currentUser,
      isPengurus: isPengurus ?? this.isPengurus,
      isLoading: isLoading ?? this.isLoading,
      banners: banners ?? this.banners,
      divisions: divisions ?? this.divisions,
      currentUserRoles: currentUserRoles ?? this.currentUserRoles,
      hiCodeResume:
          clearHiCodeResume ? null : (hiCodeResume ?? this.hiCodeResume),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        currentUser,
        isPengurus,
        isLoading,
        banners,
        divisions,
        currentUserRoles,
        hiCodeResume,
        errorMessage,
      ];
}