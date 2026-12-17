part of 'editor_page.dart';

const _editorDropChannel = MethodChannel('sekai_text/windows_drop');

typedef _EditorFileHover = ({bool isScript, bool upper});

extension _EditorDrop on _EditorPageState {
  void _setFileDropEnabled(bool enabled) {
    if (defaultTargetPlatform != TargetPlatform.windows) return;
    _editorDropChannel.setMethodCallHandler(enabled ? _handleFileDrop : null);
    unawaited(_notifyNativeDropTarget(enabled));
  }

  Future<void> _notifyNativeDropTarget(bool enabled) async {
    try {
      await _editorDropChannel.invokeMethod<void>('setEnabled', enabled);
    } on MissingPluginException {
      // Some Windows test hosts do not run the native runner.
    }
  }

  String? _dropBlockedMessage(bool isScript) {
    if (_busy) return UiText.editorDrop1;
    if (!isScript && widget.script == null) return UiText.editorDrop2;
    return null;
  }

  Future<void> _handleFileDrop(MethodCall call) async {
    if (!mounted || !widget.enableFileDrop) return;
    if (call.method == 'leave') {
      if (_fileHover != null) _update(() => _fileHover = null);
      return;
    }
    if (call.method != 'hover' && call.method != 'drop') return;
    if (ModalRoute.of(context)?.isCurrent == false) return;
    final arguments = call.arguments;
    if (arguments is! Map) return;
    final path = arguments['path'];
    final upper = arguments['upper'];
    if (path is! String || upper is! bool) return;
    final name = path.toLowerCase();
    final isScript = name.endsWith('.json') || name.endsWith('.asset');
    if (!isScript && !name.endsWith('.txt')) return;

    if (call.method == 'hover') {
      _update(() => _fileHover = (isScript: isScript, upper: upper));
      return;
    }

    final blocked = _dropBlockedMessage(isScript);
    _update(() {
      _fileHover = null;
      if (blocked != null) _message = blocked;
    });
    if (blocked != null) return;

    Future<PickedTextFile> read() async {
      final file = await FileService.readTextFilePath(path);
      if (file == null) throw FormatException(UiText.editorDrop3);
      return file;
    }

    if (isScript) {
      await _loadScript(read, requireEvents: true);
    } else {
      await _loadTranslation(read, reference: upper, requireMatch: true);
    }
  }
}

class _EditorDropOverlay extends StatelessWidget {
  const _EditorDropOverlay({required this.hover, required this.blockedMessage});

  final _EditorFileHover hover;
  final String? blockedMessage;

  @override
  Widget build(BuildContext context) {
    watchLanguage(context);
    final blocked = blockedMessage;
    if (blocked != null) {
      return _region(context, blocked, Icons.info_outline, true);
    }
    if (hover.isScript) {
      return _region(
        context,
        UiText.editorDrop4,
        Icons.description_outlined,
        true,
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        // The native target splits the whole window at its vertical midpoint.
        final upperHeight = (MediaQuery.sizeOf(context).height / 2)
            .clamp(0.0, constraints.maxHeight)
            .toDouble();
        return Column(
          children: [
            SizedBox(
              height: upperHeight,
              child: _region(
                context,
                UiText.editorDrop5,
                Icons.compare_arrows,
                hover.upper,
              ),
            ),
            Expanded(
              child: _region(
                context,
                UiText.editorDrop6,
                Icons.translate,
                !hover.upper,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _region(
    BuildContext context,
    String label,
    IconData icon,
    bool active,
  ) {
    final colors = Theme.of(context).colorScheme;
    final foreground = active ? colors.onPrimaryContainer : colors.onSurface;
    return Container(
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: (active ? colors.primaryContainer : colors.surface).withValues(
          alpha: active ? 0.96 : 0.93,
        ),
        border: Border.all(color: active ? colors.primary : colors.outline),
        borderRadius: BorderRadius.circular(16),
      ),
      alignment: Alignment.center,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Icon(icon, color: foreground),
              const SizedBox(width: 8),
              Text(
                label,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(color: foreground),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
