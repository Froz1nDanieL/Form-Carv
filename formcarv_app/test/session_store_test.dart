import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:formcarv_app/core/auth/token_store.dart';
import 'package:formcarv_app/models/auth.dart';

void main() {
  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    await TokenStore.instance.clear();
  });

  test('persists token and user snapshot together', () async {
    final user = UserResponse.fromJson({
      'id': 7,
      'username': 'runner',
      'displayName': '跑者',
      'email': 'runner@example.com',
      'emailVerified': true,
      'goal': 'FAT_LOSS',
      'profileCompleted': false,
    });
    const token = AuthToken(
      tokenName: 'Authorization',
      tokenPrefix: 'Bearer',
      tokenValue: 'secret-token',
    );

    await TokenStore.instance.saveSession(token, user.toJson());

    expect((await TokenStore.instance.read())?.tokenValue, 'secret-token');
    final restored = await TokenStore.instance.readUser();
    expect(restored?['email'], 'runner@example.com');
    expect(restored?['goal'], 'FAT_LOSS');
  });

  test('clear removes token and user snapshot', () async {
    const token = AuthToken(
      tokenName: 'Authorization',
      tokenValue: 'secret-token',
    );
    await TokenStore.instance.saveSession(token, {'id': 1});

    await TokenStore.instance.clear();

    expect(await TokenStore.instance.read(), isNull);
    expect(await TokenStore.instance.readUser(), isNull);
  });
}
