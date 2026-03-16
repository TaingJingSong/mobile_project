import 'package:edu_management/register.dart';

class UserService {
  final _networkApi = NetworkApi();

  Future<bool> updateUser(UserModel data, String userId) async {
    final response = await _networkApi.patch('${AppEndpoint.updateUser}/$userId', data: data.toJson());

    if (response.statusCode == 200) {
      return true;
    }

    return false;
  }
}