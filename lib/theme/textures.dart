import 'dart:ui' as ui;

import 'package:flutter/services.dart';

/// Seamless noise used by carved wood and sand.
enum GrainTexture {
  wood('assets/textures/wood_grain.png'),
  sand('assets/textures/sand_grain.png');

  const GrainTexture(this.asset);
  final String asset;
  static final _images = <GrainTexture, ui.Image>{};
  ui.Image? get image => _images[this];

  static Future<void> load() => Future.wait([
    for (final t in values)
      if (t.image == null)
        rootBundle.load(t.asset).then((data) async {
          final codec = await ui.instantiateImageCodec(
            data.buffer.asUint8List(),
          );
          _images[t] = (await codec.getNextFrame()).image;
        }),
  ]);
}
