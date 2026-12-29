part of 'leaderboard_bloc.dart';

enum LeaderboardStatus { initial, loading, success, failure }
enum LeaderboardFilter { allTime, weekly }

class LeaderboardState extends Equatable {
  const LeaderboardState({
    this.status = LeaderboardStatus.initial,
    this.selectedFilter = LeaderboardFilter.allTime,
    this.users = const [],
    this.categoryId,
    this.errorMessage,
  });

  final LeaderboardStatus status;
  final LeaderboardFilter selectedFilter;
  final List<LeaderboardEntry> users;
  final String? categoryId;
  final String? errorMessage;

  LeaderboardState copyWith({
    LeaderboardStatus? status,
    LeaderboardFilter? selectedFilter,
    List<LeaderboardEntry>? users,
    String? categoryId,
    String? errorMessage,
    bool clearError = false,
  }) {
    return LeaderboardState(
      status: status ?? this.status,
      selectedFilter: selectedFilter ?? this.selectedFilter,
      users: users ?? this.users,
      categoryId: categoryId ?? this.categoryId,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        selectedFilter,
        users,
        categoryId,
        errorMessage,
      ];
}
