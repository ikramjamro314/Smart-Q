import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'auth_interceptor.dart';

final dioProvider = Provider<Dio>((ref) {
  final envApiUrl = dotenv.env['API_URL']?.trim();
  final baseUrl = (envApiUrl != null && envApiUrl.isNotEmpty)
      ? envApiUrl.replaceAll(RegExp(r'/+$'), '')
      : 'https://smart-q-dun.vercel.app';

  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );

  dio.interceptors.add(AuthInterceptor());

  return dio;
});
