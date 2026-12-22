import 'package:flutter/material.dart';

/// Short page-like transition restricted to the shell's body. The tab bar
/// lives outside this widget and never participates in the transition.
class SlidingTabBody extends StatefulWidget {
  final int index;
  final Object pageIdentity;
  final Widget page;
  static const duration = Duration(milliseconds: 220);

  const SlidingTabBody({
    super.key,
    required this.index,
    required this.pageIdentity,
    required this.page,
  });

  @override
  State<SlidingTabBody> createState() => _SlidingTabBodyState();
}

class _SlidingTabBodyState extends State<SlidingTabBody>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: SlidingTabBody.duration,
    value: 1,
  );
  Widget? _previousPage;
  int _currentSerial = 0;
  int _previousSerial = -1;
  double _direction = 1;

  @override
  void didUpdateWidget(covariant SlidingTabBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pageIdentity == widget.pageIdentity) return;

    // Only the immediately previous page remains during a transition.
    // A new tap supersedes any older in-flight transition and receives its
    // own unique key, including when rapidly returning to the same tab.
    _previousPage = oldWidget.page;
    _previousSerial = _currentSerial++;
    _direction = widget.index < oldWidget.index ? -1 : 1;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else {
      _controller.forward(from: 0);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context) && _controller.isAnimating) {
      _controller.value = 1;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ClipRect(
    child: AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final progress = Curves.easeOutCubic.transform(_controller.value);
        final translating = !_controller.isCompleted;
        return Stack(
          fit: StackFit.expand,
          children: [
            if (translating && _previousPage != null)
              KeyedSubtree(
                key: ValueKey(_previousSerial),
                child: FractionalTranslation(
                  translation: Offset(-_direction * progress, 0),
                  child: IgnorePointer(
                    child: ExcludeSemantics(child: _previousPage!),
                  ),
                ),
              ),
            KeyedSubtree(
              key: ValueKey(_currentSerial),
              child: FractionalTranslation(
                translation: Offset(_direction * (1 - progress), 0),
                child: IgnorePointer(
                  ignoring: false,
                  child: ExcludeSemantics(excluding: false, child: widget.page),
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}
