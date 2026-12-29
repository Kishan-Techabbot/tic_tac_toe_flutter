import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../art/worlds/icons.dart';
import '../../model/game.dart';
import '../../model/match.dart';
import '../../model/rival.dart';
import '../../model/save_data.dart';
import '../../theme/skin.dart';
import '../../view_model/navigation_view_model.dart';
import '../../view_model/save_view_model.dart';
import '../../view_model/screen_view_models.dart';
import '../effects/anim.dart';
import '../widgets/art_widgets.dart';
import '../widgets/controls.dart';
import '../widgets/dress.dart';
import '../widgets/layout.dart';
import '../widgets/paint_box.dart';
import '../widgets/text.dart';

/* ---------- computer or friend ---------- */

class ModesScreen extends ConsumerWidget {
  const ModesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = context.metrics,
        r = m.r,
        save = ref.watch(saveProvider),
        row = m.wide || m.landscape;
    return PageFrame(
      title: 'Choose a mode',
      child: CenteredScroll(
        padding: contentPadding(context),
        builder: (context, room) {
          final least = m.landscape
              ? 0.0
              : m.wide
              ? min(r(22), room.height)
              : max(r(10.5), min(r(17), (room.height - r(.8)) / 2));
          final cards = [
            _ModeCard(
              save.profile.avatar,
              'medium',
              Glyph.bot,
              'Vs computer',
              'Three rivals, from gentle to ruthless',
              least,
              100,
              () => ref.go(Place.difficulty),
            ),
            _ModeCard(
              save.profile.avatar,
              save.guest.avatar,
              Glyph.users,
              'Vs friend',
              'Pass and play on this device',
              least,
              200,
              () => ref.go(Place.versus),
            ),
          ];
          return row
              ? Row(
                  children: gapped(r(.8), axis: Axis.horizontal, [
                    for (final c in cards) Expanded(child: c),
                  ]),
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: gapped(r(.8), cards),
                );
        },
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard(
    this.left,
    this.right,
    this.glyph,
    this.title,
    this.text,
    this.least,
    this.delay,
    this.onTap,
  );
  final String left, right, title, text;
  final Glyph glyph;
  final double least;
  final int delay;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final m = context.metrics, r = m.r, face = r(m.wide ? 5 : 5.6);
    return Lift(
      delay: delay,
      child: Press(
        onTap: (_) => onTap(),
        label: '$title. $text',
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: least),
          child: Panel(
            padding: EdgeInsets.zero,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: r(1.1),
                    vertical: r(m.landscape ? 1.5 : 1.1),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: gapped(
                            r(m.wide ? .6 : 1),
                            axis: Axis.horizontal,
                            [
                              Avatar(left, size: face, tone: AvatarTone.x),
                              Txt.title(
                                'VS',
                                size: 1.7,
                                line: 1.25,
                                tone: context.skin.versus,
                              ),
                              Avatar(right, size: face, tone: AvatarTone.o),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: r(.8)),
                      Txt.title(
                        title,
                        size: 1.65,
                        tone: context.skin.title,
                        align: TextAlign.center,
                      ),
                      SizedBox(height: r(.2)),
                      Txt.small(
                        text,
                        size: .95,
                        color: context.skin.palette.dim,
                        align: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: r(.9),
                  right: r(.9),
                  child: SkinIcon(glyph, size: 1.8),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/* ---------- pick a rival ---------- */

class DifficultyScreen extends ConsumerWidget {
  const DifficultyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = context.metrics,
        r = m.r,
        picked = ref.watch(difficultyProvider),
        world = ref.watch(worldProvider),
        vm = ref.read(difficultyProvider.notifier);
    return PageFrame(
      title: 'Pick a rival',
      foot: SkinButton(
        'Face ${world.rival(picked)}',
        kind: ButtonKind.primary,
        glyph: Glyph.play,
        onTap: vm.start,
      ),
      child: CenteredScroll(
        padding: contentPadding(context),
        builder: (context, room) {
          final height = m.landscape
              ? 0.0
              : min(r(9.5), (room.height - r(1.6)) / 3);
          final cards = [
            for (final d in Difficulty.values)
              Lift(
                delay: 90 + d.index * 45,
                child: Press(
                  onTap: (_) => vm.pick(d),
                  label: '${d.label}. ${world.rival(d)}. ${d.blurb}',
                  selected: d == picked,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: max(0, height)),
                    child: _LevelCard(d, world.rival(d), d == picked),
                  ),
                ),
              ),
          ];
          return m.landscape
              ? Row(
                  children: gapped(r(.8), axis: Axis.horizontal, [
                    for (final c in cards) Expanded(child: c),
                  ]),
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: gapped(r(.8), cards),
                );
        },
      ),
    );
  }
}

class _LevelCard extends StatelessWidget {
  const _LevelCard(this.level, this.name, this.picked);
  final Difficulty level;
  final String name;
  final bool picked;

  @override
  Widget build(BuildContext context) {
    final m = context.metrics,
        r = m.r,
        skin = context.skin,
        color = skin.palette.level(level),
        centre = m.landscape;
    final text = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: centre
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: gapped(r(.18), [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Txt.title(level.label, size: 1.5, tone: skin.title),
            ),
            SizedBox(width: r(.6)),
            Pips(level.pips, color),
          ],
        ),
        Txt(name, weight: FontWeight.w800, color: color),
        Txt.small(
          level.blurb,
          line: 1.2,
          color: skin.palette.dim,
          align: centre ? TextAlign.center : null,
        ),
      ]),
    );
    final face = Avatar(
      level.name,
      size: r(
        m.flat
            ? 4.2
            : m.landscape
            ? 7.5
            : 5.3,
      ),
    );
    return Panel(
      kind: picked ? PanelKind.levelPicked : PanelKind.level,
      mark: color,
      padding: centre
          ? EdgeInsets.fromLTRB(r(.9), r(1.2), r(.9), r(1.3))
          : EdgeInsets.fromLTRB(r(.85), r(.85), r(1), r(.9)),
      child: centre
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                face,
                SizedBox(height: r(m.flat ? .4 : .8)),
                text,
              ],
            )
          : Row(
              children: [
                face,
                SizedBox(width: r(.9)),
                Expanded(child: text),
                if (!m.tiny) ...[
                  SizedBox(width: r(.9)),
                  SkinIcon(level.glyph, size: 1.9, color: color),
                ],
              ],
            ),
    );
  }
}

/* ---------- names and characters ---------- */

/// One seat edits your own player; two seats set up a match between friends.
class PlayersScreen extends ConsumerStatefulWidget {
  const PlayersScreen({super.key, required this.match});
  final bool match;
  @override
  ConsumerState<PlayersScreen> createState() => _PlayersScreenState();
}

class _PlayersScreenState extends ConsumerState<PlayersScreen> {
  late final _mine = TextEditingController(
        text: ref.read(saveProvider).profile.name,
      ),
      _guest = TextEditingController(text: ref.read(saveProvider).guest.name);

  @override
  void dispose() {
    _mine.dispose();
    _guest.dispose();
    super.dispose();
  }

  void _save() => ref
      .read(playersProvider.notifier)
      .save(_mine.text, widget.match ? _guest.text : null);

  void _done() {
    _save();
    final nav = ref.read(navigationProvider.notifier);
    widget.match ? nav.startMatch(MatchMode.pvp) : nav.back();
  }

  void _openRecord() {
    _save(); // keep a half-finished name or character change
    ref.go(Place.stats);
  }

  @override
  Widget build(BuildContext context) {
    final m = context.metrics,
        r = m.r,
        draft = ref.watch(playersProvider),
        vm = ref.read(playersProvider.notifier),
        match = widget.match;
    final mine = _Seat(
      title: match ? 'Player 1' : 'Name',
      mark: Mark.x,
      name: _mine,
      picked: draft.profile,
      onPick: vm.pickProfile,
      delay: 100,
    );
    final guest = _Seat(
      title: 'Player 2',
      mark: Mark.o,
      name: _guest,
      picked: draft.guest,
      taken: draft.profile,
      onPick: vm.pickGuest,
      delay: 200,
    );
    final versus = Txt.title(
      'VS',
      size: 2.1,
      line: 1.25,
      tone: context.skin.versus,
    );
    final record = RecordStrip(
      ref.watch(saveProvider.select((s) => s.stats.overall)),
      onTap: _openRecord,
    );
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    Widget capped(Widget c, double most) => Expanded(
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: r(most)),
          child: c,
        ),
      ),
    );

    return PageFrame(
      title: match ? 'Two players' : 'Your player',
      foot: SkinButton(
        match ? 'Start match' : 'Save',
        kind: ButtonKind.primary,
        glyph: match ? Glyph.play : Glyph.check,
        onTap: _done,
      ),
      child: CenteredScroll(
        padding: contentPadding(context) + EdgeInsets.only(bottom: keyboard),
        builder: (context, room) {
          if (m.landscape) {
            final most = m.flat ? 28.0 : 30.0;
            return Row(
              children: gapped(
                r(.8),
                axis: Axis.horizontal,
                match
                    ? [capped(mine, most), versus, capped(guest, most)]
                    : [
                        capped(mine, most),
                        SizedBox(
                          width: min(r(24), (room.width - r(.8)) / 2),
                          child: record,
                        ),
                      ],
              ),
            );
          }
          if (!match) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: gapped(r(.8), [mine, record]),
            );
          }
          // The badge overlaps both seats.
          return Stack(
            alignment: Alignment.center,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  mine,
                  SizedBox(height: r(2.025)),
                  guest,
                ],
              ),
              versus,
            ],
          );
        },
      ),
    );
  }
}

class _Seat extends StatelessWidget {
  const _Seat({
    required this.title,
    required this.mark,
    required this.name,
    required this.picked,
    this.taken,
    required this.onPick,
    required this.delay,
  });
  final String title, picked;
  final Mark mark;
  final TextEditingController name;
  final String? taken;
  final void Function(String id) onPick;
  final int delay;

  @override
  Widget build(BuildContext context) {
    final r = context.r;
    return Lift(
      delay: delay,
      child: Panel(
        padding: EdgeInsets.all(r(1)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                SizedBox.square(dimension: r(3.3), child: Piece(mark)),
                SizedBox(width: r(.8)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Txt.small(title, color: context.skin.palette.dim),
                      SizedBox(height: r(.2)),
                      _NameField(name, title),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: r(.9)),
            Row(
              children: gapped(r(.7), axis: Axis.horizontal, [
                for (final id in avatarSlots)
                  Expanded(
                    child: _Pick(
                      id,
                      on: id == picked,
                      taken: id == taken,
                      onTap: () => onPick(id),
                    ),
                  ),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

class _NameField extends StatelessWidget {
  const _NameField(this.name, this.label);
  final TextEditingController name;
  final String label;
  @override
  Widget build(BuildContext context) {
    final r = context.r, ink = context.skin.palette.ink;
    return LookBox(
      context.skin.fieldLook,
      padding: EdgeInsets.symmetric(horizontal: r(.8)),
      child: SizedBox(
        height: r(3),
        child: Row(
          children: [
            Expanded(
              child: Material(
                type: MaterialType.transparency,
                child: TextField(
                  controller: name,
                  maxLength: nameMaxLength,
                  autocorrect: false,
                  enableSuggestions: false,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  cursorColor: ink,
                  style: letters(
                    size: max(16, r(1.15)),
                    color: ink,
                    weight: FontWeight.w800,
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    isCollapsed: true,
                    counterText: '',
                    semanticCounterText: '',
                    hintText: label,
                    hintStyle: letters(
                      size: max(16, r(1.15)),
                      color: ink.withValues(alpha: .4),
                      weight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
            const SkinIcon(Glyph.pencil, size: 1.2),
          ],
        ),
      ),
    );
  }
}

class _Pick extends StatelessWidget {
  const _Pick(
    this.id, {
    required this.on,
    required this.taken,
    required this.onTap,
  });
  final String id;
  final bool on, taken;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Consumer(
    builder: (context, ref, _) => Press(
      onTap: taken ? null : (_) => onTap(),
      label: ref.watch(worldProvider).characters[avatarSlots.indexOf(id)],
      selected: on,
      child: LayoutBuilder(
        builder: (context, box) {
          final face = Avatar(
            id,
            size: min(box.maxWidth, context.r(5)),
            tone: on ? AvatarTone.picked : AvatarTone.plain,
            tint: taken ? const Pose(saturation: .1, bright: .55) : null,
          );
          return Center(
            heightFactor: 1,
            child: AnimatedScale(
              scale: on ? 1.06 : 1,
              duration: ms(200),
              curve: popCurve,
              child: face,
            ),
          );
        },
      ),
    ),
  );
}
