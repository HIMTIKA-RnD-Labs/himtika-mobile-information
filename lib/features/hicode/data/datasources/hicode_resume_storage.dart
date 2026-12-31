import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/hicode_resume_data.dart';

class HiCodeResumeStorage {
  static const String _keyPrefix = 'hicode_last_read_v1_';

  final Future<SharedPreferences> Function() _prefsProvider;

  HiCodeResumeStorage({
    Future<SharedPreferences> Function()? prefsProvider,
  }) : _prefsProvider = prefsProvider ?? SharedPreferences.getInstance;

  String _keyForUser(String userId) => '$_keyPrefix$userId';

  Future<void> save(String userId, HiCodeResumeData data) async {
    if (userId.trim().isEmpty || data.chapterId.trim().isEmpty) return;
    try {
      final prefs = await _prefsProvider();
      await prefs.setString(_keyForUser(userId), jsonEncode(data.toJson()));
    } catch (_) {
      // Abaikan kegagalan cache lokal agar tidak mengganggu alur baca user
    }
  }

  Future<HiCodeResumeData?> load(String userId) async {
    if (userId.trim().isEmpty) return null;
    try {
      final prefs = await _prefsProvider();
      final raw = prefs.getString(_keyForUser(userId));
      if (raw == null || raw.isEmpty) return null;

      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;

      final data = HiCodeResumeData.fromJson(decoded);
      if (data.chapterId.trim().isEmpty) return null;
      return data;
    } catch (_) {
      return null;
    }
  }

  Future<void> clear(String userId) async {
    if (userId.trim().isEmpty) return;
    try {
      final prefs = await _prefsProvider();
      await prefs.remove(_keyForUser(userId));
    } catch (_) {
      // Best-effort cleanup
    }
  }
}
