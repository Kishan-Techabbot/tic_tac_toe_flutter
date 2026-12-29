import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Pulls its child up over whatever is above it. The raised part still takes taps.
class Overlap extends SingleChildRenderObjectWidget {
  const Overlap({super.key, required this.by, super.child});
  final double by;
  @override
  RenderObject createRenderObject(BuildContext context) => _RenderOverlap(by);
  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderOverlap).by = by;
}

class _RenderOverlap extends RenderShiftedBox {
  _RenderOverlap(this._by) : super(null);
  double _by;
  set by(double v) {
    if (v == _by) return;
    _by = v;
    markNeedsLayout();
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      super.computeMinIntrinsicHeight(width) - _by;
  @override
  double computeMaxIntrinsicHeight(double width) =>
      super.computeMaxIntrinsicHeight(width) - _by;
  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final s = child!.getDryLayout(constraints);
    return constraints.constrain(Size(s.width, s.height - _by));
  }

  @override
  void performLayout() {
    child!.layout(constraints, parentUsesSize: true);
    size = constraints.constrain(
      Size(child!.size.width, child!.size.height - _by),
    );
    (child!.parentData! as BoxParentData).offset = Offset(0, -_by);
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) =>
      hitTestChildren(result, position: position);
}

/// Content that centres itself when it fits and scrolls when it does not.
class CenteredScroll extends StatelessWidget {
  const CenteredScroll({
    super.key,
    this.padding = EdgeInsets.zero,
    required this.builder,
    this.top = false,
  });
  final EdgeInsets padding;

  /// Start at the top instead of the middle.
  final bool top;

  /// Gets the space inside [padding].
  final Widget Function(BuildContext context, Size room) builder;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final room = Size(
        box.maxWidth - padding.horizontal,
        box.maxHeight - padding.vertical,
      );
      return ScrollConfiguration(
        behavior: ScrollConfiguration.of(
          context,
        ).copyWith(scrollbars: false, overscroll: false),
        child: SingleChildScrollView(
          padding: padding,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: room.height > 0 ? room.height : 0,
            ),
            child: Align(
              alignment: top ? Alignment.topCenter : Alignment.center,
              heightFactor: 1,
              child: builder(context, room),
            ),
          ),
        ),
      );
    },
  );
}

/// Children with [gap] between them.
List<Widget> gapped(
  double gap,
  List<Widget> children, {
  Axis axis = Axis.vertical,
}) => [
  for (final (i, c) in children.indexed) ...[
    if (i > 0)
      axis == Axis.vertical ? SizedBox(height: gap) : SizedBox(width: gap),
    c,
  ],
];
