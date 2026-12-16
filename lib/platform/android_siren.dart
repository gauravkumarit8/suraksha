import 'package:flutter/services.dart';

import '../core/ports.dart';

/// Talks to [SirenChannel.kt] for the local SOS siren. If the channel is
/// missing (e.g. a test or non-Android build) the calls do nothing: the SOS
/// flow never depends on the siren.
class MethodChannelSiren implements Siren {
  static const _channel = MethodChannel('com.surakshaapp.suraksha/siren');

  @override
  Future<bool> start() async {
    try {
      return await _channel.invokeMethod<bool>('start') ?? false;
    } catch (_) {
      // Best effort only; the SOS flow continues without a siren.
      return false;
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _channel.invokeMethod<bool>('stop');
    } catch (_) {
      // Best effort only.
    }
  }
}
