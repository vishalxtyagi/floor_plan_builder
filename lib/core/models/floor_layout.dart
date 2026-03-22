import 'dart:convert';
import 'package:floor_plan_builder/core/models/floor_object.dart';
import 'package:floor_plan_builder/core/models/table_object.dart';
import 'package:floor_plan_builder/core/models/chair_object.dart';
import 'package:floor_plan_builder/core/models/wall_object.dart';
import 'package:floor_plan_builder/core/models/door_object.dart';
import 'package:floor_plan_builder/core/models/custom_object.dart';

/// A complete floor plan layout containing all objects.
class FloorLayout {
  /// Human-readable name for this layout.
  final String name;

  /// All objects in the layout.
  final List<FloorObject> objects;

  /// Optional metadata (e.g. venue name, room size).
  final Map<String, dynamic> metadata;

  const FloorLayout({
    this.name = 'Untitled',
    this.objects = const [],
    this.metadata = const {},
  });

  /// Returns the number of objects in the layout.
  int get objectCount => objects.length;

  /// Finds an object by its id.
  FloorObject? findById(String id) {
    try {
      return objects.firstWhere((o) => o.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Returns a new layout with [object] added.
  FloorLayout addObject(FloorObject object) {
    return FloorLayout(
      name: name,
      objects: [...objects, object],
      metadata: metadata,
    );
  }

  /// Returns a new layout with the object matching [id] replaced by [updated].
  FloorLayout updateObject(String id, FloorObject updated) {
    return FloorLayout(
      name: name,
      objects: objects.map((o) => o.id == id ? updated : o).toList(),
      metadata: metadata,
    );
  }

  /// Returns a new layout with the object matching [id] removed.
  FloorLayout removeObject(String id) {
    return FloorLayout(
      name: name,
      objects: objects.where((o) => o.id != id).toList(),
      metadata: metadata,
    );
  }

  /// Serialises the layout to a JSON map.
  Map<String, dynamic> toJson() => {
        'name': name,
        'objects': objects.map((o) => o.toJson()).toList(),
        'metadata': metadata,
      };

  /// Serialises the layout to a JSON string.
  String toJsonString() => jsonEncode(toJson());

  /// Deserialises a layout from a JSON map.
  factory FloorLayout.fromJson(Map<String, dynamic> json) {
    final rawObjects = json['objects'] as List<dynamic>? ?? [];
    final objects = rawObjects
        .map((raw) => _parseObject(raw as Map<String, dynamic>))
        .whereType<FloorObject>()
        .toList();

    return FloorLayout(
      name: json['name'] as String? ?? 'Untitled',
      objects: objects,
      metadata: (json['metadata'] as Map<String, dynamic>?) ?? {},
    );
  }

  /// Deserialises a layout from a JSON string.
  factory FloorLayout.fromJsonString(String jsonString) {
    return FloorLayout.fromJson(
        jsonDecode(jsonString) as Map<String, dynamic>);
  }

  static FloorObject? _parseObject(Map<String, dynamic> json) {
    final type = json['type'] as String?;
    switch (type) {
      case 'table':
        return TableObject.fromJson(json);
      case 'chair':
        return ChairObject.fromJson(json);
      case 'wall':
        return WallObject.fromJson(json);
      case 'door':
        return DoorObject.fromJson(json);
      case 'custom':
        return CustomObject.fromJson(json);
      default:
        return null;
    }
  }
}
