import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:formcarv_app/services/formcarv_api.dart';

void main() {
  test('builds verification and password reset requests', () async {
    final requests = <RequestOptions>[];
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            requests.add(options);
            handler.resolve(Response(requestOptions: options, statusCode: 204));
          },
        ),
      );
    final api = FormCarvApi(dio: dio);

    await api.requestRegistrationEmailCode(' User@Example.com ');
    await api.resetPassword(
      identifier: 'user@example.com',
      code: '123456',
      newPassword: 'newSecret123',
    );
    await api.requestPhoneBindCode('138 0013 8000');

    expect(requests[0].path, '/api/auth/register/email-code');
    expect((requests[0].data as Map)['email'], 'User@Example.com');
    expect(requests[1].path, '/api/auth/password-reset');
    expect((requests[1].data as Map)['channel'], 'EMAIL');
    expect(requests[2].path, '/api/users/me/phone-code');
    expect((requests[2].data as Map)['phoneE164'], '+8613800138000');
  });
}
