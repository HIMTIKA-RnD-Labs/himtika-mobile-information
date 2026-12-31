import 'package:supabase_flutter/supabase_flutter.dart';

abstract class HomeRemoteDatasource {
  Future<List<Map<String, dynamic>>> getBanners();
  Future<List<Map<String, dynamic>>> getDivisions();
  Future<Map<String, dynamic>?> getLatestHiCodeProgress(String userId);
}

class HomeRemoteDatasourceImpl implements HomeRemoteDatasource {
  final SupabaseClient client;

  HomeRemoteDatasourceImpl({required this.client});

  @override
  Future<List<Map<String, dynamic>>> getBanners() async {
    final response = await client
        .from('home_banners')
        .select('id, title, subtitle, image_url, link_url, order')
        .order('order');
    return List<Map<String, dynamic>>.from(response);
  }

  @override
  Future<List<Map<String, dynamic>>> getDivisions() async {
    final response = await client
        .from('himtika_divisi')
        .select('id, nama_divisi, logo_url, urutan')
        .order('urutan');
    return List<Map<String, dynamic>>.from(response);
  }

  @override
  Future<Map<String, dynamic>?> getLatestHiCodeProgress(String userId) async {
    final response = await client
        .from('hicode_user_progress')
        .select(
          'chapter_id, last_scroll_position, is_completed, completed_at, '
          'hicode_chapters(id, title, material_id, hicode_materials(id, title))',
        )
        .eq('user_id', userId)
        .order('is_completed', ascending: true)
        .order('completed_at', ascending: false, nullsFirst: false)
        .limit(1);

    final rows = List<Map<String, dynamic>>.from(response);
    return rows.isEmpty ? null : rows.first;
  }
}