import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Measures the required form first, then gives the decorative hero only the
/// remaining viewport. The enclosing scroll view scrolls only mandatory
/// content that physically cannot fit.
class LoginContentLayout extends MultiChildRenderObjectWidget {
  LoginContentLayout({
    super.key,
    required this.viewportHeight,
    required Widget hero,
    required Widget form,
  }) : super(children: [hero, form]);

  final double viewportHeight;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderLoginContent(viewportHeight);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderLoginContent).viewportHeight = viewportHeight;
  }
}

class _LoginParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderLoginContent extends RenderBox
    with
        ContainerRenderObjectMixin<
          RenderBox,
          ContainerBoxParentData<RenderBox>
        >,
        RenderBoxContainerDefaultsMixin<
          RenderBox,
          ContainerBoxParentData<RenderBox>
        > {
  _RenderLoginContent(this._viewportHeight);

  double _viewportHeight;
  set viewportHeight(double value) {
    if (_viewportHeight == value) return;
    _viewportHeight = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! ContainerBoxParentData<RenderBox>) {
      child.parentData = _LoginParentData();
    }
  }

  @override
  void performLayout() {
    final width = constraints.maxWidth;
    final hero = firstChild!;
    final form = lastChild!;
    form.layout(BoxConstraints.tightFor(width: width), parentUsesSize: true);

    const gap = 20.0;
    final leftover = math.max(0.0, _viewportHeight - form.size.height - gap);
    hero.layout(
      BoxConstraints(minWidth: width, maxWidth: width, maxHeight: leftover),
      parentUsesSize: true,
    );
    final formTop = hero.size.height > 0 ? hero.size.height + gap : 0.0;
    (hero.parentData! as ContainerBoxParentData<RenderBox>).offset =
        Offset.zero;
    (form.parentData! as ContainerBoxParentData<RenderBox>).offset = Offset(
      0,
      formTop,
    );
    size = constraints.constrain(Size(width, formTop + form.size.height));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
