import 'package:flutter_test/flutter_test.dart';
import 'package:suraksha/core/message_composer.dart';
import 'package:suraksha/core/models.dart';

void main() {
  final now = DateTime(2026, 12, 16, 14, 6);
  final fixTime = DateTime(2026, 12, 16, 14, 5);

  test('includes maps link, accuracy, timestamp and battery time', () {
    final msg = composeSosMessage(
      userName: 'Riya',
      now: now,
      location: LocationSnapshot(
        latitude: 22.572646,
        longitude: 88.363894,
        accuracyMeters: 24.6,
        capturedAt: fixTime,
        isLastKnown: false,
      ),
      batteryPercent: 42,
      batteryObservedAt: fixTime,
    );
    expect(msg, contains('SOS - Riya needs help.'));
    expect(msg, contains('https://maps.google.com/?q=22.57265,88.36389'));
    expect(msg, contains('accuracy about 25 m'));
    expect(msg, contains('14:05, 16 Dec 2026'));
    expect(msg, contains('Battery: 42% (as of 14:05)'));
    expect(msg, contains('call 112'));
  });

  test('flags last known location as possibly old', () {
    final msg = composeSosMessage(
      userName: 'Riya',
      now: now,
      location: LocationSnapshot(
        latitude: 1,
        longitude: 2,
        capturedAt: fixTime,
        isLastKnown: true,
      ),
    );
    expect(msg, contains('LAST KNOWN'));
  });

  test('says so when there is no location and no battery', () {
    final msg = composeSosMessage(userName: null, now: now, location: null);
    expect(msg, contains('A Suraksha user'));
    expect(msg, contains('Location: not available.'));
    expect(msg.contains('Battery'), isFalse);
  });

  test('message is plain ASCII (cheap GSM-7 SMS)', () {
    final msg = composeSosMessage(
      userName: 'Riya',
      now: now,
      location: LocationSnapshot(
        latitude: 1,
        longitude: 2,
        accuracyMeters: 5,
        capturedAt: fixTime,
        isLastKnown: true,
      ),
      batteryPercent: 10,
      batteryObservedAt: fixTime,
    );
    expect(msg.codeUnits.every((c) => c < 128), isTrue);
    expect(
      composeSafeMessage(
        userName: 'Riya',
        now: now,
      ).codeUnits.every((c) => c < 128),
      isTrue,
    );
  });

  test('safe message is a separate follow-up', () {
    final msg = composeSafeMessage(userName: 'Riya', now: now);
    expect(msg, contains('Riya is safe now'));
    expect(msg, contains('earlier SOS'));
  });
}
