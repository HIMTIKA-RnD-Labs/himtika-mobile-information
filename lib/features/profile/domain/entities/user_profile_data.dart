import 'package:equatable/equatable.dart';
import 'package:himtika_mobile_information/features/auth/domain/entities/user.dart';
import 'user_portfolio.dart';

class UserProfileData extends Equatable {
  final User user;
  final List<UserPortfolio> portfolios;

  const UserProfileData({
    required this.user,
    this.portfolios = const [],
  });

  @override
  List<Object?> get props => [user, portfolios];
}
