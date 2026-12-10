import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/api/models/auth_models.dart';
import 'package:mobile_app/api/models/enums.dart';

void main() {
  test('cadastro envia o aceite dos termos (termsAccepted) ao servidor', () {
    const payload = RegisterPayload(
      email: 'a@b.com',
      password: 'Abcdef1!',
      role: UserRole.celiaco,
      termsAccepted: true,
    );

    expect(payload.toJson(), {
      'email': 'a@b.com',
      'password': 'Abcdef1!',
      'role': 'CELIACO',
      'termsAccepted': true,
    });
  });
}
