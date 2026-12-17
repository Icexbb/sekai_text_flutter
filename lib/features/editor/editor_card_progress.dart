part of 'editor_page.dart';

enum _CardStatus { untranslated, translated, warning }

class _EditorCardProgress extends StatefulWidget {
  const _EditorCardProgress({
    required this.status,
    required this.visiblePositions,
    required this.selectedIndex,
    required this.onPreview,
    required this.onComplete,
  });

  final List<_CardStatus> status;
  final List<int> visiblePositions;
  final int selectedIndex;
  final ValueChanged<int> onPreview;
  final ValueChanged<int?> onComplete;

  @override
  State<_EditorCardProgress> createState() => _EditorCardProgressState();
}

class _EditorCardProgressState extends State<_EditorCardProgress> {
  static const _spacing = 10.0;
  double? _dragPosition;
  double _dragOrigin = 0;
  int? _previewIndex;

  int _nearestVisible(double position) {
    final positions = widget.visiblePositions;
    var low = 0;
    var high = positions.length - 1;
    while (low < high) {
      final mid = (low + high) ~/ 2;
      if (position > (positions[mid] + positions[mid + 1]) / 2) {
        low = mid + 1;
      } else {
        high = mid;
      }
    }
    return low;
  }

  void _finish(int? index) {
    setState(() {
      _dragPosition = null;
      _previewIndex = index == widget.selectedIndex ? null : index;
    });
    widget.onComplete(index);
  }

  @override
  void didUpdateWidget(covariant _EditorCardProgress oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex ||
        !listEquals(oldWidget.visiblePositions, widget.visiblePositions)) {
      _dragPosition = null;
      _previewIndex = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    watchLanguage(context);
    final positions = widget.visiblePositions;
    final index = _previewIndex ?? widget.selectedIndex;
    final current = positions[index];
    final center = _dragPosition ?? current.toDouble();
    final scheme = Theme.of(context).colorScheme;
    final warning = scheme.brightness == Brightness.dark
        ? Colors.amber.shade300
        : Colors.orange.shade800;
    final label = switch (widget.status[current]) {
      _CardStatus.untranslated => UiText.editorCardProgress1,
      _CardStatus.translated => UiText.editorCardProgress2,
      _CardStatus.warning => UiText.editorCardProgress3,
    };
    final canIncrease = index + 1 < positions.length;
    final canDecrease = index > 0;
    return LayoutBuilder(
      builder: (context, constraints) => Semantics(
        label: UiText.editorCardProgress4,
        value: uiMessages.editorCardProgress5(
          '${current + 1}',
          '${widget.status.length}',
          label,
        ),
        increasedValue: canIncrease
            ? uiMessages.editorCardProgress6('${positions[index + 1] + 1}')
            : null,
        decreasedValue: canDecrease
            ? uiMessages.editorCardProgress6('${positions[index - 1] + 1}')
            : null,
        onIncrease: canIncrease ? () => _finish(index + 1) : null,
        onDecrease: canDecrease ? () => _finish(index - 1) : null,
        excludeSemantics: true,
        child: GestureDetector(
          key: const ValueKey('editor-card-progress'),
          behavior: HitTestBehavior.opaque,
          dragStartBehavior: DragStartBehavior.down,
          onTapUp: (details) => _finish(
            _nearestVisible(
              center +
                  (details.localPosition.dx - constraints.maxWidth / 2) /
                      _spacing,
            ),
          ),
          onHorizontalDragStart: (details) {
            _dragOrigin = details.localPosition.dx;
            _dragPosition = center;
          },
          onHorizontalDragUpdate: (details) {
            if (_dragPosition == null) return;
            final ordinal =
                (widget.selectedIndex -
                        (details.localPosition.dx - _dragOrigin) / _spacing)
                    .clamp(0.0, positions.length - 1.0);
            final lower = ordinal.floor();
            final upper = ordinal.ceil();
            final target = ordinal.round();
            final position =
                positions[lower] +
                (ordinal - lower) * (positions[upper] - positions[lower]);
            final maxOffset = constraints.maxWidth / (_spacing * 3);
            final changed = target != (_previewIndex ?? widget.selectedIndex);
            setState(() {
              _dragPosition = position.clamp(
                positions[target] - maxOffset,
                positions[target] + maxOffset,
              );
              _previewIndex = target;
            });
            if (changed) widget.onPreview(target);
          },
          onHorizontalDragEnd: (_) => _finish(_previewIndex),
          onHorizontalDragCancel: () => _finish(null),
          child: Listener(
            behavior: HitTestBehavior.opaque,
            onPointerCancel: (_) => _finish(null),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 42,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(end: center),
                    duration:
                        _dragPosition != null ||
                            MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 180),
                    curve: Curves.easeOutCubic,
                    builder: (context, animatedCenter, _) => CustomPaint(
                      key: const ValueKey('editor-card-progress-ticks'),
                      painter: _CardProgressPainter(
                        status: widget.status,
                        visiblePositions: positions.toSet(),
                        current: current,
                        center: animatedCenter,
                        filteredColor: scheme.outline,
                        colors: {
                          _CardStatus.untranslated:
                              scheme.brightness == Brightness.dark
                              ? scheme.onSurfaceVariant
                              : Color.lerp(
                                  scheme.outline,
                                  scheme.surface,
                                  0.4,
                                )!,
                          _CardStatus.translated: scheme.primary,
                          _CardStatus.warning: warning,
                        },
                      ),
                    ),
                  ),
                ),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  children: [
                    Text(
                      '${current + 1} / ${widget.status.length}',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    Text(label, style: Theme.of(context).textTheme.labelSmall),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CardProgressPainter extends CustomPainter {
  const _CardProgressPainter({
    required this.status,
    required this.visiblePositions,
    required this.current,
    required this.center,
    required this.colors,
    required this.filteredColor,
  });

  final List<_CardStatus> status;
  final Set<int> visiblePositions;
  final int current;
  final double center;
  final Map<_CardStatus, Color> colors;
  final Color filteredColor;

  @override
  void paint(Canvas canvas, Size size) {
    const spacing = _EditorCardProgressState._spacing;
    final halfSpan = size.width / (spacing * 2);
    final first = (center - halfSpan).ceil().clamp(0, status.length - 1);
    final last = (center + halfSpan).floor().clamp(0, status.length - 1);
    final paint = Paint()..strokeCap = StrokeCap.round;
    for (var index = first; index <= last; index++) {
      final x = size.width / 2 + (index - center) * spacing;
      final distance = (index - current).abs();
      final visible = visiblePositions.contains(index);
      final height = index == current
          ? 34.0
          : !visible
          ? 7.0
          : switch (distance) {
              1 => 24.0,
              2 => 18.0,
              _ => 12.0,
            };
      paint
        ..color = visible ? colors[status[index]]! : filteredColor
        ..strokeWidth = index == current ? 3.5 : 2.5;
      final bottom = size.height - 5;
      canvas.drawLine(Offset(x, bottom - height), Offset(x, bottom), paint);
    }
  }

  @override
  bool shouldRepaint(_CardProgressPainter oldDelegate) =>
      current != oldDelegate.current ||
      center != oldDelegate.center ||
      filteredColor != oldDelegate.filteredColor ||
      !listEquals(status, oldDelegate.status) ||
      !setEquals(visiblePositions, oldDelegate.visiblePositions) ||
      !mapEquals(colors, oldDelegate.colors);
}
