import 'package:dio/dio.dart';

class DioClient {
  static Dio get client {
    final dio = Dio(
      BaseOptions(
        baseUrl: 'https://api.meuspedidos.com',
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    dio.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        logPrint: (object) => print('🌐 DIO: $object'),
      ),
    );

    return dio;
  }
}
