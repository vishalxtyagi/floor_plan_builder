import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:floor_plan_builder/core/models/floor_layout.dart';
import 'package:floor_plan_builder/core/models/floor_object.dart';
import 'package:floor_plan_builder/engine/grid_system.dart';

/// Manages the mutable state of the floor plan editor.
///
/// Call [addListener] to be notified of changes.
class EditorController extends ChangeNotifier {
  FloorLayout _layout;
  String? _selectedId;
  final GridSystem grid;

  EditorController({
    FloorLayout? layout,
    GridSystem? grid,
  })  : _layout = layout ?? const FloorLayout(),
        grid = grid ?? const GridSystem();

  /// The current layout.
  FloorLayout get layout => _layout;

  /// The id of the currently selected object, or null.
  String? get selectedId => _selectedId;

  /// The currently selected object, or null.
  FloorObject? get selectedObject =>
      _selectedId == null ? null : _layout.findById(_selectedId!);

  // ── Layout mutations ────────────────────────────────────────────────────────

  /// Replaces the entire layout.
  void setLayout(FloorLayout layout) {
    _layout = layout;
    _selectedId = null;
    notifyListeners();
  }

  /// Adds [object] to the layout.
  void addObject(FloorObject object) {
    _layout = _layout.addObject(object);
    notifyListeners();
  }

  /// Removes the object with the given [id].
  void removeObject(String id) {
    _layout = _layout.removeObject(id);
    if (_selectedId == id) _selectedId = null;
    notifyListeners();
  }

  /// Removes the currently selected object.
  void deleteSelected() {
    if (_selectedId != null) removeObject(_selectedId!);
  }

  /// Duplicates the object with [id], offsetting it slightly.
  void duplicateObject(String id) {
    final original = _layout.findById(id);
    if (original == null) return;
    final newId = _generateId();
    final copy = original.copyWith(
      id: newId,
      x: (original.x + 0.02).clamp(0.0, 1.0 - original.width),
      y: (original.y + 0.02).clamp(0.0, 1.0 - original.height),
    );
    _layout = _layout.addObject(copy);
    _selectedId = newId;
    notifyListeners();
  }

  /// Duplicates the currently selected object.
  void duplicateSelected() {
    if (_selectedId != null) duplicateObject(_selectedId!);
  }

  // ── Selection ───────────────────────────────────────────────────────────────

  /// Selects the object with [id].
  void select(String id) {
    if (_selectedId == id) return;
    _selectedId = id;
    notifyListeners();
  }

  /// Clears the current selection.
  void deselect() {
    if (_selectedId == null) return;
    _selectedId = null;
    notifyListeners();
  }

  // ── Object transforms ───────────────────────────────────────────────────────

  /// Moves the object with [id] by a relative delta.
  void moveObject(String id, double dx, double dy) {
    final obj = _layout.findById(id);
    if (obj == null) return;

    double newX = (obj.x + dx).clamp(0.0, 1.0 - obj.width);
    double newY = (obj.y + dy).clamp(0.0, 1.0 - obj.height);

    // Snap position
    newX = grid.snapX(newX);
    newY = grid.snapY(newY);

    _layout = _layout.updateObject(id, obj.copyWith(x: newX, y: newY));
    notifyListeners();
  }

  /// Resizes the object with [id] by adding [dw] to its width and [dh] to height.
  void resizeObject(String id, double dw, double dh) {
    final obj = _layout.findById(id);
    if (obj == null) return;

    const minSize = 0.02;
    double newW = (obj.width + dw).clamp(minSize, 1.0 - obj.x);
    double newH = (obj.height + dh).clamp(minSize, 1.0 - obj.y);

    newW = grid.snapX(newW);
    newH = grid.snapY(newH);

    _layout = _layout.updateObject(id, obj.copyWith(width: newW, height: newH));
    notifyListeners();
  }

  /// Rotates the object with [id] by [deltaRadians].
  void rotateObject(String id, double deltaRadians) {
    final obj = _layout.findById(id);
    if (obj == null) return;
    final newRotation = (obj.rotation + deltaRadians) % (2 * pi);
    _layout = _layout.updateObject(id, obj.copyWith(rotation: newRotation));
    notifyListeners();
  }

  /// Updates (replaces) an object entirely.
  void updateObject(FloorObject updated) {
    _layout = _layout.updateObject(updated.id, updated);
    notifyListeners();
  }

  // ── JSON ────────────────────────────────────────────────────────────────────

  /// Exports the current layout as a JSON string.
  String exportJson() => _layout.toJsonString();

  /// Imports a layout from a JSON string, replacing the current layout.
  void importJson(String json) {
    setLayout(FloorLayout.fromJsonString(json));
  }

  // ── Helpers ─────────────────────────────────────────────────────────────────

  String _generateId() {
    final random = Random();
    return DateTime.now().millisecondsSinceEpoch.toString() +
        random.nextInt(9999).toString().padLeft(4, '0');
  }
}
