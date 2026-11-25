import '../../models.dart';

class EditorHistory {
  static const _maxEntries = 60;
  final _undo = <ScriptDocument>[];
  final _redo = <ScriptDocument>[];

  bool get canUndo => _undo.isNotEmpty;
  bool get canRedo => _redo.isNotEmpty;

  void capture(ScriptDocument script) {
    _undo.add(script.copy());
    if (_undo.length > _maxEntries) _undo.removeAt(0);
    _redo.clear();
  }

  ScriptDocument? undo(ScriptDocument current) {
    if (_undo.isEmpty) return null;
    _redo.add(current.copy());
    return _undo.removeLast();
  }

  ScriptDocument? redo(ScriptDocument current) {
    if (_redo.isEmpty) return null;
    _undo.add(current.copy());
    return _redo.removeLast();
  }

  void clear() {
    _undo.clear();
    _redo.clear();
  }
}
