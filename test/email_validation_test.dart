import 'package:flutter_test/flutter_test.dart';
import 'package:vendr_go/features/auth/auth_screens.dart';

void main() {
  group('isValidEmail', () {
    test('accepts normal addresses', () {
      expect(isValidEmail('riya@gmail.com'), isTrue);
      expect(isValidEmail('roll.24@mail.ljku.edu.in'), isTrue);
      expect(isValidEmail('  name@example.co  '), isTrue);
      expect(isValidEmail('admin@vg.test'), isTrue); // viva test account
    });

    test('rejects incomplete addresses', () {
      expect(isValidEmail(''), isFalse);
      expect(isValidEmail('riya'), isFalse);
      expect(isValidEmail('riya@'), isFalse);
      expect(isValidEmail('@gmail.com'), isFalse);
      expect(isValidEmail('abc@xyz'), isFalse);
      expect(isValidEmail('admin@vendrgo'), isFalse);
      expect(isValidEmail('riya@gmail.c'), isFalse);
      expect(isValidEmail('ri ya@gmail.com'), isFalse);
      expect(isValidEmail('riya@@gmail.com'), isFalse);
    });
  });
}
