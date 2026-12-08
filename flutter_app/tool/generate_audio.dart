import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

/// Synthesizes warm, classic campus-life BGM (32s seamless stereo loop)
/// and crisp tactile game SFX WAV assets into assets/audio/.
void main() {
  final outDir = Directory('assets/audio');
  if (!outDir.existsSync()) outDir.createSync(recursive: true);

  final early = _generateCampusBgm(bpm: 78.0, intensity: 0);
  _writeWav('assets/audio/campus_bgm.wav', early,
      sampleRate: 22050, stereo: true);
  _writeWav('assets/audio/campus_bgm_early.wav', early,
      sampleRate: 22050, stereo: true);
  _writeWav(
      'assets/audio/campus_bgm_mid.wav',
      _generateCampusBgm(bpm: 94.0, intensity: 1),
      sampleRate: 22050,
      stereo: true);
  _writeWav(
      'assets/audio/campus_bgm_late.wav',
      _generateCampusBgm(bpm: 112.0, intensity: 2),
      sampleRate: 22050,
      stereo: true);
  _writeWav('assets/audio/ui_tap.wav', _generateUiTap(), sampleRate: 22050);
  _writeWav('assets/audio/tab_switch.wav', _generateTabSwitch(),
      sampleRate: 22050);
  _writeWav('assets/audio/stat_gain.wav', _generateStatGain(),
      sampleRate: 22050);
  _writeWav('assets/audio/meal_warm.wav', _generateMealWarm(),
      sampleRate: 22050);
  _writeWav('assets/audio/shop_buy.wav', _generateShopBuy(), sampleRate: 22050);
  _writeWav('assets/audio/spark_burst.wav', _generateSparkBurst(),
      sampleRate: 22050);
  _writeWav('assets/audio/item_drop.wav', _generateItemDrop(),
      sampleRate: 22050);
  _writeWav('assets/audio/item_drop_rare.wav', _generateItemDropRare(),
      sampleRate: 22050);
  _writeWav('assets/audio/item_drop_epic.wav', _generateItemDropEpic(),
      sampleRate: 22050);
  _writeWav('assets/audio/affinity_up.wav', _generateAffinityUp(),
      sampleRate: 22050);
  _writeWav('assets/audio/achievement_unlock.wav', _generateAchievementUnlock(),
      sampleRate: 22050);
  _writeWav('assets/audio/pat_chime_1.wav', _generatePatChime(587.33, 880.0),
      sampleRate: 22050);
  _writeWav('assets/audio/pat_chime_2.wav', _generatePatChime(659.25, 987.77),
      sampleRate: 22050);
  _writeWav('assets/audio/pat_chime_3.wav', _generatePatChime(698.46, 1046.50),
      sampleRate: 22050);
  _writeWav('assets/audio/pat_angry.wav', _generatePatAngry(),
      sampleRate: 22050);

  stdout.writeln('Generated 16 audio assets in assets/audio/.');
}

double _midiToHz(int midi) => 440.0 * math.pow(2.0, (midi - 69) / 12.0);

/// Smooth bowed violin / string-ensemble tone with gentle vibrato and legato swell.
double _legatoViolin(double t, double durSec, double freq) {
  if (t < 0 || t > durSec + 0.25) return 0;
  final attack = math.min(1.0, t / 0.11);
  final release = t > durSec
      ? math.max(0.0, 1.0 - (t - durSec) / 0.25)
      : 1.0;
  final env = math.sin(attack * math.pi * 0.5) * release;
  final vibratoDepth = math.min(1.0, t / 0.25) * 0.0026;
  final vib = math.sin(2 * math.pi * 5.2 * t) * vibratoDepth;
  final f = freq * (1.0 + vib);
  // Warm bowed string harmonics (rich fundamental + soft 2nd/3rd/4th, no harsh buzz)
  final body = math.sin(2 * math.pi * f * t) +
      0.42 * math.sin(2 * math.pi * f * 2 * t) +
      0.18 * math.sin(2 * math.pi * f * 3 * t) +
      0.07 * math.sin(2 * math.pi * f * 4 * t);
  // Subtle detuned ensemble layer for smooth string chorus
  final chorus = math.sin(2 * math.pi * (f * 1.0028) * t) +
      0.32 * math.sin(2 * math.pi * (f * 0.9972) * t);
  return env * (body * 0.44 + chorus * 0.22);
}

/// Lush sustained string pad for whole-bar harmonic bed.
double _warmStringPad(double t, double durSec, double freq) {
  if (t < 0 || t > durSec + 0.35) return 0;
  final attack = math.min(1.0, t / 0.22);
  final release = t > durSec
      ? math.max(0.0, 1.0 - (t - durSec) / 0.35)
      : 1.0;
  final env = math.sin(attack * math.pi * 0.5) * release;
  final body = math.sin(2 * math.pi * freq * t) +
      0.24 * math.sin(2 * math.pi * freq * 2 * t) +
      0.06 * math.sin(2 * math.pi * freq * 3 * t);
  return env * body * 0.38;
}

/// Smooth bowed cello bass.
double _warmCello(double t, double durSec, double freq) {
  if (t < 0 || t > durSec + 0.28) return 0;
  final attack = math.min(1.0, t / 0.14);
  final release = t > durSec
      ? math.max(0.0, 1.0 - (t - durSec) / 0.28)
      : 1.0;
  final env = math.sin(attack * math.pi * 0.5) * release;
  return env *
      (math.sin(2 * math.pi * freq * t) +
          0.30 * math.sin(2 * math.pi * freq * 2 * t)) *
      0.52;
}

/// Smooth, flowing legato violin & string campus loop with progressive tempo/energy.
List<double> _generateCampusBgm({required double bpm, required int intensity}) {
  const sr = 22050;
  final beatSec = 60.0 / bpm;
  const bars = 16;
  const totalBeats = bars * 4;
  final totalSamples = (totalBeats * beatSec * sr).round();
  final left = List<double>.filled(totalSamples, 0.0);
  final right = List<double>.filled(totalSamples, 0.0);

  // 16-bar lyrical progression in F Major:
  // Bbmaj7 - C7 - Am7 - Dm7 | Gm7 - C9 - Fmaj7 - F7
  // Bbmaj7 - C7 - Am7 - Dm7 | Gm7 - C7sus4 - Fmaj7 - Fmaj7
  const chords = <List<int>>[
    [58, 62, 65, 69],
    [60, 64, 67, 70],
    [57, 60, 64, 67],
    [62, 65, 69, 72],
    [55, 58, 62, 65],
    [60, 64, 70, 74],
    [53, 57, 60, 64],
    [53, 57, 60, 63],
    [58, 62, 65, 69],
    [60, 64, 67, 70],
    [57, 60, 64, 67],
    [62, 65, 69, 72],
    [55, 58, 62, 65],
    [60, 65, 67, 70],
    [53, 57, 60, 64],
    [53, 57, 60, 64],
  ];

  const bassRoots = <int>[
    46, 48, 45, 50, 43, 48, 41, 41,
    46, 48, 45, 50, 43, 48, 41, 41,
  ];

  // Continuous, overlapping legato violin phrases (no staccato gaps).
  const melody = <(double, int, double)>[
    (0.0, 77, 1.5), (1.5, 76, 1.0), (2.5, 74, 1.5),
    (4.0, 72, 1.5), (5.5, 74, 1.0), (6.5, 76, 1.5),
    (8.0, 79, 2.0), (10.0, 76, 1.0), (11.0, 74, 1.0),
    (12.0, 72, 2.5), (14.5, 74, 1.5),
    (16.0, 74, 1.5), (17.5, 72, 1.0), (18.5, 70, 1.5),
    (20.0, 69, 1.5), (21.5, 72, 1.0), (22.5, 74, 1.5),
    (24.0, 76, 2.5), (26.5, 72, 1.5),
    (28.0, 69, 2.0), (30.0, 72, 1.0), (31.0, 74, 1.0),
    // Phrase 3 (lifted octave lyrical arc)
    (32.0, 81, 1.5), (33.5, 79, 1.0), (34.5, 77, 1.5),
    (36.0, 74, 1.5), (37.5, 76, 1.0), (38.5, 79, 1.5),
    (40.0, 81, 2.0), (42.0, 79, 1.0), (43.0, 76, 1.0),
    (44.0, 74, 2.5), (46.5, 72, 1.5),
    // Phrase 4 (warm flowing resolution)
    (48.0, 74, 1.5), (49.5, 77, 1.5), (51.0, 76, 1.0),
    (52.0, 74, 1.5), (53.5, 72, 1.0), (54.5, 76, 1.5),
    (56.0, 77, 2.5), (58.5, 76, 1.5),
    (60.0, 77, 4.0),
  ];

  void addSustained(double startBeat, double durBeats, double freq, double gain,
      double pan, double Function(double, double, double) synth) {
    final start = (startBeat * beatSec * sr).round();
    final durSec = durBeats * beatSec;
    final len = ((durSec + 0.36) * sr).round();
    final gL = gain * (0.5 - pan * 0.32);
    final gR = gain * (0.5 + pan * 0.32);
    for (var i = 0; i < len; i++) {
      final idx = (start + i) % totalSamples;
      final t = i / sr;
      final v = synth(t, durSec, freq);
      left[idx] += v * gL;
      right[idx] += v * gR;
    }
  }

  // 1. Continuous sustained string pad + cello foundation
  for (var bar = 0; bar < bars; bar++) {
    final chord = chords[bar];
    final baseBeat = bar * 4.0;
    for (var n = 0; n < chord.length; n++) {
      final pan = -0.32 + (n / (chord.length - 1)) * 0.64;
      addSustained(
          baseBeat, 4.0, _midiToHz(chord[n]), 0.11, pan, _warmStringPad);
    }
    final root = bassRoots[bar];
    if (intensity >= 2) {
      // Late semester: gentle flowing 2-beat cello movement for momentum
      addSustained(baseBeat, 2.0, _midiToHz(root), 0.22, -0.05, _warmCello);
      addSustained(
          baseBeat + 2.0, 2.0, _midiToHz(root + 7), 0.18, 0.05, _warmCello);
    } else {
      addSustained(baseBeat, 4.0, _midiToHz(root), 0.22, 0.0, _warmCello);
    }
    // Mid/late semester: gentle flowing counter-voice violin harmony
    if (intensity >= 1) {
      addSustained(baseBeat, 2.0, _midiToHz(chord[2]), 0.09, -0.24,
          _legatoViolin);
      addSustained(baseBeat + 2.0, 2.0, _midiToHz(chord[3]), 0.09, -0.20,
          _legatoViolin);
    }
  }

  // 2. Smooth legato violin melody
  for (final (beat, midi, dur) in melody) {
    addSustained(beat, dur, _midiToHz(midi), 0.30, 0.14, _legatoViolin);
  }

  // Soft-clip & interleave stereo
  final out = List<double>.filled(totalSamples * 2, 0.0);
  for (var i = 0; i < totalSamples; i++) {
    out[i * 2] = _softClip(left[i] * 0.90);
    out[i * 2 + 1] = _softClip(right[i] * 0.90);
  }
  return out;
}

List<double> _generateUiTap() => _synthNotes(0.08, [
      (0.0, 680.0, 0.45, 55.0),
      (0.008, 920.0, 0.25, 70.0),
    ]);

List<double> _generateTabSwitch() => _synthNotes(0.11, [
      (0.0, 520.0, 0.30, 38.0),
      (0.03, 740.0, 0.36, 36.0),
    ]);

List<double> _generateStatGain() => _synthNotes(0.22, [
      (0.0, 587.33, 0.35, 18.0), // D5
      (0.055, 880.00, 0.45, 14.0), // A5
    ]);

List<double> _generateMealWarm() => _synthNotes(0.38, [
      (0.0, 349.23, 0.32, 8.0), // F4
      (0.055, 440.00, 0.34, 8.0), // A4
      (0.11, 523.25, 0.38, 7.5), // C5
      (0.17, 659.25, 0.32, 7.0), // E5
    ]);

List<double> _generateShopBuy() => _synthNotes(0.32, [
      (0.0, 1046.50, 0.36, 22.0), // C6 coin clink
      (0.065, 1318.51, 0.44, 14.0), // E6
      (0.12, 1567.98, 0.38, 12.0), // G6
    ]);

List<double> _generateSparkBurst() => _synthNotes(0.45, [
      (0.0, 659.25, 0.28, 12.0), // E5
      (0.045, 783.99, 0.32, 12.0), // G5
      (0.09, 987.77, 0.36, 11.0), // B5
      (0.135, 1174.66, 0.40, 10.0), // D6
      (0.18, 1318.51, 0.42, 8.0), // E6
    ]);

List<double> _generateItemDrop() => _synthNotes(0.28, [
      (0.0, 523.25, 0.38, 16.0), // C5
      (0.065, 659.25, 0.42, 14.0), // E5
    ]);

List<double> _generateItemDropRare() => _synthNotes(0.46, [
      (0.0, 523.25, 0.34, 10.0), // C5
      (0.06, 659.25, 0.36, 10.0), // E5
      (0.12, 783.99, 0.40, 9.0), // G5
      (0.18, 987.77, 0.42, 7.5), // B5
    ]);

List<double> _generateItemDropEpic() => _synthNotes(0.72, [
      (0.0, 440.00, 0.34, 6.0), // A4
      (0.055, 554.37, 0.36, 6.0), // C#5
      (0.11, 659.25, 0.40, 5.5), // E5
      (0.17, 880.00, 0.46, 5.0), // A5
      (0.24, 1108.73, 0.44, 4.5), // C#6
      (0.31, 1318.51, 0.48, 4.0), // E6 shimmer
    ]);

List<double> _generateAffinityUp() => _synthNotes(0.42, [
      (0.0, 698.46, 0.34, 11.0), // F5
      (0.075, 880.00, 0.40, 9.5), // A5
      (0.15, 1046.50, 0.42, 7.5), // C6
    ]);

List<double> _generateAchievementUnlock() => _synthNotes(0.68, [
      (0.0, 523.25, 0.36, 7.0), // C5
      (0.08, 659.25, 0.38, 7.0), // E5
      (0.16, 783.99, 0.42, 6.0), // G5
      (0.25, 1046.50, 0.50, 4.8), // C6
    ]);

List<double> _generatePatChime(double f1, double f2) => _synthNotes(0.24, [
      (0.0, f1, 0.34, 16.0),
      (0.05, f2, 0.38, 14.0),
    ]);

List<double> _generatePatAngry() => _synthNotes(0.24, [
      (0.0, 310.0, 0.42, 16.0),
      (0.07, 235.0, 0.46, 14.0),
    ]);

List<double> _synthNotes(
    double durSec, List<(double start, double freq, double gain, double decay)> notes) {
  const sr = 22050;
  final total = (durSec * sr).round();
  final buf = List<double>.filled(total, 0.0);
  for (final (start, freq, gain, decay) in notes) {
    final sIdx = (start * sr).round();
    for (var i = sIdx; i < total; i++) {
      final t = (i - sIdx) / sr;
      final attack = math.min(1.0, t / 0.004);
      final env = attack * math.exp(-t * decay);
      final v = math.sin(2 * math.pi * freq * t) +
          0.28 * math.sin(2 * math.pi * freq * 2 * t) * math.exp(-t * 8.0) +
          0.10 * math.sin(2 * math.pi * freq * 3 * t) * math.exp(-t * 14.0);
      buf[i] += v * env * gain;
    }
  }
  for (var i = 0; i < total; i++) {
    buf[i] = _softClip(buf[i]);
  }
  return buf;
}

double _softClip(double x) {
  if (x > 1.0) return 1.0 - math.exp(-(x - 1.0)) * 0.0;
  final scaled = x.clamp(-1.5, 1.5);
  return scaled / (1.0 + 0.35 * scaled.abs());
}

void _writeWav(String path, List<double> samples,
    {required int sampleRate, bool stereo = false}) {
  final channels = stereo ? 2 : 1;
  final byteRate = sampleRate * channels * 2;
  final blockAlign = channels * 2;
  final dataSize = samples.length * 2;
  final bytes = ByteData(44 + dataSize);

  void writeAscii(int offset, String text) {
    for (var i = 0; i < text.length; i++) {
      bytes.setUint8(offset + i, text.codeUnitAt(i));
    }
  }

  writeAscii(0, 'RIFF');
  bytes.setUint32(4, 36 + dataSize, Endian.little);
  writeAscii(8, 'WAVE');
  writeAscii(12, 'fmt ');
  bytes.setUint32(16, 16, Endian.little);
  bytes.setUint16(20, 1, Endian.little); // PCM
  bytes.setUint16(22, channels, Endian.little);
  bytes.setUint32(24, sampleRate, Endian.little);
  bytes.setUint32(28, byteRate, Endian.little);
  bytes.setUint16(32, blockAlign, Endian.little);
  bytes.setUint16(34, 16, Endian.little); // bits per sample
  writeAscii(36, 'data');
  bytes.setUint32(40, dataSize, Endian.little);

  for (var i = 0; i < samples.length; i++) {
    final pcm = (samples[i].clamp(-1.0, 1.0) * 32767.0).round();
    bytes.setInt16(44 + i * 2, pcm, Endian.little);
  }
  File(path).writeAsBytesSync(bytes.buffer.asUint8List());
}
