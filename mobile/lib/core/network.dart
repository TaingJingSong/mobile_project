import 'package:edu_management/register.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NetworkApi {
  final _dio = Dio();
  final String baseUrl = 'http://127.0.0.1:8000/v1/';
  Dio get dio => _dio;

  NetworkApi() {
    _dio.options.baseUrl = baseUrl;
    _dio.options.connectTimeout = const Duration(seconds: 10);
    _dio.options.receiveTimeout = const Duration(seconds: 10);
    _dio.options.headers = {
      'Content-Type': 'application/json',
    };

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Add token before request
          final prefs = await SharedPreferences.getInstance();
          final token = prefs.getString('access_token');

          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }

          // Debug request
          Logger.log(name: "NETWORK", "REQUEST[${options.method}] => PATH: ${options.path}");
          Logger.log(name: "NETWORK", "DATA: ${options.data}");

          handler.next(options);
        },

        onResponse: (response, handler) {
          // Debug response
          Logger.log(name: "NETWORK", "RESPONSE[${response.statusCode}] => DATA: ${response.data}");

          handler.next(response);
        },

        onError: (DioException error, handler) {
          GlobalOverlay.instance.hideLoader();
          String message = "Something went wrong";

          if (error.type == DioExceptionType.connectionTimeout) {
            message = "Connection timeout";
          } else if (error.type == DioExceptionType.receiveTimeout) {
            message = "Receive timeout";
          } else if (error.type == DioExceptionType.badResponse) {
            final statusCode = error.response?.statusCode;

            if (statusCode == 401) {
              message = error.response?.data['message'] ?? "Session expired. Please login again.";
              GlobalKeySingleton.instance.rootNavigatorKey.currentContext?.go(Routes.loginView);
              // Optional: redirect to login
            } 
            if (error.response?.data['message'] != null) {
              message = error.response?.data['message'];

            } else if (error.response?.data['detail'] != null && error.response?.data['detail'] is List) {
              message = error.response?.data['detail']
                  .map((e) => e['msg'])
                  .join('\n');
            }
          } else if (error.type == DioExceptionType.unknown) {
            message = "Network error";
          }

          showSnackBar(message: message, type: SnackBarType.error);

          Logger.log(name: "NETWORK", "ERROR: ${error.response?.data}");

          handler.next(error);
        },
      ),
    );
  }

  Future<void> addToken() async {
    final sharedPreferences = await SharedPreferences.getInstance();
    final token = sharedPreferences.getString('access_token');
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  Future<Response> get(String url, {Map<String, dynamic>? query}) async {
    return await _dio.get(url, queryParameters: query);
  }

  Future<Response> post(String url, {data, Options? options, Map<String, dynamic>? query}) async {
    return await _dio.post(url, data: data, queryParameters: query, options: options);
  }

  Future<Response> put(String url, {data, Options? options, Map<String, dynamic>? query}) async {
    return await _dio.put(url, data: data, queryParameters: query, options: options);
  }

  Future<Response> patch(String url, {data, Options? options, Map<String, dynamic>? query}) async {
    return await _dio.patch(url, data: data, queryParameters: query, options: options);
  }

  Future<Response> delete(String url, {Options? options}) async {
    return await _dio.delete(url, options: options);
  }
}