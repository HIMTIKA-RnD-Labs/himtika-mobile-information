import 'package:supabase_flutter/supabase_flutter.dart';

abstract class RolesManagementRemoteDatasource {
  Future<List<Map<String, dynamic>>> searchUsers(String query, String scope);
  Future<List<Map<String, dynamic>>> getAssignableRoles();
  Future<void> updateUserRoles(String userId, List<String> roleIds);
  Future<Map<String, dynamic>> getAllRolesGrouped();
}

class RolesManagementRemoteDatasourceImpl implements RolesManagementRemoteDatasource {
  final SupabaseClient client;
  RolesManagementRemoteDatasourceImpl({required this.client});

  @override
  Future<List<Map<String, dynamic>>> searchUsers(String query, String scope) async {
    final data = await client.rpc('search_admin_users', params: {
      'p_query': query,
      'p_scope': scope,
    });
    if (data is! List) return [];
    return data
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  @override
  Future<List<Map<String, dynamic>>> getAssignableRoles() async {
    final data = await client.rpc('get_assignable_roles');
    if (data is! List) return [];
    return data
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  @override
  Future<void> updateUserRoles(String userId, List<String> roleIds) async {
    await client.rpc('update_user_pengurus_roles', params: {
      'p_user_id': userId,
      'p_role_ids_to_assign': roleIds,
    });
  }

  @override
  Future<Map<String, dynamic>> getAllRolesGrouped() async {
    final data = await client.rpc('get_all_roles_grouped');
    if (data is! Map) return {};
    return Map<String, dynamic>.from(data);
  }
}