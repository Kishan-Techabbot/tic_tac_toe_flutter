import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../art/worlds/icons.dart';
import '../../data/haptic_service.dart';
import '../../model/world.dart';
import '../../view_model/navigation_view_model.dart';
import '../../view_model/overlay_view_model.dart';
import '../../view_model/save_view_model.dart';
import '../effects/anim.dart';
import '../widgets/art_widgets.dart';
import '../widgets/controls.dart';
import '../widgets/dress.dart';
import '../widgets/layout.dart';
import '../widgets/paint_box.dart';
import '../widgets/text.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = context.metrics,
        r = m.r,
        set = ref.watch(settingsProvider),
        save = ref.read(saveProvider.notifier),
        overlay = ref.read(overlayProvider.notifier),
        cues = ref.read(feedbackProvider);
    void confirm(
      String title,
      String text,
      String yes,
      Glyph glyph,
      VoidCallback then,
    ) => overlay.open(
      ConfirmContent(
        title: title,
        text: text,
        yes: yes,
        glyph: glyph,
        onYes: then,
      ),
    );
    final rows = [
      _SettingRow(
        Glyph.sound,
        'Sound',
        toggled: set.sound,
        onTap: () {
          save.setSettings(set.copyWith(sound: !set.sound));
          if (!set.sound) cues.click();
        },
      ),
      Opacity(
        opacity: set.sound ? 1 : .6,
        child: _SettingBody(
          Glyph.bars,
          'Volume',
          trailing: VolumeSlider(
            value: set.volume,
            enabled: set.sound,
            onDone: (v) {
              save.setSettings(ref.read(settingsProvider).copyWith(volume: v));
              cues.click();
            },
          ),
        ),
      ),
      _SettingRow(
        Glyph.vibrate,
        'Vibration',
        toggled: set.vibration,
        note: ref.watch(hapticServiceProvider).supported
            ? null
            : 'Not supported on this device',
        onTap: () {
          save.setSettings(set.copyWith(vibration: !set.vibration));
          if (!set.vibration) cues.buzz(Buzz.move);
        },
      ),
      _SettingRow(
        Glyph.palette,
        'World: ${World.of(set.world).name}',
        onTap: () => ref.go(Place.worlds),
      ),
      _SettingRow(
        Glyph.info,
        'About the game',
        onTap: () => overlay.open(const AboutContent()),
      ),
      _SettingRow(
        Glyph.shield,
        'Privacy policy',
        onTap: () => ref.go(Place.privacy),
      ),
      _SettingRow(
        Glyph.restart,
        'Reset statistics',
        danger: true,
        onTap: () => confirm(
          'Reset statistics?',
          'Your wins, losses and streaks go back to zero.',
          'Reset',
          Glyph.restart,
          () {
            save.resetStats();
            overlay.toast('Statistics reset');
          },
        ),
      ),
      _SettingRow(
        Glyph.trash,
        'Reset Game',
        danger: true,
        onTap: () => confirm(
          'Reset game?',
          'This erases player names, characters and all your statistics. It cannot be undone.',
          'Erase',
          Glyph.trash,
          () {
            save.resetGame();
            overlay.toast('Game reset', 'Fresh start');
          },
        ),
      ),
    ];
    return PageFrame(
      title: 'Settings',
      child: CenteredScroll(
        top: !m.wide,
        padding: contentPadding(context),
        builder: (context, _) => m.wide
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: gapped(r(.8), [
                  for (var i = 0; i < rows.length; i += 2)
                    Row(
                      children: gapped(r(.8), axis: Axis.horizontal, [
                        Expanded(child: rows[i]),
                        Expanded(child: rows[i + 1]),
                      ]),
                    ),
                ]),
              )
            : Column(children: gapped(r(.8), rows)),
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow(
    this.glyph,
    this.label, {
    required this.onTap,
    this.toggled,
    this.note,
    this.danger = false,
  });
  final Glyph glyph;
  final String label;
  final String? note;
  final VoidCallback onTap;
  final bool? toggled;
  final bool danger;
  @override
  Widget build(BuildContext context) => Press(
    scale: 1,
    onTap: (_) => onTap(),
    label: note == null ? label : '$label. $note',
    toggled: toggled,
    child: _SettingBody(
      glyph,
      label,
      note: note,
      danger: danger,
      trailing: toggled == null ? null : _Switch(toggled!),
    ),
  );
}

class _SettingBody extends StatelessWidget {
  const _SettingBody(
    this.glyph,
    this.label, {
    this.note,
    this.danger = false,
    this.trailing,
  });
  final Glyph glyph;
  final String label;
  final String? note;
  final bool danger;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) {
    final r = context.r, skin = context.skin;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: r(3.9)),
      child: Panel(
        padding: EdgeInsets.symmetric(vertical: r(.6), horizontal: r(1)),
        child: Center(
          heightFactor: 1,
          child: LayoutBuilder(
            builder: (context, box) => Row(
              children: [
                SkinIcon(glyph, color: danger ? skin.dangerIcon : null),
                SizedBox(width: r(.9)),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Txt(
                        label,
                        size: 1.12,
                        weight: FontWeight.w800,
                        color: danger ? skin.palette.bad : null,
                      ),
                      if (note != null)
                        Txt.small(note!, color: skin.palette.dim),
                    ],
                  ),
                ),
                if (trailing != null) ...[
                  SizedBox(width: r(.9)),
                  trailing is VolumeSlider
                      ? SizedBox(width: box.maxWidth * .45, child: trailing)
                      : trailing!,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Switch extends StatelessWidget {
  const _Switch(this.on);
  final bool on;
  @override
  Widget build(BuildContext context) {
    final r = context.r, skin = context.skin;
    return SizedBox(
      width: r(3.9),
      height: r(2.1),
      child: LookBox(
        skin.trackLook(on),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            AnimatedPositioned(
              duration: ms(280),
              curve: popCurve,
              left: r(on ? 1.99 : .25),
              top: r(.22),
              width: r(1.66),
              height: r(1.66),
              child: LookBox(skin.knobLook(on)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Follows the finger and reports once it is let go.
class VolumeSlider extends StatefulWidget {
  const VolumeSlider({
    super.key,
    required this.value,
    required this.enabled,
    required this.onDone,
  });
  final double value;
  final bool enabled;
  final void Function(double) onDone;
  @override
  State<VolumeSlider> createState() => _VolumeSliderState();
}

class _VolumeSliderState extends State<VolumeSlider> {
  double? _held;

  @override
  Widget build(BuildContext context) {
    final r = context.r,
        skin = context.skin,
        thumb = r(1.7),
        value = _held ?? widget.value;
    void done(double v) {
      setState(() => _held = null);
      widget.onDone(v);
    }

    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth;
        void move(double x) => setState(
          () => _held =
              ((((x - thumb / 2) / (width - thumb)).clamp(0.0, 1.0)) * 100)
                  .round() /
              100,
        );
        double step(double by) => (value + by).clamp(0, 1);
        return Semantics(
          slider: true,
          label: 'Volume',
          value: '${(value * 100).round()}%',
          increasedValue: '${(step(.1) * 100).round()}%',
          decreasedValue: '${(step(-.1) * 100).round()}%',
          onIncrease: widget.enabled ? () => done(step(.1)) : null,
          onDecrease: widget.enabled ? () => done(step(-.1)) : null,
          child: IgnorePointer(
            ignoring: !widget.enabled,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (d) => move(d.localPosition.dx),
              onTapUp: (_) => done(_held ?? value),
              onHorizontalDragStart: (d) => move(d.localPosition.dx),
              onHorizontalDragUpdate: (d) => move(d.localPosition.dx),
              onHorizontalDragEnd: (_) => done(_held ?? value),
              child: SizedBox(
                height: r(2.75),
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.centerLeft,
                  children: [
                    Container(height: r(.6), color: skin.sliderRest),
                    Container(
                      height: r(.6),
                      width: width * value,
                      color: skin.sliderFill,
                    ),
                    Positioned(
                      left: value * (width - thumb),
                      width: thumb,
                      height: thumb,
                      child: LookBox(skin.thumbLook),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
