part of 'leaderboard_bloc.dart';

abstract class LeaderboardEvent extends Equatable {
  const LeaderboardEvent();
  @override
  List<Object?> get props => [];
}

// Event untuk mengambil data awal (opsional scoped per bidang)
class FetchLeaderboard extends LeaderboardEvent {
  final String? categoryId;

  const FetchLeaderboard({this.categoryId});

  @override
  List<Object?> get props => [categoryId];
}

class RefreshLeaderboard extends LeaderboardEvent {
  final Completer<void>? completer;
  const RefreshLeaderboard({this.completer});
  @override
  List<Object?> get props => [completer];
}

// Event saat filter diubah (All Time / Weekly)
class FilterChanged extends LeaderboardEvent {
  final LeaderboardFilter filter;
  const FilterChanged({required this.filter});

  @override
  List<Object?> get props => [filter];
}
