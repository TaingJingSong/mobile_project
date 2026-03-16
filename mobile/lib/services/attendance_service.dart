import 'package:edu_management/register.dart';

class AttendanceService {
  final _networkApi = NetworkApi();

  Future<bool> submitAttendance(List<AttendanceModel> attendances, String date) async {
    final response = await _networkApi.post(AppEndpoint.submitAttendance, data: attendances.map((e) => e.toJson()).toList(), query: {'date': date});
    
    if (response.statusCode == 200) {
      return true;
    }
    return false;
  }

  Future<Map<String, dynamic>> getAttendanceSummary(String classId) async {
    final response = await _networkApi.get(AppEndpoint.getAttendanceSummary, query: {'class_id': classId});
    
    if (response.statusCode == 200) {
      return response.data['data'];
    }
    return {};
  }
}