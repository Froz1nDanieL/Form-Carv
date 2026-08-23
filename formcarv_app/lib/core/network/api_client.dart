import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../auth/token_store.dart';

class ApiClient {
  ApiClient._();

  static final ApiClient instance = ApiClient._();

  final TokenStore tokenStore = TokenStore.instance;
  VoidCallback? onUnauthorized;
  static const _requestTokenKey = 'formcarv.requestToken';

  static String get defaultBaseUrl {
    const configured = String.fromEnvironment('FORMCARV_API_BASE_URL');
    if (configured.isNotEmpty) {
      return configured;
    }

    if (kIsWeb) {
      final host = Uri.base.host;
      final scheme = Uri.base.scheme == 'https' ? 'https' : 'http';
      return '$scheme://${host.isEmpty ? '127.0.0.1' : host}:8080';
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080';
    }

    return 'http://127.0.0.1:8080';
  }

  late final Dio dio =
      Dio(
          BaseOptions(
            baseUrl: defaultBaseUrl,
            connectTimeout: const Duration(seconds: 8),
            receiveTimeout: const Duration(seconds: 12),
            headers: {'Content-Type': 'application/json'},
          ),
        )
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) async {
              final token = await tokenStore.read();
              if (token != null) {
                options.headers[token.tokenName] = token.headerValue;
                options.extra[_requestTokenKey] = token.tokenValue;
              }
              handler.next(options);
            },
            onError: (error, handler) async {
              final status = error.response?.statusCode;
              if (status == 401 || status == 403) {
                final failedToken =
                    error.requestOptions.extra[_requestTokenKey] as String?;
                final currentToken = await tokenStore.read();
                if (failedToken != null &&
                    currentToken?.tokenValue == failedToken) {
                  await tokenStore.clear();
                  onUnauthorized?.call();
                }
              }
              handler.next(error);
            },
          ),
        );
}
