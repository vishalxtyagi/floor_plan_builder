import 'package:floor_plan_builder/core/models/floor_object.dart';
import 'package:flutter/material.dart';

/// A door on the floor plan.
class DoorObject extends FloorObject {
  /// The door colour.
  final Color color;

  /// Whether the door swings open (draws a swing arc).
  final bool showSwing;

  const DoorObject({
    required super.id,
    required super.x,
    required super.y,
    required super.width,
    required super.height,
    super.rotation,
    super.label,
    super.properties,
    this.color = const Color(0xFF795548),
    this.showSwing = true,
  }) : super(type: FloorObjectType.door);

  @override
  DoorObject copyWith({
    String? id,
    double? x,
    double? y,
    double? width,
    double? height,
    double? rotation,
    String? label,
    Map<String, dynamic>? properties,
    Color? color,
    bool? showSwing,
  }) {
    return DoorObject(
      id: id ?? this.id,
      x: x ?? this.x,
      y: y ?? this.y,
      width: width ?? this.width,
      height: height ?? this.height,
      rotation: rotation ?? this.rotation,
      label: label ?? this.label,
      properties: properties ?? this.properties,
      color: color ?? this.color,
      showSwing: showSwing ?? this.showSwing,
    );
  }

  @override
  Map<String, dynamic> toJson() => {
        'id': id,
        'type': 'door',
        'x': x,
        'y': y,
        'width': width,
        'height': height,
        'rotation': rotation,
        'label': label,
        'color': color.value,
        'showSwing': showSwing,
        'properties': properties,
      };

  factory DoorObject.fromJson(Map<String, dynamic> json) {
    return DoorObject(
      id: json['id'] as String,
      x: (json['x'] as num).toDouble(),
      y: (json['y'] as num).toDouble(),
      width: (json['width'] as num).toDouble(),
      height: (json['height'] as num).toDouble(),
      rotation: (json['rotation'] as num? ?? 0).toDouble(),
      label: json['label'] as String?,
      color: json['color'] != null
          ? Color(json['color'] as int)
          : const Color(0xFF795548),
      showSwing: json['showSwing'] as bool? ?? true,
      properties: (json['properties'] as Map<String, dynamic>?) ?? {},
    );
  }
}
