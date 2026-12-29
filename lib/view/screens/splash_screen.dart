import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../view_model/navigation_view_model.dart';
import '../../view_model/save_view_model.dart';
import '../../view_model/timers.dart';
import '../effects/anim.dart';
import '../effects/effects.dart';
import '../widgets/dress.dart';
import '../widgets/logo.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});
  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  final _timers = Timers(), _logo = GlobalKey();

  @override
  void initState() {
    super.initState();
    _timers.after(1120, _sweep);
    _timers.after(2700, _done);
  }

  @override
  void dispose() {
    _timers.cancel();
    super.dispose();
  }

  /// Sparks follow the line as it strikes through the rings.
  void _sweep() {
    final box = _logo.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;
    final m = context.metrics,
        width = m.splashIcon,
        height = width / context.art.logo.ratio,
        left = box.localToGlobal(
          Offset((box.size.width - width) / 2, height / 2),
        );
    final world = ref.read(worldProvider), fx = ref.read(effectsProvider);
    for (var i = 0; i <= 6; i++) {
      _timers.after(
        i * 45,
        () => fx.burst(
          left + Offset(width * i / 6, 0),
          count: 9,
          power: 190,
          colors: [world.spark, ...world.colors],
        ),
      );
    }
  }

  void _done() => ref.read(navigationProvider.notifier).leaveSplash();

  @override
  Widget build(BuildContext context) {
    final m = context.metrics;
    return Semantics(
      button: true,
      label: 'Start',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _done,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Logo(
                key: _logo,
                iconWidth: m.splashIcon,
                titleSize: m.splashTitle,
                gap: 1.6,
                intro: true,
              ),
              SizedBox(height: m.r(2.4)),
              _Loader(context.skin.palette.accent),
            ],
          ),
        ),
      ),
    );
  }
}

class _Loader extends StatelessWidget {
  const _Loader(this.color);
  final Color color;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(context.r(1)),
    child: Container(
      width: context.r(9),
      height: context.r(.35),
      color: const Color(0x66000000),
      alignment: Alignment.centerLeft,
      child: TweenAnimationBuilder(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: ms(2500),
        curve: Curves.easeInOut,
        builder: (_, v, _) => FractionallySizedBox(
          widthFactor: v,
          heightFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(context.r(1)),
            ),
          ),
        ),
      ),
    ),
  );
}
