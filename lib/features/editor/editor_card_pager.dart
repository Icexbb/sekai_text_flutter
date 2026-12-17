part of 'editor_page.dart';

class _EditorCardPager extends StatefulWidget {
  const _EditorCardPager({
    super.key,
    required this.lines,
    required this.progress,
    required this.visiblePositions,
    required this.selectedIndex,
    required this.keyboardOpen,
    required this.itemBuilder,
    required this.previewBuilder,
    required this.onSelected,
  });

  final List<StoryLine> lines;
  final List<_CardStatus> progress;
  final List<int> visiblePositions;
  final int selectedIndex;
  final bool keyboardOpen;
  final IndexedWidgetBuilder itemBuilder;
  final IndexedWidgetBuilder previewBuilder;
  final ValueChanged<int> onSelected;

  StoryLine get current => lines[selectedIndex];

  @override
  State<_EditorCardPager> createState() => _EditorCardPagerState();
}

class _EditorCardPagerState extends State<_EditorCardPager>
    with SingleTickerProviderStateMixin {
  late final _motion = AnimationController.unbounded(vsync: this);
  bool _committing = false;
  double _drag = 0;
  int? _scrubIndex;
  int _scrubFrom = 0;
  bool _scrubSettled = false;
  bool _finishScrubOnArrival = false;

  void _previewScrub(int index) {
    if (_scrubIndex == index) return;
    _motion.value = 0;
    _drag = 0;
    setState(() {
      _scrubFrom = _scrubIndex ?? widget.selectedIndex;
      _scrubIndex = index;
      _scrubSettled = false;
      _finishScrubOnArrival = false;
    });
  }

  Widget _throwCard(double offset, double width, Widget? child) =>
      Transform.translate(
        offset: Offset(offset, offset.abs() * 0.07),
        child: Transform.rotate(
          key: const ValueKey('editor-card-tilt'),
          alignment: Alignment.bottomCenter,
          angle: (offset / width).clamp(-1.0, 1.0) * 0.21,
          child: child,
        ),
      );

  Widget _returnCard(
    double depth,
    double width,
    double leftEntryDistance,
    Widget? child,
  ) => FractionalTranslation(
    key: const ValueKey('editor-card-return'),
    translation: Offset((depth - 1) * leftEntryDistance, 0),
    child: Transform.translate(
      offset: Offset(0, (1 - depth) * width * 0.07),
      child: Transform.rotate(
        alignment: Alignment.bottomCenter,
        angle: (depth - 1) * 0.21,
        child: child,
      ),
    ),
  );

  void _completeScrub(int? index) {
    if (index == null ||
        index == widget.selectedIndex ||
        MediaQuery.disableAnimationsOf(context) ||
        (_scrubIndex == index && _scrubSettled)) {
      if (_scrubIndex != null) setState(() => _scrubIndex = null);
      _finishScrubOnArrival = false;
      if (index != null) widget.onSelected(index);
      return;
    }
    _previewScrub(index);
    _finishScrubOnArrival = true;
  }

  bool _canMove(int delta) {
    final target = widget.selectedIndex + delta;
    return target >= 0 && target < widget.lines.length;
  }

  @override
  void didUpdateWidget(covariant _EditorCardPager oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.current, widget.current) ||
        !listEquals(oldWidget.lines, widget.lines)) {
      _motion.value = 0;
      _drag = 0;
      _committing = false;
      _scrubIndex = null;
    }
  }

  void _settle(double velocity) {
    if (_committing) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _motion.value = 0;
      return;
    }
    _motion.animateWith(
      SpringSimulation(
        const SpringDescription(mass: 1, stiffness: 390, damping: 35),
        _motion.value,
        0,
        velocity.clamp(-1100.0, 1100.0),
        snapToEnd: true,
      ),
    );
  }

  Future<void> _move(int delta, double width) async {
    if (_committing || !_canMove(delta)) return;
    final target = widget.lines[widget.selectedIndex + delta];
    if (MediaQuery.disableAnimationsOf(context)) {
      _motion.value = 0;
      widget.onSelected(widget.selectedIndex + delta);
      return;
    }
    _committing = true;
    try {
      await _motion
          .animateTo(
            -delta * width * 1.35,
            duration: const Duration(milliseconds: 210),
            curve: const Cubic(0.24, 0.6, 0.4, 1),
          )
          .orCancel;
      if (!mounted) return;
      final index = widget.lines.indexOf(target);
      _motion.value = 0;
      if (index >= 0) widget.onSelected(index);
    } on TickerCanceled {
      // A new selection or a closed editor supersedes the animation.
    } finally {
      _committing = false;
    }
  }

  void _finishDrag(double velocity, double width) {
    if (_committing) return;
    final projected = _drag + velocity.clamp(-2200.0, 2200.0) * 0.12;
    final delta = projected < 0 ? 1 : -1;
    if (_drag.abs() >= 22 &&
        projected.abs() >= width * 0.24 &&
        _canMove(delta)) {
      unawaited(_move(delta, width));
    } else {
      _settle(_canMove(delta) ? velocity : 0);
    }
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    watchLanguage(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - 32).clamp(1.0, 600.0);
        final leftEntryDistance = (constraints.maxWidth + width) / (2 * width);
        final reducedMotion = MediaQuery.disableAnimationsOf(context);
        Widget? preview(int delta) => _canMove(delta) && !reducedMotion
            ? widget.previewBuilder(context, widget.selectedIndex + delta)
            : null;
        final previous = preview(-1);
        final next = preview(1);
        final scrubIndex = _scrubIndex;
        final scrubReturning = scrubIndex != null && scrubIndex < _scrubFrom;
        final outgoing = scrubIndex != null && !reducedMotion
            ? widget.previewBuilder(context, _scrubFrom)
            : null;
        return Column(
          children: [
            Expanded(
              child: ClipRect(
                child: Center(
                  child: SizedBox(
                    width: width,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(0, 8, 0, 14),
                      child: scrubIndex != null
                          ? TweenAnimationBuilder<double>(
                              key: ValueKey(('scrub', scrubIndex)),
                              tween: Tween(begin: 0.0, end: 1.0),
                              duration: reducedMotion
                                  ? Duration.zero
                                  : const Duration(milliseconds: 150),
                              curve: Curves.easeOutCubic,
                              onEnd: reducedMotion
                                  ? null
                                  : () {
                                      if (_scrubIndex != scrubIndex) return;
                                      _scrubSettled = true;
                                      if (_finishScrubOnArrival) {
                                        _completeScrub(scrubIndex);
                                      }
                                    },
                              builder: (context, value, child) => IgnorePointer(
                                child: ExcludeFocus(
                                  child: Stack(
                                    fit: StackFit.expand,
                                    clipBehavior: Clip.none,
                                    children: [
                                      if (reducedMotion || !scrubReturning)
                                        child!,
                                      if (outgoing != null && value < 1)
                                        ExcludeSemantics(
                                          child: scrubReturning
                                              ? outgoing
                                              : _throwCard(
                                                  -value *
                                                      width *
                                                      leftEntryDistance *
                                                      1.25,
                                                  width,
                                                  outgoing,
                                                ),
                                        ),
                                      if (!reducedMotion && scrubReturning)
                                        _returnCard(
                                          value,
                                          width,
                                          leftEntryDistance,
                                          child,
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                              child: KeyedSubtree(
                                key: const ValueKey('editor-card-scrub-target'),
                                child: widget.previewBuilder(
                                  context,
                                  scrubIndex,
                                ),
                              ),
                            )
                          : GestureDetector(
                              key: const ValueKey('editor-card-swipe'),
                              behavior: HitTestBehavior.opaque,
                              onHorizontalDragStart: (_) {
                                if (_committing) return;
                                _motion.stop();
                                _drag = _motion.value;
                              },
                              onHorizontalDragUpdate: (details) {
                                if (_committing) return;
                                _drag += details.primaryDelta ?? 0;
                                final delta = _drag < 0 ? 1 : -1;
                                if (!reducedMotion) {
                                  _motion.value = _canMove(delta)
                                      ? _drag
                                      : _drag * 0.2;
                                }
                              },
                              onHorizontalDragEnd: (details) => _finishDrag(
                                details.primaryVelocity ?? 0,
                                width,
                              ),
                              onHorizontalDragCancel: () => _settle(0),
                              child: AnimatedBuilder(
                                animation: _motion,
                                child: widget.itemBuilder(
                                  context,
                                  widget.selectedIndex,
                                ),
                                builder: (context, child) {
                                  final offset = _motion.value;
                                  final tilt = (offset / width).clamp(
                                    -1.0,
                                    1.0,
                                  );
                                  final depth = tilt.abs();
                                  final returning =
                                      offset > 0 && previous != null;
                                  final foregroundOffset = returning
                                      ? 0.0
                                      : offset;
                                  final neighbor = next ?? previous;
                                  return Stack(
                                    fit: StackFit.expand,
                                    clipBehavior: Clip.none,
                                    children: [
                                      if (offset != 0 &&
                                          !returning &&
                                          neighbor != null)
                                        Transform.translate(
                                          offset: Offset(0, 9 * (1 - depth)),
                                          child: Transform.scale(
                                            scale: 0.96 + depth * 0.04,
                                            child: ExcludeSemantics(
                                              child: ExcludeFocus(
                                                child: IgnorePointer(
                                                  child: neighbor,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      _throwCard(
                                        foregroundOffset,
                                        width,
                                        child,
                                      ),
                                      if (returning)
                                        _returnCard(
                                          depth,
                                          width,
                                          leftEntryDistance,
                                          ExcludeSemantics(
                                            child: ExcludeFocus(
                                              child: IgnorePointer(
                                                child: previous,
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  );
                                },
                              ),
                            ),
                    ),
                  ),
                ),
              ),
            ),
            if (!widget.keyboardOpen)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    tooltip: UiText.editorCardPager1,
                    onPressed: scrubIndex == null && _canMove(-1)
                        ? () => _move(-1, width)
                        : null,
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Flexible(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: _EditorCardProgress(
                        status: widget.progress,
                        visiblePositions: widget.visiblePositions,
                        selectedIndex: widget.selectedIndex,
                        onPreview: _previewScrub,
                        onComplete: _completeScrub,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: UiText.editorCardPager2,
                    onPressed: scrubIndex == null && _canMove(1)
                        ? () => _move(1, width)
                        : null,
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
          ],
        );
      },
    );
  }
}
