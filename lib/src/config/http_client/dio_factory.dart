import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:pokedex_app/src/config/app_config.dart';
import 'package:pokedex_app/src/config/http_client/http_log_interceptor.dart';

Dio createDio() {
  final dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
      connectTimeout: AppConfig.connectTimeout,
      receiveTimeout: AppConfig.receiveTimeout,
      headers: {'Accept': 'application/json'},
    ),
  );
  if (kDebugMode) {
    dio.interceptors.add(HttpLogInterceptor());
  }
  return dio;
}
