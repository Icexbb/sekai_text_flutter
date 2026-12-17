part of 'editor_page.dart';

class _EditorLineKey extends GlobalObjectKey {
  const _EditorLineKey(StoryLine super.value);
}

extension _EditorNavigation on _EditorPageState {
  void _resetLineFilters({bool clearSearch = true}) {
    _editorMode = _EditorMode.translate;
    _onlyDiff = false;
    _onlyProblems = false;
    _onlyUntranslated = false;
    _sceneOnly = false;
    _onlyFlashbacks = false;
    _speakerFilter = null;
    if (clearSearch) {
      _searchController.clear();
      _search = '';
    }
  }

  void _setCardLayout(ScriptDocument script, bool enabled) {
    if (_cardLayout == enabled) return;
    final visible = _visibleLines(script);
    final active = enabled
        ? _editingLine ?? _firstVisibleLine(script) ?? visible.firstOrNull
        : visible
                  .where((line) => _loadedKey(line) == _activeLineKey)
                  .firstOrNull ??
              visible.firstOrNull;
    FocusManager.instance.primaryFocus?.unfocus();
    _update(() {
      _navigationRequest++;
      _cardLayout = enabled;
      _activeLineKey = active == null ? null : _loadedKey(active);
      _navigationLine = active;
    });
    _saveTranslationWorkspace();
    if (!enabled && active != null) unawaited(_revealLine(script, active));
  }

  void _jumpNext(ScriptDocument script, {required bool warning}) {
    final lines = script.lines;
    final visible = _cardLayout ? _visibleLines(script) : const <StoryLine>[];
    final active = _cardLayout
        ? visible
                  .where((line) => _loadedKey(line) == _activeLineKey)
                  .firstOrNull ??
              visible.firstOrNull
        : _editingLine ?? _navigationLine;
    final first = _firstVisibleLine(script);
    final start = active == null
        ? (first == null ? -1 : lines.indexOf(first) - 1)
        : lines.indexOf(active);
    for (var step = 1; step <= lines.length; step++) {
      final candidate = lines[(start + step) % lines.length];
      final matches = warning
          ? !validateLine(candidate, rules: _translationRules).isValid ||
                candidate.needsReview
          : candidate.isUntranslated;
      if (!matches) continue;
      unawaited(_revealLine(script, candidate));
      return;
    }
    _update(
      () => _message = warning
          ? UiText.editorNavigation1
          : UiText.editorNavigation2,
    );
  }

  void _scheduleReviewJump() {
    final script = widget.script;
    final revision = widget.reviewJumpRevision;
    if (script == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          !identical(widget.script, script) ||
          widget.reviewJumpRevision != revision) {
        return;
      }
      final target = script.lines.where((line) => line.needsReview).firstOrNull;
      if (target == null) {
        _update(() => _message = UiText.editorNavigation3);
        return;
      }
      _update(() {
        _resetLineFilters();
        _editorMode = _EditorMode.proofread;
        _showReference = true;
      });
      unawaited(_revealLine(script, target));
    });
  }

  StoryLine? _firstVisibleLine(ScriptDocument script) {
    if (_cardLayout || !_scrollController.hasClients) return null;
    final pixels = _scrollController.offset;
    for (final line in _visibleLines(script)) {
      final render = _EditorLineKey(line).currentContext?.findRenderObject();
      if (render is! RenderBox || !render.hasSize) continue;
      final viewport = RenderAbstractViewport.of(render);
      final top = viewport.getOffsetToReveal(render, 0).offset;
      if (top + render.size.height > pixels) return line;
    }
    return null;
  }

  Future<void> _revealLine(
    ScriptDocument script,
    StoryLine target, {
    bool showContext = false,
  }) async {
    if (!mounted || widget.script != script || !script.lines.contains(target)) {
      return;
    }
    final clearFilters = showContext || !_visibleLines(script).contains(target);
    FocusManager.instance.primaryFocus?.unfocus();
    final request = ++_navigationRequest;
    _update(() {
      if (clearFilters) _resetLineFilters();
      if (showContext) _cardLayout = false;
      _navigationLine = target;
      _message = clearFilters && !showContext
          ? uiMessages.editorNavigation4('${target.sourceIndex + 1}')
          : null;
    });
    _activeLineKey = _loadedKey(target);
    _saveTranslationWorkspace();
    if (_cardLayout) return;
    await WidgetsBinding.instance.endOfFrame;
    // Lazy, variable-height cards only have an exact offset once laid out.
    // Bound each estimate by positions already found before or after the row.
    double? before;
    double? after;
    while (mounted &&
        request == _navigationRequest &&
        widget.script == script &&
        _scrollController.hasClients) {
      final targetContext = _EditorLineKey(target).currentContext;
      if (targetContext != null && targetContext.mounted) {
        await Scrollable.ensureVisible(targetContext, alignment: 0.08);
        return;
      }
      final position = _scrollController.position;
      final first = _firstVisibleLine(script);
      if (first == null || !script.lines.contains(target)) return;
      final delta = target.sourceIndex - first.sourceIndex;
      if (delta < 0) {
        after = position.pixels;
      } else {
        before = position.pixels;
      }
      final low = before;
      final high = after;
      final estimate = low != null && high != null
          ? (low + high) / 2
          : position.pixels +
                (delta / 3).clamp(-48.0, 48.0) * position.viewportDimension;
      final next = estimate.clamp(
        position.minScrollExtent,
        position.maxScrollExtent,
      );
      if (next == position.pixels) return;
      _scrollController.jumpTo(next);
      await WidgetsBinding.instance.endOfFrame;
    }
  }
}
