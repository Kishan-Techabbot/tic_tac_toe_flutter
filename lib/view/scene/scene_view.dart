import 'dart:math';

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../../model/world.dart';
import 'scene.dart';

/// Shared clock for ambient scene motion, in seconds. Runs only while a scene is on screen.
class SceneClock extends ChangeNotifier {
  static final SceneClock instance = SceneClock();
  late final Ticker _ticker = Ticker((d) {
    seconds = _base + d.inMicroseconds / 1e6;
    notifyListeners();
  });
  double seconds = 0, _base = 0;
  int _users = 0;

  void acquire() {
    if (_users++ == 0) {
      _base = seconds;
      _ticker.start();
    }
  }

  void release() {
    if (--_users == 0) _ticker.stop();
  }
}

/// A world's background. Works full-screen and as a small preview.
class SceneView extends StatefulWidget {
  const SceneView(this.id, {super.key, this.still = false});
  final WorldId id;

  /// Previews show one frozen moment instead of a dozen moving layers each.
  final bool still;
  @override
  State<SceneView> createState() => _SceneViewState();
}

class _SceneViewState extends State<SceneView> {
  Scene? _scene;
  bool _running = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final run = !widget.still && !MediaQuery.disableAnimationsOf(context);
    if (run && !_running) SceneClock.instance.acquire();
    if (!run && _running) SceneClock.instance.release();
    _running = run;
  }

  @override
  void dispose() {
    if (_running) SceneClock.instance.release();
    _scene?.dispose();
    super.dispose();
  }

  Scene _get(Size size, double scale) {
    final s = _scene;
    if (s != null && s.id == widget.id && s.size == size) return s;
    s?.dispose();
    return _scene = Scene(widget.id, size, scale);
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: Size.infinite,
      painter: _ScenePainter(
        _get,
        widget.id,
        min(MediaQuery.devicePixelRatioOf(context), 2),
        widget.still,
      ),
    ),
  );
}

class _ScenePainter extends CustomPainter {
  _ScenePainter(this.scene, this.id, this.scale, this.still)
    : super(repaint: still ? null : SceneClock.instance);
  final Scene Function(Size, double) scene;
  final WorldId id;
  final double scale;
  final bool still;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    // Backgrounds are soft: above four megapixels extra detail only costs memory.
    final k = min(scale, sqrt(4.1e6 / (size.width * size.height)));
    scene(size, k).paint(canvas, still ? 6 : SceneClock.instance.seconds);
  }

  @override
  bool shouldRepaint(_ScenePainter old) => old.id != id || old.scale != scale;
}
