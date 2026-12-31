import 'package:equatable/equatable.dart';
import 'package:himtika_mobile_information/features/home/domain/entities/home_banner.dart';

enum HomeBannerManagementStatus {
  initial,
  loading,
  loaded,
  submitting,
  failure,
}

class HomeBannerManagementState extends Equatable {
  final HomeBannerManagementStatus status;
  final List<HomeBanner> banners;
  final String? successMessage;
  final String? errorMessage;

  const HomeBannerManagementState({
    this.status = HomeBannerManagementStatus.initial,
    this.banners = const [],
    this.successMessage,
    this.errorMessage,
  });

  HomeBannerManagementState copyWith({
    HomeBannerManagementStatus? status,
    List<HomeBanner>? banners,
    String? successMessage,
    String? errorMessage,
    bool clearMessages = false,
  }) {
    return HomeBannerManagementState(
      status: status ?? this.status,
      banners: banners ?? this.banners,
      successMessage:
          clearMessages ? null : (successMessage ?? this.successMessage),
      errorMessage: clearMessages ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, banners, successMessage, errorMessage];
}
