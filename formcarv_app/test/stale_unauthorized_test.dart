import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:formcarv_app/core/auth/token_store.dart';
import 'package:formcarv_app/core/network/api_client.dart';

void main() {
  test('an old request 401 does not clear a newer session', () async {
    FlutterSecureStorage.setMockInitialValues({});
    final client = ApiClient.instance;
    final previousAdapter = client.dio.httpClientAdapter;
    final adapter = _Deferred401Adapter();
    client.dio.httpClientAdapter = adapter;
    addTearDown(() {
      client.dio.httpClientAdapter = previousAdapter;
      client.onUnauthorized = null;
    });

    await client.tokenStore.save(
      const AuthToken(tokenName: 'Authorization', tokenValue: 'old-token'),
    );
    final request = client.dio.get<void>('/stale-request');
    await adapter.requestStarted.future;
    await client.tokenStore.save(
      const AuthToken(tokenName: 'Authorization', tokenValue: 'new-token'),
    );

    adapter.respond.complete();
    await expectLater(request, throwsA(isA<DioException>()));
    expect((await client.tokenStore.read())?.tokenValue, 'new-token');
  });
}

class _Deferred401Adapter implements HttpClientAdapter {
  final requestStarted = Completer<void>();
  final respond = Completer<void>();

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requestStarted.complete();
    await respond.future;
    return ResponseBody.fromString('', 401);
  }

  @override
  void close({bool force = false}) {}
}
