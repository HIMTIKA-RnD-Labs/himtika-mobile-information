import '../entities/leaderboard_entry.dart';
import '../repositories/hicode_repository.dart';

class GetLeaderboard {
  final HiCodeRepository repository;

  GetLeaderboard(this.repository);

  // Menerima filter ('all' atau 'weekly') dan opsional categoryId (per bidang)
  Future<List<LeaderboardEntry>> call(
    String filter, {
    String? categoryId,
  }) async {
    if (filter != 'all' && filter != 'weekly') {
      throw Exception("Filter tidak valid. Gunakan 'all' atau 'weekly'.");
    }
    return await repository.getLeaderboard(filter, categoryId: categoryId);
  }
}
