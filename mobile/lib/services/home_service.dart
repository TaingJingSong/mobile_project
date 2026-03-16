import 'package:edu_management/register.dart';

class HomeService {
  final _networkApi = NetworkApi();

  Future<List<Class>> getClass({int? dayOfWeek, int limit = 20, int skip = 0}) async {
    final response = await _networkApi.get(
      AppEndpoint.listClass,
      query: {
        if (dayOfWeek != null) 'day_of_week': dayOfWeek, 
        'limit': limit, 
        'skip': skip, 
      },
    );

    return (response.data['data'] as List).map((data) => Class.fromJson(data)).toList();
  }
}
