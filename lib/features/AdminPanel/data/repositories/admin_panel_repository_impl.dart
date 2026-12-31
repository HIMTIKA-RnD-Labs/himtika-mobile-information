import '../../domain/entities/admin_dashboard_info.dart';
import '../../domain/repositories/admin_panel_repository.dart';
import '../datasources/admin_panel_remote_datasource.dart';

class AdminPanelRepositoryImpl implements AdminPanelRepository {
  final AdminPanelRemoteDatasource remoteDatasource;

  AdminPanelRepositoryImpl({required this.remoteDatasource});

  @override
  Future<AdminDashboardInfo> getDashboardInfo() async {
    final data = await remoteDatasource.getDashboardInfo();
    final rawRoles = data['pengurus_roles'];
    final pengurusRoles = rawRoles is List
        ? rawRoles.map((r) => r.toString()).toList()
        : const <String>[];
    return AdminDashboardInfo(
      username: data['username']?.toString() ?? '',
      pengurusRoles: pengurusRoles,
      profilePictureUrl: data['profile_picture']?.toString(),
    );
  }
}