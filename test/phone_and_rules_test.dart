import 'package:flutter_test/flutter_test.dart';
import 'package:suraksha/core/contact_rules.dart';
import 'package:suraksha/core/models.dart';
import 'package:suraksha/core/phone.dart';

EmergencyContact _c(String id, String phone) =>
    EmergencyContact(id: id, name: 'N$id', phone: phone, priority: 0);

void main() {
  group('normalizePhone', () {
    test('accepts plain 10 digit Indian mobiles', () {
      expect(normalizePhone('9876543210'), equals('+919876543210'));
    });
    test('accepts spaces, dashes and +91', () {
      expect(normalizePhone('+91 98765-43210'), equals('+919876543210'));
    });
    test('accepts leading 0 and 91 prefix', () {
      expect(normalizePhone('09876543210'), equals('+919876543210'));
      expect(normalizePhone('919876543210'), equals('+919876543210'));
    });
    test('rejects numbers starting 1-5 and short numbers', () {
      expect(normalizePhone('5876543210'), isNull);
      expect(normalizePhone('98765'), isNull);
      expect(normalizePhone(''), isNull);
      expect(normalizePhone('abcdefghij'), isNull);
    });
    test('accepts international numbers', () {
      expect(normalizePhone('+14155550123'), equals('+14155550123'));
    });
    test('rejects malformed +91 numbers', () {
      expect(normalizePhone('+915876543210'), isNull);
    });
  });

  group('validateNewContact', () {
    test('requires a name', () {
      expect(
        validateNewContact(name: '  ', phone: '9876543210', existing: []),
        equals(ContactError.nameRequired),
      );
    });
    test('rejects bad phone', () {
      expect(
        validateNewContact(name: 'A', phone: '123', existing: []),
        equals(ContactError.invalidPhone),
      );
    });
    test('rejects duplicates after normalisation', () {
      expect(
        validateNewContact(
          name: 'A',
          phone: '9876543210',
          existing: [_c('1', '+919876543210')],
        ),
        equals(ContactError.duplicate),
      );
    });
    test('enforces the cap', () {
      final existing = [
        _c('1', '+919876543211'),
        _c('2', '+919876543212'),
        _c('3', '+919876543213'),
      ];
      expect(
        validateNewContact(name: 'A', phone: '9876543214', existing: existing),
        equals(ContactError.limitReached),
      );
    });
    test('accepts a valid contact', () {
      expect(
        validateNewContact(name: 'A', phone: '9876543210', existing: []),
        isNull,
      );
    });
  });
}
