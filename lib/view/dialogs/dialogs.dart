import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../art/worlds/icons.dart';
import '../../data/haptic_service.dart';
import '../../theme/skin.dart';
import '../../theme/surface.dart';
import '../../view_model/overlay_view_model.dart';
import '../../view_model/save_view_model.dart';
import '../effects/anim.dart';
import '../widgets/art_widgets.dart';
import '../widgets/controls.dart';
import '../widgets/dress.dart';
import '../widgets/layout.dart';
import '../widgets/logo.dart';
import '../widgets/paint_box.dart';
import '../widgets/text.dart';
import 'result_dialog.dart';

/// Shown on the About card.
const appVersion = '1.1.0';

/// Dimmed backdrop with a card in the middle that scrolls when it is too tall.
class DialogLayer extends ConsumerWidget {
  const DialogLayer(this.entry, {super.key});
  final DialogEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = context.metrics,
        r = m.r,
        content = entry.content,
        overlay = ref.read(overlayProvider.notifier);
    void close() => overlay.close(entry.id);
    final (label, normal, landscape, body) = switch (content) {
      AboutContent() => (
        'About',
        23.0,
        23.0,
        _About(onClose: close),
      ),
      ConfirmContent() => (
        content.title,
        23.0,
        25.0,
        _Confirm(content, onClose: close),
      ),
      PausedContent() => (
        'Paused',
        23.0,
        m.flat ? 32.0 : 25.0,
        _Paused(content, onClose: close),
      ),
      ResultContent() => ('Result', 23.0, 42.0, ResultCard(content) as Widget),
    };
    final width = r(
          m.landscape
              ? landscape
              : m.tabletPortrait
              ? 26
              : normal,
        ),
        result = content is ResultContent;
    final backdrop = SizedBox.expand(
      child: CustomPaint(painter: _Backdrop(context.skin.backdrop)),
    );
    return IgnorePointer(
      ignoring: entry.closing,
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedOpacity(
              opacity: entry.closing ? 0 : 1,
              duration: ms(240),
              curve: Curves.ease,
              child: Anim.from(
                const Pose(opacity: 0),
                duration: 250,
                curve: Curves.ease,
                child: RepaintBoundary(child: backdrop),
              ),
            ),
          ),
          if (result)
            Positioned.fill(
              child: ResultShow(content.result, closing: entry.closing),
            ),
          Positioned.fill(
            child: CenteredScroll(
              padding: EdgeInsets.zero,
              builder: (context, room) => GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTap: entry.dismissible ? close : null,
                child: Container(
                  constraints: BoxConstraints(minHeight: room.height),
                  alignment: Alignment.center,
                  padding: m.safe + EdgeInsets.all(r(1)),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: width),
                    child: GestureDetector(
                      onTap: () {},
                      excludeFromSemantics: true,
                      child: Semantics(
                        scopesRoute: true,
                        namesRoute: true,
                        explicitChildNodes: true,
                        label: label,
                        child: Anim(
                          frames: Frames([
                            (0, Pose.rest),
                            (1, Pose(dy: r(1.5), sx: .88, sy: .88, opacity: 0)),
                          ]),
                          duration: 240,
                          curve: Curves.easeIn,
                          enabled: entry.closing,
                          child: result
                              ? Anim.from(
                                  const Pose(opacity: 0),
                                  duration: 200,
                                  curve: Curves.ease,
                                  child: body,
                                )
                              : Anim.from(
                                  Pose(
                                    dy: r(2.2),
                                    sx: .82,
                                    sy: .82,
                                    opacity: 0,
                                  ),
                                  duration: 420,
                                  child: body,
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Backdrop extends CustomPainter {
  _Backdrop(this.fills);
  final List<Fill> fills;
  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    for (final f in fills.reversed) {
      paintFill(canvas, f, box);
    }
  }

  @override
  bool shouldRepaint(_Backdrop old) => false;
}

class _Card extends StatelessWidget {
  const _Card({required this.children, this.padding});
  final List<Widget> children;
  final EdgeInsets? padding;
  @override
  Widget build(BuildContext context) {
    final r = context.r;
    return Panel(
      padding: padding ?? EdgeInsets.fromLTRB(r(1.3), r(1.5), r(1.3), r(1.4)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: gapped(r(.85), children),
      ),
    );
  }
}

Widget _title(BuildContext context, String text) => Semantics(
  header: true,
  child: Txt.title(
    text,
    size: 1.7,
    tone: context.skin.title,
    align: TextAlign.center,
  ),
);

class _About extends StatelessWidget {
  const _About({required this.onClose});
  final VoidCallback onClose;
  @override
  Widget build(BuildContext context) {
    final m = context.metrics,
        logo = Logo(iconWidth: m.r(9), titleSize: m.plainLogoTitle);
    return _Card(
      children: [
        // The logo is drawn smaller than the room it takes, and never wider than the card.
        LayoutBuilder(
          builder: (_, box) => Transform.scale(
            scale: .86,
            child: OverflowBox(
              fit: OverflowBoxFit.deferToChild,
              maxWidth: box.maxWidth / .86,
              child: FittedBox(fit: BoxFit.scaleDown, child: logo),
            ),
          ),
        ),
        const Txt(
          'Line up three before your rival does. Six worlds, three opponents, and one of them never loses.',
          align: TextAlign.center,
        ),
        const Txt(
          'No account needed, and your progress stays on this device. The Android version shows ads from Google AdMob.',
          align: TextAlign.center,
        ),
        Txt.small(
          'Version $appVersion',
          color: context.skin.palette.dim,
          align: TextAlign.center,
        ),
        SkinButton('Close', kind: ButtonKind.primary, onTap: onClose),
      ],
    );
  }
}

class _Confirm extends StatelessWidget {
  const _Confirm(this.ask, {required this.onClose});
  final ConfirmContent ask;
  final VoidCallback onClose;
  @override
  Widget build(BuildContext context) => _Card(
    children: [
      Center(child: SkinIcon(ask.glyph, size: 3)),
      _title(context, ask.title),
      Txt(ask.text, align: TextAlign.center),
      Row(
        children: gapped(context.r(.7), axis: Axis.horizontal, [
          Expanded(child: SkinButton('Cancel', onTap: onClose)),
          Expanded(
            child: SkinButton(
              ask.yes,
              kind: ButtonKind.danger,
              onTap: () {
                onClose();
                ask.onYes();
              },
            ),
          ),
        ]),
      ),
    ],
  );
}

class _Paused extends ConsumerWidget {
  const _Paused(this.content, {required this.onClose});
  final PausedContent content;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = context.metrics,
        r = m.r,
        set = ref.watch(settingsProvider),
        save = ref.read(saveProvider.notifier);
    final parts = [
      _title(context, 'Paused'),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconPress(
            set.sound ? Glyph.sound : Glyph.mute,
            label: 'Sound',
            big: true,
            toggled: set.sound,
            onTap: () => save.setSettings(set.copyWith(sound: !set.sound)),
          ),
          SizedBox(width: r(.7)),
          IconPress(
            Glyph.vibrate,
            label: 'Vibration',
            big: true,
            toggled: set.vibration,
            onTap: () {
              save.setSettings(set.copyWith(vibration: !set.vibration));
              if (!set.vibration) ref.read(feedbackProvider).buzz(Buzz.move);
            },
          ),
        ],
      ),
      SkinButton(
        'Resume',
        kind: ButtonKind.primary,
        glyph: Glyph.play,
        onTap: onClose,
      ),
      SkinButton(
        'Restart round',
        glyph: Glyph.restart,
        onTap: content.onRestart,
      ),
      SkinButton('Main menu', glyph: Glyph.home, onTap: content.onMenu),
    ];
    if (!m.flat) return _Card(children: parts);
    return _Card(
      padding: EdgeInsets.all(r(1.1)),
      children: [
        for (var i = 0; i < parts.length; i += 2)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: i == 0
                  ? CrossAxisAlignment.start
                  : CrossAxisAlignment.stretch,
              children: gapped(r(.85), axis: Axis.horizontal, [
                Expanded(child: parts[i]),
                Expanded(
                  child: i + 1 < parts.length ? parts[i + 1] : const SizedBox(),
                ),
              ]),
            ),
          ),
      ],
    );
  }
}

/// A banner that drops in from the top.
class ToastBanner extends StatelessWidget {
  const ToastBanner(this.toast, {super.key});
  final Toast toast;
  @override
  Widget build(BuildContext context) {
    final m = context.metrics, r = m.r, skin = context.skin;
    return Positioned(
      top: m.safe.top + r(.7),
      left: 0,
      right: 0,
      child: IgnorePointer(
        child: Center(
          child: Anim(
            frames: const Frames([(0, Pose.rest), (1, Pose(fy: -1.8))]),
            duration: 300,
            curve: Curves.easeIn,
            enabled: toast.closing,
            child: Anim.from(
              const Pose(fy: -1.6),
              duration: 450,
              child: Semantics(
                liveRegion: true,
                child: Panel(
                  padding: EdgeInsets.fromLTRB(r(.7), r(.55), r(1.3), r(.6)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Anim.from(
                        const Pose(sx: 0, sy: 0, rot: -200),
                        duration: 700,
                        delay: 200,
                        child: SizedBox.square(
                          dimension: r(2.9),
                          child: LookBox(
                            skin.medalLook,
                            child: Center(
                              child: SkinIcon(
                                Glyph.check,
                                size: 1.6,
                                color: skin.medalIcon,
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: r(.8)),
                      Flexible(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Txt(toast.title, weight: FontWeight.w800),
                            if (toast.text.isNotEmpty)
                              Txt.small(toast.text, color: skin.palette.dim),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
