import 'package:flutter_test/flutter_test.dart';
import 'package:formcarv_app/services/formcarv_api.dart';

void main() {
  test('normalizes mainland phone number to E.164', () {
    expect(FormCarvApi.mainlandPhoneToE164('138 0013 8000'), '+8613800138000');
    expect(
      FormCarvApi.mainlandPhoneToE164('+86 13800138000'),
      '+8613800138000',
    );
    expect(
      () => FormCarvApi.mainlandPhoneToE164('1234'),
      throwsFormatException,
    );
  });
}
