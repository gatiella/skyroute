import 'dart:math';
import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';

/// Generates PCM WAV audio procedurally — no asset files needed.
class SoundEngine {
  static final SoundEngine _instance = SoundEngine._();
  factory SoundEngine() => _instance;
  SoundEngine._();

  final AudioPlayer _enginePlayer = AudioPlayer();
  final AudioPlayer _sfxPlayer = AudioPlayer();
  bool _enabled = true;

  void setEnabled(bool v) => _enabled = v;
  bool get enabled => _enabled;

  static Uint8List _buildWav(List<double> samples, int sampleRate) {
    final numSamples = samples.length;
    final dataSize = numSamples * 2;
    final fileSize = 44 + dataSize;
    final buf = ByteData(fileSize);

    buf.setUint8(0, 0x52); buf.setUint8(1, 0x49);
    buf.setUint8(2, 0x46); buf.setUint8(3, 0x46);
    buf.setUint32(4, fileSize - 8, Endian.little);
    buf.setUint8(8, 0x57); buf.setUint8(9, 0x41);
    buf.setUint8(10, 0x56); buf.setUint8(11, 0x45);
    buf.setUint8(12, 0x66); buf.setUint8(13, 0x6D);
    buf.setUint8(14, 0x74); buf.setUint8(15, 0x20);
    buf.setUint32(16, 16, Endian.little);
    buf.setUint16(20, 1, Endian.little);
    buf.setUint16(22, 1, Endian.little);
    buf.setUint32(24, sampleRate, Endian.little);
    buf.setUint32(28, sampleRate * 2, Endian.little);
    buf.setUint16(32, 2, Endian.little);
    buf.setUint16(34, 16, Endian.little);
    buf.setUint8(36, 0x64); buf.setUint8(37, 0x61);
    buf.setUint8(38, 0x74); buf.setUint8(39, 0x61);
    buf.setUint32(40, dataSize, Endian.little);

    for (int i = 0; i < numSamples; i++) {
      final s = (samples[i].clamp(-1.0, 1.0) * 32767).round();
      buf.setInt16(44 + i * 2, s, Endian.little);
    }
    return buf.buffer.asUint8List();
  }

  static Uint8List _generateEngineHum(double durationSec) {
    const sr = 22050;
    final n = (sr * durationSec).round();
    final samples = List<double>.filled(n, 0.0);
    final rng = Random();
    double b0=0,b1=0,b2=0,b3=0,b4=0,b5=0,b6=0;

    for (int i = 0; i < n; i++) {
      final t = i / sr;
      final white = rng.nextDouble() * 2 - 1;
      b0 = 0.99886*b0 + white*0.0555179;
      b1 = 0.99332*b1 + white*0.0750759;
      b2 = 0.96900*b2 + white*0.1538520;
      b3 = 0.86650*b3 + white*0.3104856;
      b4 = 0.55000*b4 + white*0.5329522;
      b5 = -0.7616*b5 - white*0.0168980;
      b6 = white * 0.115926;
      final pink = (b0+b1+b2+b3+b4+b5+b6+white*0.5362)*0.11;
      final turbine = sin(2*pi*120*t)*0.15 + sin(2*pi*240*t)*0.08 + sin(2*pi*360*t)*0.04;
      final rumble  = sin(2*pi*40*t)*0.2  + sin(2*pi*60*t)*0.1;
      double env = 1.0;
      if (t < 0.5) env = t / 0.5;
      if (t > durationSec - 0.5) env = (durationSec - t) / 0.5;
      samples[i] = (pink*0.3 + turbine + rumble) * env * 0.4;
    }
    return _buildWav(samples, sr);
  }

  static Uint8List _generateTakeoff() {
    const sr = 22050;
    const dur = 2.5;
    final n = (sr * dur).round();
    final samples = List<double>.filled(n, 0.0);
    final rng = Random();
    for (int i = 0; i < n; i++) {
      final t = i / sr;
      final progress = t / dur;
      final white = rng.nextDouble() * 2 - 1;
      final freq = 80.0 + progress * 600;
      final tone = sin(2 * pi * freq * t);
      final roar = sin(2 * pi * (200 + progress * 300) * t) * 0.3;
      double env = progress < 0.3 ? progress / 0.3 : (1 - progress) * 1.3;
      env = env.clamp(0.0, 1.0);
      samples[i] = (tone * 0.4 + roar + white * 0.1 * progress) * env * 0.6;
    }
    return _buildWav(samples, sr);
  }

  static Uint8List _generateLanding() {
    const sr = 22050;
    const dur = 2.0;
    final n = (sr * dur).round();
    final samples = List<double>.filled(n, 0.0);
    final rng = Random();
    for (int i = 0; i < n; i++) {
      final t = i / sr;
      final freq = 500.0 - (t / dur) * 400;
      final tone = sin(2 * pi * freq * t);
      final white = rng.nextDouble() * 2 - 1;
      final thud = t < 0.1 ? sin(2 * pi * 60 * t) * exp(-t * 20) : 0.0;
      double env = t < 0.05 ? 1.0 : exp(-t * 1.5);
      samples[i] = (tone * 0.3 + white * 0.15 * env + thud) * env * 0.5;
    }
    return _buildWav(samples, sr);
  }

  static Uint8List _generateSwoosh() {
    const sr = 22050;
    const dur = 0.6;
    final n = (sr * dur).round();
    final samples = List<double>.filled(n, 0.0);
    final rng = Random();
    for (int i = 0; i < n; i++) {
      final t = i / sr;
      final p = t / dur;
      final freq = 600.0 - p * 400;
      final tone = sin(2 * pi * freq * t);
      final white = rng.nextDouble() * 2 - 1;
      final env = sin(pi * p);
      samples[i] = (tone * 0.4 + white * 0.1) * env * 0.5;
    }
    return _buildWav(samples, sr);
  }

  Future<void> playEngineLoop(Duration duration) async {
    if (!_enabled) return;
    try {
      final wav = _generateEngineHum(duration.inSeconds.toDouble().clamp(2.0, 8.0));
      await _enginePlayer.setSourceBytes(wav);
      await _enginePlayer.setReleaseMode(ReleaseMode.loop);
      await _enginePlayer.resume();
    } catch (_) {}
  }

  Future<void> stopEngine() async {
    try { await _enginePlayer.stop(); } catch (_) {}
  }

  Future<void> playTakeoff() async {
    if (!_enabled) return;
    try {
      final wav = _generateTakeoff();
      await _sfxPlayer.setSourceBytes(wav);
      await _sfxPlayer.setReleaseMode(ReleaseMode.stop);
      await _sfxPlayer.resume();
    } catch (_) {}
  }

  Future<void> playLanding() async {
    if (!_enabled) return;
    try {
      await _enginePlayer.stop();
      final wav = _generateLanding();
      await _sfxPlayer.setSourceBytes(wav);
      await _sfxPlayer.setReleaseMode(ReleaseMode.stop);
      await _sfxPlayer.resume();
    } catch (_) {}
  }

  Future<void> playSwoosh() async {
    if (!_enabled) return;
    try {
      final wav = _generateSwoosh();
      await _sfxPlayer.setSourceBytes(wav);
      await _sfxPlayer.setReleaseMode(ReleaseMode.stop);
      await _sfxPlayer.resume();
    } catch (_) {}
  }

  void dispose() {
    _enginePlayer.dispose();
    _sfxPlayer.dispose();
  }
}
