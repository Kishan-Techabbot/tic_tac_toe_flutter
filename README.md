# Tic Tac Toe (tic_tac_toe_mobile)

Six worlds, three rivals, phones and tablets. Everything on screen is drawn in Dart; the app contains no CSS, HTML or SVG.

## Structure (MVVM with Riverpod)

| Folder | What it hold |
| --- | --- |
| `lib/model` | Rules, rivals, save data, worlds and their texts. Plain Dart. |
| `lib/data` | Saving, sound, vibration and ads. |
| `lib/view_model` | Riverpod notifiers: match, navigation, dialogs, save, world travel. |
| `lib/view` | Screens, dialogs, widgets, scenes and effects. |
| `lib/theme` | One skin per world, screen metrics and the painting code. |
| `lib/art` | Drawings as Dart data. `lib/art/worlds/*_art.dart`, `inks`, `icons` and `sprites` are generated. |
| `assets` | Fonts, sounds and two grain textures. |

`tool/generate_art.mjs` turned the template's drawings into Dart. It is a development tool and not part of the app:

    node tool/generate_art.mjs "../../design/Tic Tac Toe"

## Commands

    flutter run
    flutter test
    flutter build apk --release

Render screenshots of every screen and world:

    flutter test test/tool/screenshots_test.dart --dart-define=SHOTS=C:/tmp/shots --dart-define=SIZE=1280x800

## Ads (AdMob, Android only)

- The banner sits at the bottom of the home, settings and game screens (`BannerSpace.places`).
- A full-screen ad comes up when the player taps Rematch or Try Medium/Hard after a win. `winsPerAd` sets how often.
- Unit IDs are in `lib/data/ad_config.dart`, the app ID in `AndroidManifest.xml`. Debug builds always use Google's test ads.

## Before a store release

Set your own application id and signing key in `android/app/build.gradle.kts`; release builds use the debug key for now.
