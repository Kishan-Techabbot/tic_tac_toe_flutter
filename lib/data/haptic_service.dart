import 'package:vibration/vibration.dart';

/// Milliseconds on, off, on...
enum Buzz {
  tap([8]),
  move([18]),
  reject([12, 40, 12]),
  win([40, 50, 40, 50, 120]),
  loss([180, 60, 60]),
  draw([40, 60, 40]);

  const Buzz(this.pattern);
  final List<int> pattern;
}

class HapticService {
  HapticService({this.supported = false, bool patterns = false})
    : _patterns = patterns;
  final bool supported, _patterns;

  static Future<HapticService> detect() async {
    try {
      final supported = await Vibration.hasVibrator();
      return HapticService(
        supported: supported,
        patterns: supported && await Vibration.hasCustomVibrationsSupport(),
      );
    } catch (_) {
      return HapticService();
    }
  }

  void play(Buzz buzz) {
    if (!supported) return;
    final p = buzz.pattern;
    (p.length == 1 || !_patterns
            ? Vibration.vibrate(duration: p.first)
            : Vibration.vibrate(pattern: [0, ...p]))
        .catchError((_) {});
  }
}
