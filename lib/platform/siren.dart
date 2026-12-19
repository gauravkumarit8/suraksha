import 'package:audioplayers/audioplayers.dart';

import '../core/ports.dart';

/// Plays assets/siren.wav in a loop on Android's ALARM audio channel through
/// the speaker. It does not raise the phone's alarm volume by itself: it
/// plays at whatever the alarm volume is set to.
class AudioplayersSiren implements SirenPlayer {
  final AudioPlayer _player = AudioPlayer();
  bool _ready = false;

  Future<void> _prepare() async {
    if (_ready) return;
    await _player.setAudioContext(
      AudioContext(
        android: const AudioContextAndroid(
          isSpeakerphoneOn: true,
          contentType: AndroidContentType.sonification,
          usageType: AndroidUsageType.alarm,
          audioFocus: AndroidAudioFocus.gain,
        ),
      ),
    );
    await _player.setReleaseMode(ReleaseMode.loop);
    _ready = true;
  }

  @override
  Future<void> start() async {
    await _prepare();
    await _player.setVolume(1.0);
    await _player.play(AssetSource('siren.wav'));
  }

  @override
  Future<void> stop() => _player.stop();
}
