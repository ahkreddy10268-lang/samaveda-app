import 'dart:async';

import 'package:flutter_soloud/flutter_soloud.dart';

import 'sound_port.dart';

/// Synthesised sine notes through flutter_soloud: no sample files.
/// Each note gets about 10 ms attack and 60 ms release so nothing clicks.
/// flutter_soloud does not request audio focus, so other apps' music keeps
/// playing (Android); it plays on the media stream.
class SoloudSound implements SoundPort {
  SoloudSound(this.settings);

  final SoundSettings settings;
  final SoLoud _engine = SoLoud.instance;
  Future<void>? _starting;
  final List<(AudioSource, SoundHandle)> _drone =
      <(AudioSource, SoundHandle)>[];

  static const Duration _attack = Duration(milliseconds: 10);
  static const Duration _release = Duration(milliseconds: 60);
  static const double _cueVolume = 0.35;
  static const double _keyVolume = 0.5;
  static const double _droneVolume = 0.12;

  Future<void> _ready() => _starting ??= _engine.isInitialized
      ? Future<void>.value()
      : _engine.init().catchError((Object e) {
          _starting = null; // try again next time
          throw e;
        });

  Future<void> _note(double hz, Duration length, double volume) async {
    await _ready();
    final AudioSource src = await _engine.loadWaveform(
      WaveForm.sin,
      false,
      1.0,
      0.0,
    );
    _engine.setWaveformFreq(src, hz);
    final SoundHandle h = _engine.play(src, volume: 0);
    _engine.fadeVolume(h, volume, _attack);
    final Duration hold = length - _release;
    unawaited(
      Future<void>.delayed(hold, () {
        _engine.fadeVolume(h, 0, _release);
        _engine.scheduleStop(h, _release);
      }),
    );
    unawaited(
      Future<void>.delayed(
        length + const Duration(milliseconds: 100),
        () => _engine.disposeSource(src),
      ),
    );
  }

  @override
  Future<void> cue(SoundCue cue) async {
    final Duration len = cueNoteLength(cue);
    for (final Swara s in cueNotes[cue]!) {
      await _note(swaraFrequency(settings.saPitch, s), len, _cueVolume);
      await Future<void>.delayed(len);
    }
  }

  @override
  Future<void> playSwara(Swara s, {PitchClass? sa}) =>
      _note(swaraFrequency(sa ?? settings.saPitch, s), noteLength, _keyVolume);

  @override
  Future<void> startDrone() async {
    await stopDrone();
    await _ready();
    for (final Swara s in <Swara>[Swara.sa, Swara.pa]) {
      final AudioSource src = await _engine.loadWaveform(
        WaveForm.sin,
        false,
        1.0,
        0.0,
      );
      _engine.setWaveformFreq(src, swaraFrequency(settings.saPitch, s));
      final SoundHandle h = _engine.play(src, volume: 0);
      _engine.fadeVolume(h, _droneVolume, const Duration(milliseconds: 200));
      _drone.add((src, h));
    }
  }

  @override
  Future<void> stopDrone() async {
    final List<(AudioSource, SoundHandle)> voices = List.of(_drone);
    _drone.clear();
    if (voices.isEmpty) return;
    for (final (_, SoundHandle h) in voices) {
      _engine.fadeVolume(h, 0, _release);
      _engine.scheduleStop(h, _release);
    }
    await Future<void>.delayed(_release + const Duration(milliseconds: 40));
    for (final (AudioSource src, _) in voices) {
      await _engine.disposeSource(src);
    }
  }
}
