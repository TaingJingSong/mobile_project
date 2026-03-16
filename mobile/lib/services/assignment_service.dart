import 'package:edu_management/register.dart';

class AssignmentService {
  final _networkApi = NetworkApi(); 

  Future<List<ClassAssignmentGroup>> getAssignments() async {
    try {
      final response = await _networkApi.get(AppEndpoint.getMyAssignments);
      final data = response.data['data'] as List;
      return data.map((e) => ClassAssignmentGroup.fromJson(e)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<SubmissionModel?> submitAssignment(String assignmentId, SubmissionModel assignment) async {
    final response = await _networkApi.post('assignment/$assignmentId/submissions', data: assignment.toJson());

    if (response.statusCode == 200) {
      return SubmissionModel.fromJson(response.data['data']);
    }
    return null;
  }

  Future<SubmissionModel?> getAssignmentSubmission(String assignmentId, String submissionId) async {
    final response = await _networkApi.get('assignment/$assignmentId/submissions/$submissionId');

    if (response.statusCode == 200) {
      return SubmissionModel.fromJson(response.data['data']);
    }
    return null;
  }

  Future<List<SubmissionModel>> getAssignmentSubmissions(String assignmentId) async {
    final response = await _networkApi.get('assignment/$assignmentId/submissions');

    if (response.statusCode == 200) {
      return (response.data['data'] as List).map((e) => SubmissionModel.fromJson(e)).toList();
    }
    return [];
  }
}