import 'package:equatable/equatable.dart';
import 'package:himtika_mobile_information/features/auth/domain/entities/user.dart';
import '../../domain/entities/user_portfolio.dart';

enum ProfileStatus { initial, loading, loaded, submitting, failure }

class ProfileState extends Equatable {
  final ProfileStatus status;
  final User? user;
  final List<UserPortfolio> portfolios;
  final Set<String> likingPortfolioIds;
  final String? successMessage;
  final String? errorMessage;

  const ProfileState({
    this.status = ProfileStatus.initial,
    this.user,
    this.portfolios = const [],
    this.likingPortfolioIds = const {},
    this.successMessage,
    this.errorMessage,
  });

  ProfileState copyWith({
    ProfileStatus? status,
    User? user,
    List<UserPortfolio>? portfolios,
    Set<String>? likingPortfolioIds,
    String? successMessage,
    String? errorMessage,
    bool clearMessages = false,
  }) {
    return ProfileState(
      status: status ?? this.status,
      user: user ?? this.user,
      portfolios: portfolios ?? this.portfolios,
      likingPortfolioIds: likingPortfolioIds ?? this.likingPortfolioIds,
      successMessage:
          clearMessages ? null : (successMessage ?? this.successMessage),
      errorMessage: clearMessages ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        user,
        portfolios,
        likingPortfolioIds,
        successMessage,
        errorMessage,
      ];
}
