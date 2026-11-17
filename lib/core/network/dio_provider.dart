import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_env.dart';
import 'auth_interceptor.dart';

/// Configured [Dio] instance pointing at [AppEnv.baseUrl] with the
/// [AuthInterceptor] attached.
final dioProvider = Provider<Dio>((ref) {
  final Dio dio = Dio(
    BaseOptions(
      baseUrl: AppEnv.baseUrl,
      connectTimeout: AppEnv.connectTimeout,
      receiveTimeout: AppEnv.receiveTimeout,
      responseType: ResponseType.json,
      contentType: 'application/json',
      headers: <String, String>{'Accept': 'application/json'},
    ),
  );

  dio.interceptors.add(ref.watch(authInterceptorProvider));

  if (kDebugMode && !kUseMockApi) {
    dio.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: false,
        logPrint: (Object? object) => debugPrint(object?.toString()),
      ),
    );
  }

  return dio;
});

/// The single interceptor instance (kept alive so its `Ref` stays valid).
final authInterceptorProvider =
    Provider<AuthInterceptor>((ref) => AuthInterceptor(ref));
