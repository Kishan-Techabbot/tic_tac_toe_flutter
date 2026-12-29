import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

/// Finished pictures of costly surfaces, so an animated screen redraws images instead of gradients, blurs and masks.
class RasterCache {
  RasterCache._();
  static final instance = RasterCache._();
  static const _maxPixels = 24000000, _maxSide = 4000.0, _maxOne = 6000000.0;

  /// Oldest first.
  final _images = <Object, ui.Image>{};
  int _pixels = 0;

  /// Paints [draw] over [box] grown by [margin], from the cache when possible.
  void paint(
    Canvas canvas,
    Object key,
    Rect box,
    double margin,
    double scale,
    void Function(Canvas) draw, {
    Paint? paint,
  }) {
    final area = box.inflate(margin.ceilToDouble()),
        w = (area.width * scale).ceil(),
        h = (area.height * scale).ceil();
    if (w <= 0 || h <= 0) return;
    if (max(w, h) > _maxSide || w * h > _maxOne) {
      canvas.save();
      if (paint != null) canvas.saveLayer(area, paint);
      draw(canvas);
      if (paint != null) canvas.restore();
      canvas.restore();
      return;
    }
    final id = (key, w, h, scale);
    var image = _images.remove(id);
    if (image == null) {
      image = record(area, scale, draw);
      _pixels += w * h;
      while (_pixels > _maxPixels && _images.isNotEmpty) {
        final old = _images.remove(_images.keys.first)!;
        _pixels -= old.width * old.height;
        old.dispose();
      }
    }
    _images[id] = image;
    drawAt(canvas, image, area.topLeft, scale, paint);
  }

  static ui.Image record(Rect area, double scale, void Function(Canvas) draw) {
    final recorder = ui.PictureRecorder(),
        canvas = Canvas(recorder)
          ..scale(scale)
          ..translate(-area.left, -area.top);
    draw(canvas);
    final picture = recorder.endRecording(),
        image = picture.toImageSync(
          max(1, (area.width * scale).ceil()),
          max(1, (area.height * scale).ceil()),
        );
    picture.dispose();
    return image;
  }

  static void drawAt(
    Canvas canvas,
    ui.Image image,
    Offset at,
    double scale, [
    Paint? paint,
  ]) => canvas.drawImageRect(
    image,
    Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
    Rect.fromLTWH(at.dx, at.dy, image.width / scale, image.height / scale),
    (paint ?? Paint())..filterQuality = FilterQuality.medium,
  );

  void clear() {
    for (final i in _images.values) {
      i.dispose();
    }
    _images.clear();
    _pixels = 0;
  }
}
