
import 'package:campus_incident_app/core/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators.email', () {
    test('accepts valid email addresses', () {
      expect(Validators.email('jane@alustudent.com'), isNull);
      expect(Validators.email('prof@alueducation.com'), isNull);
      expect(Validators.email('staff@si.alueducation.com'), isNull);
      expect(Validators.email('jane@gmail.com'), isNull);
      expect(Validators.email('student@college.edu'), isNull);
    });

    test('rejects invalid email formats', () {
      expect(Validators.email('not an email'), isNotNull);
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('jane@'), isNotNull);
    });
  });

  group('Validators.password', () {
    test('requires length and a digit', () {
      expect(Validators.password('short1'), isNotNull);
      expect(Validators.password('longpassword'), isNotNull);
      expect(Validators.password('longpass1'), isNull);
    });
  });

  test('confirmPassword must match', () {
    expect(Validators.confirmPassword('abc12345', 'abc12345'), isNull);
    expect(Validators.confirmPassword('other', 'abc12345'), isNotNull);
  });

  test('minLength trims whitespace', () {
    expect(Validators.minLength('  a ', 3, 'Title'), isNotNull);
    expect(Validators.minLength('abc', 3, 'Title'), isNull);
  });
}
