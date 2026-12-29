import '../../domain/entities/leaderboard_entry.dart';

class LeaderboardEntryModel extends LeaderboardEntry {
  const LeaderboardEntryModel({
    required super.rank,
    required super.userId,
    required super.username,
    required super.fullName,
    super.profileUrl,
    required super.highestScore,
    super.fastestTimeSeconds,
    super.lastExamTimestamp,
  });

  factory LeaderboardEntryModel.fromMap(Map<String, dynamic> map) {
    return LeaderboardEntryModel(
      rank: int.tryParse(map['rank']?.toString() ?? '0') ?? 0,
      userId: (map['user_id'] ?? '').toString(),
      username: (map['username'] as String?) ?? 'Pengguna',
      fullName: (map['full_name'] as String?) ?? 'Pengguna',
      profileUrl: map['profile_url'] as String?,
      highestScore: (map['highest_score'] as num?)?.toInt() ?? 0,
      fastestTimeSeconds: (map['fastest_time_seconds'] as num?)?.toInt(),
      lastExamTimestamp: map['last_exam_timestamp'] != null
          ? DateTime.tryParse(map['last_exam_timestamp'].toString())
          : null,
    );
  }
}