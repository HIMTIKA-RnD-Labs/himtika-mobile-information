import '../../domain/entities/role.dart';
import '../../domain/entities/permission.dart';
import '../../domain/repositories/roles_repository.dart';
import '../datasources/roles_remote_datasource.dart';

// RepositoryImpl sekarang bertanggung jawab untuk mapping data mentah ke Entity.
class RolesRepositoryImpl implements RolesRepository {
  final RolesRemoteDatasource remoteDatasource;

  RolesRepositoryImpl(this.remoteDatasource);

  @override
  Future<List<Role>> getAllRoles() async {
    final data = await remoteDatasource.getAllRoles();
    return data
        .map((json) => Role(
              id: json['id']?.toString() ?? '',
              name: json['name']?.toString() ?? '',
              groupName: json['group_name']?.toString() ?? '',
            ))
        .where((role) => role.id.isNotEmpty)
        .toList();
  }

  @override
  Future<List<Role>> getRolesByUser(String userId) async {
    final data = await remoteDatasource.getRolesByUser(userId);
    // Data yang dikembalikan adalah list, di mana setiap elemen punya key 'roles'
    return data
        .where((item) => item['roles'] is Map)
        .map((item) {
          final roleMap = Map<String, dynamic>.from(item['roles'] as Map);
          return Role(
            id: roleMap['id']?.toString() ?? '',
            name: roleMap['name']?.toString() ?? '',
            groupName: roleMap['group_name']?.toString() ?? '',
          );
        })
        .where((role) => role.id.isNotEmpty)
        .toList();
  }

  @override
  Future<void> assignRoleToUser(String userId, String roleId) async {
    await remoteDatasource.assignRoleToUser(userId, roleId);
  }

  @override
  Future<void> revokeRoleFromUser(String userId, String roleId) async {
    await remoteDatasource.revokeRoleFromUser(userId, roleId);
  }

  @override
  Future<List<Permission>> getUserPermissions(String userId) async {
    final data = await remoteDatasource.getUserPermissions(userId);
    return data
        .map((json) => Permission(
              featureName: json['feature_name']?.toString() ?? '',
              actionName: json['action_name']?.toString() ?? '',
            ))
        .where((p) => p.featureName.isNotEmpty)
        .toList();
  }

  @override
  Future<List<Permission>> getPermissionsByRole(String roleId) async {
    final data = await remoteDatasource.getPermissionsByRole(roleId);
    return data
        .map((json) => Permission(
              featureName: json['feature_name']?.toString() ?? '',
              actionName: json['action_name']?.toString() ?? '',
            ))
        .where((p) => p.featureName.isNotEmpty)
        .toList();
  }

  @override
  Future<void> assignPermissionToRole(String roleId, String permissionId) async {
    await remoteDatasource.assignPermissionToRole(roleId, permissionId);
  }

  @override
  Future<void> revokePermissionFromRole(String roleId, String permissionId) async {
    await remoteDatasource.revokePermissionFromRole(roleId, permissionId);
  }
}
