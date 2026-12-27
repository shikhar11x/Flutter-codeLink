import 'dart:developer';

import 'package:dio/dio.dart';
import '../constants/app_constants.dart';

class ApiClient {
  ApiClient._();

  static final Dio _dio =
      Dio(
          BaseOptions(
            baseUrl: AppConstants.baseUrl,
            connectTimeout: const Duration(seconds: 30),
            receiveTimeout: const Duration(seconds: 30),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          ),
        )
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              log('${options.method} ${options.path}');
              return handler.next(options);
            },
            onResponse: (response, handler) {
              log('${response.statusCode} ${response.requestOptions.path}');
              return handler.next(response);
            },
            onError: (error, handler) {
              log(error.message ?? 'Request failed');
              return handler.next(error);
            },
          ),
        );

  static Dio get instance => _dio;

  static void setToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  static void clearToken() {
    _dio.options.headers.remove('Authorization');
  }
}
