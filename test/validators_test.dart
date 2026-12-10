import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/validators.dart';

void main() {
  group('validateName', () {
    test('rejects null', () {
      expect(validateName(null), 'Please enter your name');
    });

    test('rejects an empty or blank name', () {
      expect(validateName(''), 'Please enter your name');
      expect(validateName('   '), 'Please enter your name');
    });

    test('rejects a name with fewer than 3 characters', () {
      expect(validateName('Al'), 'Name must have at least 3 characters');
    });

    test('accepts a name with 3 or more characters', () {
      expect(validateName('Ali'), isNull);
      expect(validateName('  Siti Aminah  '), isNull);
    });
  });

  group('validateEmail', () {
    test('rejects null or empty email', () {
      expect(validateEmail(null), 'Please enter your email');
      expect(validateEmail(''), 'Please enter your email');
      expect(validateEmail('   '), 'Please enter your email');
    });

    test('rejects an invalid email format', () {
      expect(validateEmail('ali@'), 'Enter a valid email address');
      expect(validateEmail('not-an-email'), 'Enter a valid email address');
    });

    test('accepts a valid email address', () {
      expect(validateEmail('ali@mail.com'), isNull);
    });
  });

  group('validatePassword', () {
    test('rejects null or empty password', () {
      expect(validatePassword(null), 'Please enter your password');
      expect(validatePassword(''), 'Please enter your password');
    });

    test('rejects password shorter than 6 characters', () {
      expect(validatePassword('12345'), 'Password must have at least 6 characters');
    });

    test('accepts password of 6 or more characters', () {
      expect(validatePassword('secret123'), isNull);
    });
  });

  group('validateConfirmPassword', () {
    test('rejects empty confirm password', () {
      expect(validateConfirmPassword('', 'secret123'), 'Please confirm your password');
    });

    test('rejects mismatched password', () {
      expect(
        validateConfirmPassword('different', 'secret123'),
        'Passwords do not match',
      );
    });

    test('accepts matching password', () {
      expect(validateConfirmPassword('secret123', 'secret123'), isNull);
    });
  });

  group('validatePhone', () {
    test('rejects null', () {
      expect(validatePhone(null), 'Please enter your phone number');
    });

    test('rejects an empty or blank phone number', () {
      expect(validatePhone(''), 'Please enter your phone number');
      expect(validatePhone('   '), 'Please enter your phone number');
    });

    test('rejects a phone number that is not 10 or 11 digits', () {
      expect(
        validatePhone('012345678'),
        'Use 10 or 11 digits, numbers only',
      );
      expect(
        validatePhone('012345678901'),
        'Use 10 or 11 digits, numbers only',
      );
      expect(
        validatePhone('012-3456789'),
        'Use 10 or 11 digits, numbers only',
      );
    });

    test('accepts 10 or 11 digits', () {
      expect(validatePhone('0123456789'), isNull);
      expect(validatePhone('01234567890'), isNull);
    });
  });

  group('validateCheckIn', () {
    test('rejects null check-in date', () {
      expect(validateCheckIn(null), 'Choose a check-in date');
    });

    test('accepts a selected date', () {
      expect(validateCheckIn(DateTime(2026, 11, 20)), isNull);
    });
  });

  group('validateAgreement', () {
    test('rejects false agreement', () {
      expect(validateAgreement(false), 'Please accept the hotel policy');
    });

    test('accepts true agreement', () {
      expect(validateAgreement(true), isNull);
    });
  });
}
