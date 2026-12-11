import 'package:dio/dio.dart';
import 'api_exceptions.dart';
import 'config.dart';

class PbClient {
  final Dio dio;
  String? _token;

  PbClient()
      : dio = Dio(BaseOptions(
          baseUrl: apiBaseUrl,
          connectTimeout: const Duration(seconds: 8),
          receiveTimeout: const Duration(seconds: 8),
          headers: {'Content-Type': 'application/json'},
        )) {
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        if (_token != null && _token!.isNotEmpty) {
          options.headers['Authorization'] = _token;
        }
        handler.next(options);
      },
      onError: (e, handler) {
        handler.next(e);
      },
    ));
  }

  void setToken(String? token) => _token = token;

  Never rethrowApi(Object e) {
    if (e is DioException) {
      final code = e.response?.statusCode;
      final data = e.response?.data;
      final msg = data is Map
          ? (data['message']?.toString() ?? 'Ошибка сервера')
          : 'Сервер недоступен';
      if (code == 401 || code == 403) throw UnauthorizedException(msg);
      if (code == 409) throw ConflictException(msg);
      if (code == 400 || code == 422) {
        final fieldErrors = <String, String>{};
        if (data is Map && data['data'] is Map) {
          (data['data'] as Map).forEach((k, v) {
            if (v is Map && v['message'] != null) {
              fieldErrors[k.toString()] = v['message'].toString();
            }
          });
        }
        throw ValidationException(msg, fieldErrors);
      }
      throw ServerException(msg);
    }
    if (e is ApiException) throw e;
    throw ServerException(e.toString());
  }
}