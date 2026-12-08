import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Swara sounds (D91, proposal Figma section 18). Short synthesised notes
/// that mark moments that matter. Every cue already has a visual
/// equivalent, so nothing depends on hearing it.

/// The moments that play a cue. Errors, taps and navigation never do.
enum SoundCue { step1, step2, step3, requestSent, celebrate, signedIn }

/// Natural (shuddha) swaras only, in semitones above Sa.
enum Swara {
  sa('Sa', 0),
  re('Re', 2),
  ga('Ga', 4),
  ma('Ma', 5),
  pa('Pa', 7),
  dha('Dha', 9),
  ni('Ni', 11),
  saUpper('Sa′', 12);

  const Swara(this.label, this.semitones);

  final String label;
  final int semitones;
}

/// The 12 pitch classes a student's Sa can be set to.
enum PitchClass {
  c('C'),
  cSharp('C♯'),
  d('D'),
  dSharp('D♯'),
  e('E'),
  f('F'),
  fSharp('F♯'),
  g('G'),
  gSharp('G♯'),
  a('A'),
  aSharp('A♯'),
  b('B');

  const PitchClass(this.label);

  final String label;

  /// The Western note [semitones] above this one, e.g. C♯ + 4 = F.
  PitchClass plus(int semitones) =>
      PitchClass.values[(index + semitones) % PitchClass.values.length];
}

/// Default Sa until a teacher confirms each student's.
const PitchClass defaultSa = PitchClass.cSharp;

/// Sa in octave 4, equal temperament, A4 = 440 Hz.
double saFrequency(PitchClass sa) =>
    440.0 * math.pow(2, (sa.index - PitchClass.a.index) / 12);

double swaraFrequency(PitchClass sa, Swara s) =>
    saFrequency(sa) * math.pow(2, s.semitones / 12);

/// What each cue plays and how long each note lasts.
const Map<SoundCue, List<Swara>> cueNotes = <SoundCue, List<Swara>>{
  SoundCue.step1: <Swara>[Swara.sa],
  SoundCue.step2: <Swara>[Swara.re],
  SoundCue.step3: <Swara>[Swara.ga],
  SoundCue.requestSent: <Swara>[Swara.pa, Swara.saUpper],
  SoundCue.celebrate: <Swara>[Swara.sa, Swara.ga, Swara.pa, Swara.saUpper],
  SoundCue.signedIn: <Swara>[Swara.sa],
};

const Duration noteLength = Duration(milliseconds: 150);

/// The celebration phrase fits in 450 ms.
Duration cueNoteLength(SoundCue cue) => cue == SoundCue.celebrate
    ? Duration(milliseconds: 450 ~/ cueNotes[cue]!.length)
    : noteLength;

abstract class SoundPort {
  Future<void> cue(SoundCue cue);

  /// [sa] previews another Sa (the Choose your Sa sheet); defaults to the
  /// saved one.
  Future<void> playSwara(Swara s, {PitchClass? sa});
  Future<void> startDrone();
  Future<void> stopDrone();
}

/// No sound: tests, and phones where audio can't start.
class SilentSound implements SoundPort {
  const SilentSound();

  @override
  Future<void> cue(SoundCue cue) async {}
  @override
  Future<void> playSwara(Swara s, {PitchClass? sa}) async {}
  @override
  Future<void> startDrone() async {}
  @override
  Future<void> stopDrone() async {}
}

/// `sound.enabled` (default off for every role) and `sound.saPitch`.
class SoundSettings extends ChangeNotifier {
  static const String enabledKey = 'sound.enabled';
  static const String saKey = 'sound.saPitch';

  bool _enabled = false;
  PitchClass _sa = defaultSa;

  bool get enabled => _enabled;
  PitchClass get saPitch => _sa;

  Future<void> load() async {
    try {
      final SharedPreferences p = await SharedPreferences.getInstance();
      _enabled = p.getBool(enabledKey) ?? false;
      _sa = PitchClass.values.asNameMap()[p.getString(saKey)] ?? defaultSa;
      notifyListeners();
    } catch (_) {
      // Storage unavailable: stay silent with the default Sa.
    }
  }

  Future<void> setEnabled(bool on) async {
    _enabled = on;
    notifyListeners();
    try {
      await (await SharedPreferences.getInstance()).setBool(enabledKey, on);
    } catch (_) {}
  }

  Future<void> setSaPitch(PitchClass sa) async {
    _sa = sa;
    notifyListeners();
    try {
      await (await SharedPreferences.getInstance()).setString(saKey, sa.name);
    } catch (_) {}
  }
}

/// The app's one sound layer. [cue] respects the setting; the keyboard,
/// Sa preview and drone are explicit actions and always play.
abstract final class Sound {
  static SoundPort port = const SilentSound();
  static SoundSettings settings = SoundSettings();

  /// True while the Practice drone plays.
  static final ValueNotifier<bool> droning = ValueNotifier<bool>(false);

  static Future<void> cue(SoundCue c) async {
    if (!settings.enabled) return;
    try {
      await port.cue(c);
    } catch (_) {}
  }

  static Future<void> playSwara(Swara s, {PitchClass? sa}) async {
    try {
      await port.playSwara(s, sa: sa);
    } catch (_) {}
  }

  static Future<void> startDrone() async {
    droning.value = true;
    try {
      await port.startDrone();
    } catch (_) {
      droning.value = false;
    }
  }

  static Future<void> stopDrone() async {
    if (!droning.value) return;
    droning.value = false;
    try {
      await port.stopDrone();
    } catch (_) {}
  }

  @visibleForTesting
  static void reset() {
    port = const SilentSound();
    settings = SoundSettings();
    droning.value = false;
  }
}
