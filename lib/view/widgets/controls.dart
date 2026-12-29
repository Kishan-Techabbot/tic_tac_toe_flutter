import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../art/worlds/icons.dart';
import '../../model/save_data.dart';
import '../../theme/skin.dart';
import '../../view_model/navigation_view_model.dart';
import '../../view_model/save_view_model.dart';
import '../../view_model/screen_view_models.dart';
import '../effects/anim.dart';
import 'art_widgets.dart';
import 'dress.dart';
import 'layout.dart';
import 'paint_box.dart';
import 'text.dart';

/// Makes anything tappable: it sinks a little, clicks and buzzes.
class Press extends ConsumerStatefulWidget {
  const Press({
    super.key,
    required this.onTap,
    this.label,
    this.silent = false,
    this.scale = .95,
    this.selected,
    this.toggled,
    this.child,
    this.builder,
  });
  final void Function(Offset at)? onTap;
  final String? label;
  final bool silent;
  final double scale;
  final bool? selected, toggled;
  final Widget? child;

  /// Instead of [child], when only part of it should sink.
  final Widget Function(Widget Function(Widget part) sink)? builder;
  @override
  ConsumerState<Press> createState() => _PressState();
}

class _PressState extends ConsumerState<Press> {
  bool _down = false;
  void _set(bool v) {
    if (mounted && _down != v) setState(() => _down = v);
  }

  Widget _sink(Widget part) => AnimatedScale(
    scale: _down ? widget.scale : 1,
    duration: ms(140),
    curve: outCurve,
    child: part,
  );

  void _fire(Offset at) {
    if (!widget.silent) ref.read(feedbackProvider).click();
    widget.onTap!(at);
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: widget.onTap != null,
    label: widget.label,
    selected: widget.selected,
    toggled: widget.toggled,
    excludeSemantics: widget.label != null,
    onTap: widget.onTap == null
        ? null
        : () => _fire(
            (context.findRenderObject()! as RenderBox).localToGlobal(
              (context.size ?? Size.zero).center(Offset.zero),
            ),
          ),
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTapDown: widget.onTap == null ? null : (_) => _set(true),
      onTapCancel: () => _set(false),
      onTapUp: widget.onTap == null
          ? null
          : (d) {
              _set(false);
              _fire(d.globalPosition);
            },
      child: widget.builder?.call(_sink) ?? _sink(widget.child!),
    ),
  );
}

/// A labelled button. Sizes in rems.
class SkinButton extends StatelessWidget {
  const SkinButton(
    this.label, {
    super.key,
    required this.onTap,
    this.kind = ButtonKind.secondary,
    this.glyph,
    this.minHeight,
    this.size,
    this.side = 1.1,
  });
  final String label;
  final VoidCallback onTap;
  final ButtonKind kind;
  final Glyph? glyph;
  final double? minHeight, size;
  final double side;

  @override
  Widget build(BuildContext context) {
    final skin = context.skin,
        r = context.r,
        primary = kind == ButtonKind.primary;
    return Press(
      onTap: (_) => onTap(),
      label: label,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: r(minHeight ?? (primary ? 3.5 : 3.1)),
        ),
        child: LookBox(
          skin.buttonLook(kind),
          padding: EdgeInsets.symmetric(vertical: r(.5), horizontal: r(side)),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            // A label that does not fit gets smaller instead of breaking.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (glyph != null) ...[
                    SkinIcon(glyph!, ink: skin.buttonIcon(kind)),
                    SizedBox(width: r(.5)),
                  ],
                  Txt.title(
                    label,
                    size: size ?? (primary ? 1.35 : 1.12),
                    tone: skin.buttonText(kind),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A round icon button.
class IconPress extends StatelessWidget {
  const IconPress(
    this.glyph, {
    super.key,
    required this.label,
    required this.onTap,
    this.big = false,
    this.toggled,
  });
  final Glyph glyph;
  final String label;
  final VoidCallback onTap;
  final bool big;
  final bool? toggled;
  @override
  Widget build(BuildContext context) => Press(
    onTap: (_) => onTap(),
    label: label,
    toggled: toggled,
    child: Opacity(
      opacity: toggled == false ? .55 : 1,
      child: SizedBox.square(
        dimension: context.r(big ? 4.2 : 3),
        child: LookBox(
          context.skin.iconButtonLook,
          child: Center(child: SkinIcon(glyph, size: big ? 2.1 : 1.5)),
        ),
      ),
    ),
  );
}

/// Title bar with a back button, then the page's content and an optional foot.
class PageFrame extends ConsumerWidget {
  const PageFrame({
    super.key,
    required this.title,
    required this.child,
    this.foot,
  });
  final String title;
  final Widget child;
  final Widget? foot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = context.metrics, r = m.r;
    Widget narrow(Widget c) => Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: m.contentWidth),
        child: c,
      ),
    );
    return Column(
      children: [
        narrow(
          Padding(
            padding: EdgeInsets.only(bottom: r(.5)),
            child: Row(
              children: [
                SizedBox(
                  width: r(3.1),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: IconPress(
                      Glyph.back,
                      label: 'Back',
                      onTap: () => goBack(ref),
                    ),
                  ),
                ),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Txt.title(
                      title,
                      size: 1.75,
                      tone: context.skin.headTitle,
                      align: TextAlign.center,
                    ),
                  ),
                ),
                SizedBox(width: r(3.1)),
              ],
            ),
          ),
        ),
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: m.contentWidth),
              child: child,
            ),
          ),
        ),
        if (foot != null)
          Padding(
            padding: EdgeInsets.only(top: r(.5)),
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: r(24)),
                child: SizedBox(width: double.infinity, child: foot),
              ),
            ),
          ),
      ],
    );
  }
}

/// Padding inside every page's scrolling part.
EdgeInsets contentPadding(BuildContext context, {double side = .2}) =>
    EdgeInsets.fromLTRB(
      context.r(side),
      context.r(.5),
      context.r(side),
      context.r(1.2),
    );

/// Won, lost, drawn. Opens the full record.
class RecordStrip extends StatelessWidget {
  const RecordStrip(this.tally, {super.key, required this.onTap});
  final Tally tally;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final r = context.r, p = context.skin.palette;
    return Press(
      scale: .97,
      onTap: (_) => onTap(),
      label:
          'Your record: ${tally.wins} won, ${tally.losses} lost, ${tally.draws} drawn. Show details',
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: r(4.1)),
        child: Panel(
          padding: EdgeInsets.fromLTRB(r(.9), r(.5), r(.9), r(.6)),
          child: Center(
            heightFactor: 1,
            child: Row(
              children: gapped(r(.4), axis: Axis.horizontal, [
                for (final (n, label, color) in [
                  (tally.wins, 'Won', p.good),
                  (tally.losses, 'Lost', p.bad),
                  (tally.draws, 'Drawn', p.accent),
                ])
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Txt.title('$n', size: 1.75, line: 1, color: color),
                        SizedBox(height: r(.1)),
                        Txt.small(label, line: 1.1, color: p.dim),
                      ],
                    ),
                  ),
                const SkinIcon(Glyph.bars, size: 1.8),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// Strength of a rival, one to three.
class Pips extends StatelessWidget {
  const Pips(this.count, this.color, {super.key});
  final int count;
  final Color color;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: gapped(context.r(.22), axis: Axis.horizontal, [
      for (var i = 1; i <= 3; i++)
        SizedBox.square(
          dimension: context.r(.62),
          child: LookBox(context.skin.pipLook(i <= count, color)),
        ),
    ]),
  );
}

/// Goes somewhere.
extension GoTo on WidgetRef {
  void go(Place p) => read(navigationProvider.notifier).go(p);
}

/// Cards settle into place one after another.
class Lift extends StatelessWidget {
  const Lift({super.key, required this.delay, required this.child});
  final int delay;
  final Widget child;
  @override
  Widget build(BuildContext context) => Anim.from(
    Pose(dy: context.r(1.1), sx: .96, sy: .96),
    duration: 450,
    delay: delay,
    child: child,
  );
}
