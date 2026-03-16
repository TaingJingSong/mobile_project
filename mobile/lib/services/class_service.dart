
import 'package:edu_management/register.dart';

class ClassService {
  final _networkApi = NetworkApi();

  Future<Class?> getClassDetail(String id) async {
    final response = await _networkApi.get('${AppEndpoint.getClassDetail}/$id');

    if (response.statusCode == 200) {
      return Class.fromJson(response.data['data']); 
    }
    return null;
  }

  Future<bool> createClass(Class data) async {
    final response = await _networkApi.post(AppEndpoint.createClass, data: data.toJson());
    
    if (response.statusCode == 200) {
      return true;
    }
    return false;
  }

  Future<bool> updateClass(String id, Class data) async {
    final response = await _networkApi.patch('${AppEndpoint.updateClass}/$id', data: data.toJson());
    
    if (response.statusCode == 200) {
      return true;
    }
    return false;
  }

  Future<bool> deleteClass(String id) async {
    final response = await _networkApi.delete('${AppEndpoint.deleteClass}/$id');
    
    if (response.statusCode == 200) {
      return true;
    }
    return false;
  }

  Future<bool> joinClass(String classCode) async {
    final response = await _networkApi.post('${AppEndpoint.joinClass}/$classCode');
    
    if (response.statusCode == 200) {
      return true;
    }
    return false;
  }

  Future<bool> createAssignment(Map<String, dynamic> data) async {
    final response = await _networkApi.post(AppEndpoint.createAssignment, data: data);

    if (response.statusCode == 200) {
      return true;
    }
    return false;
  }

  Future<bool> uploadFile(File file, Map<String, dynamic>? data) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(file.path)
    });

    final response = await _networkApi.post(AppEndpoint.uploadFile, data: formData, query: data);
    
    if (response.statusCode == 200) {
      return true;
    }
    return false;
  }

  Future<bool> removeMember(String classId, String memberId) async {
    final response = await _networkApi.delete('class/$classId/${AppEndpoint.removeMember}/$memberId');
    
    if (response.statusCode == 200) {
      return true;
    }
    return false;
  }

  Future<bool> promoteMember(String classId, String memberId, String role) async {
    final response = await _networkApi.put('class/$classId/${AppEndpoint.changeMemberRole}/$memberId', query: {'role': role});
    
    if (response.statusCode == 200) {
      return true;
    }
    return false;
  }

  Future<List<Members>> getMembers(String classId) async {
    final response = await _networkApi.get('class/$classId/members');
    
    if (response.statusCode == 200) {
      return (response.data['data'] as List).map((e) => Members.fromJson(e)).toList();
    }
    return [];
  }
}