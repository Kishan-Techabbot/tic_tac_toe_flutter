import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../model/world.dart';
import '../theme/metrics.dart';
import '../theme/skin.dart';
import '../view_model/ad_view_model.dart';
import '../view_model/match_view_model.dart';
import '../view_model/navigation_view_model.dart';
import '../view_model/overlay_view_model.dart';
import '../view_model/portal_view_model.dart';
import '../view_model/save_view_model.dart';
import '../view_model/screen_view_models.dart';
import 'dialogs/dialogs.dart';
import 'effects/anim.dart';
import 'effects/effects.dart';
import 'scene/scene_view.dart';
import 'screens/game_screen.dart';
import 'screens/home_screen.dart';
import 'screens/privacy_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/setup_screens.dart';
import 'screens/splash_screen.dart';
import 'screens/stats_screen.dart';
import 'screens/worlds_screen.dart';
import 'widgets/ad_banner.dart';
import 'widgets/dress.dart';

class TicTacToeApp extends StatelessWidget {
  const TicTacToeApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Tic Tac Toe',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      brightness: Brightness.dark,
      splashFactory: NoSplash.splashFactory,
    ),
    home: const Shell(),
  );
}

/// The layers of the app: scene, ambient sparks, screens, ad, dialogs, bursts, banners, portal.
class Shell extends ConsumerStatefulWidget {
  const Shell({super.key});
  @override
  ConsumerState<Shell> createState() => _ShellState();
}

class _ShellState extends ConsumerState<Shell> {
  late final AppLifecycleListener _life;

  @override
  void initState() {
    super.initState();
    _life = AppLifecycleListener(
      onHide: _hidden,
      onShow: () => ref.read(effectsProvider).resume(),
    );
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  /// Leaving the app pauses a running match.
  void _hidden() {
    ref.read(effectsProvider).pause();
    final visit = ref.read(navigationProvider).current;
    if (visit.place == Place.game) {
      ref.read(matchProvider(visit).notifier).openPause();
    }
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context),
        size = media.size,
        world = ref.watch(worldIdProvider),
        fx = ref.read(effectsProvider);
    final overlays = ref.watch(overlayProvider),
        portal = ref.watch(portalProvider);
    if (size.isEmpty) return const SizedBox();
    fx.configure(world, size, media.disableAnimations);
    ref.listen(portalProvider, (old, now) {
      if (now != null && now.arrived && !(old?.arrived ?? false)) {
        fx.burst(
          size.center(Offset.zero),
          count: 40,
          power: 520,
          size: (10, 30),
          life: (.6, 1.3),
        );
      }
    });
    ref.listen(
      navigationProvider,
      (_, _) => FocusManager.instance.primaryFocus?.unfocus(),
    );
    final metrics = Metrics(size, media.viewPadding),
        skin = Skin.of(world, metrics.rem),
        covered = overlays.top != null;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (_, _) {
        if (!goBack(ref)) SystemNavigator.pop();
      },
      // Lettering is part of the artwork here: it scales with the screen instead of the system text size.
      child: MediaQuery(
        data: media.copyWith(textScaler: TextScaler.noScaling, boldText: false),
        child: Dress(
          skin: skin,
          metrics: metrics,
          child: ColoredBox(
            color: skin.palette.bg,
            child: Stack(
              fit: StackFit.expand,
              children: [
                SceneView(world, key: ValueKey(world)),
                fx.backLayer,
                ExcludeSemantics(
                  excluding: covered,
                  child: IgnorePointer(
                    ignoring: covered,
                    child: const _Screens(),
                  ),
                ),
                IgnorePointer(ignoring: covered, child: const BannerLayer()),
                for (final d in overlays.dialogs)
                  DialogLayer(d, key: ValueKey(d.id)),
                fx.frontLayer,
                if (overlays.toast != null)
                  ToastBanner(
                    overlays.toast!,
                    key: ValueKey(('toast', overlays.toast!.id)),
                  ),
                if (portal != null) _PortalWipe(portal),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows the current screen and lets the previous one slide away.
class _Screens extends ConsumerStatefulWidget {
  const _Screens();
  @override
  ConsumerState<_Screens> createState() => _ScreensState();
}

class _Leaving {
  _Leaving(this.visit, this.direction);
  final Visit visit;
  final Direction direction;
}

class _ScreensState extends ConsumerState<_Screens> {
  final _leaving = <_Leaving>[];

  Widget _screen(Visit v) {
    final screen = switch (v.place) {
      Place.splash => const SplashScreen(),
      Place.home => const HomeScreen(),
      Place.modes => const ModesScreen(),
      Place.difficulty => const DifficultyScreen(),
      Place.versus => const PlayersScreen(match: true),
      Place.profile => const PlayersScreen(match: false),
      Place.worlds => const WorldsScreen(),
      Place.settings => const SettingsScreen(),
      Place.stats => const StatsScreen(),
      Place.privacy => const PrivacyScreen(),
      Place.game => GameScreen(visit: v),
    };
    if (v.place == Place.splash) return screen;
    return Builder(
      builder: (context) {
        var m = context.metrics;
        // The room is there from the start, so buttons never move when the ad arrives.
        if (ref.watch(adServiceProvider).supported &&
            BannerSpace.places.contains(v.place)) {
          m = Metrics(
            m.size,
            m.safe,
            banner: BannerSpace.heightFor(m.size),
          );
        }
        return Dress(
          skin: context.skin,
          metrics: m,
          child: Padding(padding: m.page, child: screen),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final nav = ref.watch(navigationProvider);
    ref.listen(navigationProvider, (old, now) {
      if (old == null || old.current == now.current) return;
      final gone = _Leaving(old.current, now.direction);
      setState(() => _leaving.add(gone));
      Future.delayed(ms(now.direction == Direction.none ? 0 : 380), () {
        if (mounted) setState(() => _leaving.remove(gone));
      });
    });
    return Stack(
      fit: StackFit.expand,
      children: [
        for (final l in _leaving)
          if (l.visit != nav.current)
            _Turn(
              key: ObjectKey(l.visit),
              direction: l.direction,
              leaving: true,
              child: _screen(l.visit),
            ),
        _Turn(
          key: ObjectKey(nav.current),
          direction: nav.direction,
          leaving: false,
          child: _screen(nav.current),
        ),
      ],
    );
  }
}

class _Turn extends StatefulWidget {
  const _Turn({
    super.key,
    required this.direction,
    required this.leaving,
    required this.child,
  });
  final Direction direction;
  final bool leaving;
  final Widget child;
  @override
  State<_Turn> createState() => _TurnState();
}

class _TurnState extends State<_Turn> {
  /// The way it came in must not change when a later screen moves the other way.
  late final Direction _in = widget.direction;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    ignoring: widget.leaving,
    child: ExcludeSemantics(
      excluding: widget.leaving,
      child: Anim(
        frames: Frames([
          (0, Pose.rest),
          (
            1,
            Pose(
              fx: widget.direction == Direction.forward ? -.12 : .16,
              sx: .97,
              sy: .97,
              opacity: 0,
            ),
          ),
        ]),
        duration: 280,
        curve: Curves.easeIn,
        enabled: widget.leaving && widget.direction != Direction.none,
        child: Anim.from(
          Pose(
            fx: _in == Direction.forward ? .16 : -.12,
            sx: .97,
            sy: .97,
            opacity: 0,
          ),
          duration: 380,
          curve: outCurve,
          enabled: _in != Direction.none,
          child: widget.child,
        ),
      ),
    ),
  );
}

/// Two coloured rims and the next world open as circles from the tap.
class _PortalWipe extends StatefulWidget {
  const _PortalWipe(this.portal);
  final Portal portal;
  @override
  State<_PortalWipe> createState() => _PortalWipeState();
}

class _PortalWipeState extends State<_PortalWipe>
    with SingleTickerProviderStateMixin {
  static const _length = 790;
  late final _c = AnimationController(vsync: this, duration: ms(_length))
    ..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final world = World.of(widget.portal.world);
    final layers = [
      ColoredBox(color: Color(world.colors.first)),
      ColoredBox(color: Color(world.spark)),
      RepaintBoundary(child: SceneView(widget.portal.world, still: true)),
    ];
    return IgnorePointer(
      child: AnimatedOpacity(
        opacity: widget.portal.arrived ? 0 : 1,
        duration: ms(380),
        curve: Curves.ease,
        child: Stack(
          fit: StackFit.expand,
          children: [
            for (final (i, layer) in layers.indexed)
              ClipPath(
                clipper: _Hole(widget.portal.origin, _c, const [0, 40, 90][i]),
                child: layer,
              ),
          ],
        ),
      ),
    );
  }
}

class _Hole extends CustomClipper<Path> {
  _Hole(this.at, this.time, this.delay) : super(reclip: time);
  final Offset at;
  final Animation<double> time;
  final int delay;
  @override
  Path getClip(Size size) {
    final reach = Offset(
      max(at.dx, size.width - at.dx),
      max(at.dy, size.height - at.dy),
    ).distance.ceilToDouble();
    final t = const Cubic(.6, 0, .3, 1).transform(
      ((time.value * _PortalWipeState._length - delay) / 700).clamp(0, 1),
    );
    return Path()..addOval(Rect.fromCircle(center: at, radius: reach * t));
  }

  @override
  bool shouldReclip(_Hole old) => old.at != at;
}
