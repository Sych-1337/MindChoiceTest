import 'package:flutter_test/flutter_test.dart';
import 'package:mind_choices_app/core/utils/recovery_code.dart';

void main() {
  group('RecoveryCode', () {
    test('generate returns 6 characters from allowed charset', () {
      final code = RecoveryCode.generate();
      expect(code.length, RecoveryCode.length);
      expect(RecoveryCode.isValid(code), isTrue);
    });

    test('normalize accepts lowercase input and strips separators', () {
      expect(RecoveryCode.normalize('ab-c234'), 'ABC234');
      expect(RecoveryCode.normalize('  abc234  '), 'ABC234');
    });

    test('normalize rejects ambiguous characters and wrong length', () {
      expect(RecoveryCode.normalize('ABC12'), isNull);
      expect(RecoveryCode.normalize('ABC12O'), isNull);
      expect(RecoveryCode.normalize('ABC12I'), isNull);
      expect(RecoveryCode.normalize('ABC120'), isNull);
    });
  });
}
