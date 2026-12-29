import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/ad_service.dart';
import 'data/haptic_service.dart';
import 'data/save_repository.dart';
import 'data/sound_service.dart';
import 'theme/textures.dart';
import 'view/app.dart';
import 'view_model/ad_view_model.dart';
import 'view_model/save_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarContrastEnforced: false,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  final (prefs, haptics, _) = await (
    SharedPreferences.getInstance(),
    HapticService.detect(),
    GrainTexture.load(),
  ).wait;
  final saves = PrefsSaveRepository(prefs), sounds = AudioSoundService();
  sounds.prepare(saves.load().settings.world);
  final ads = AdMobService.detect();
  runApp(
    ProviderScope(
      overrides: [
        saveRepositoryProvider.overrideWithValue(saves),
        soundServiceProvider.overrideWithValue(sounds),
        hapticServiceProvider.overrideWithValue(haptics),
        adServiceProvider.overrideWithValue(ads),
      ],
      child: const TicTacToeApp(),
    ),
  );
  if (ads is AdMobService) unawaited(ads.init());
}
