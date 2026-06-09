import 'package:dio/dio.dart';

import '../auth/token_store.dart';

class ApiClient {
  ApiClient._();

  static final ApiClient instance = ApiClient._();

  final TokenStore tokenStore = TokenStore.instance;

  static String get defaultBaseUrl {
    return 'http://10.19.6.140:8080';
  }

  late final Dio dio = Dio(
    BaseOptions(
      baseUrl: defaultBaseUrl,
      connectTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 12),
      headers: {'Content-Type': 'application/json'},
    ),
  )..interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await tokenStore.read();
          if (token != null) {
            options.headers[token.tokenName] = token.headerValue;
          }
          handler.next(options);
        },
      ),
    );
}
