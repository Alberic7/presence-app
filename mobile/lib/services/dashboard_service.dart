import '../core/api_client.dart';
import '../core/constants.dart';
import '../models/dashboard_data.dart';

class DashboardService {
  final ApiClient _apiClient;

  DashboardService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  Future<DashboardData> enseignant() =>
      _lire(AppConstants.dashboardEnseignantEndpoint);

  Future<DashboardData> admin() => _lire(AppConstants.dashboardAdminEndpoint);

  Future<DashboardData> _lire(String route) async =>
      DashboardData.fromJson(await _apiClient.get(route));
}
