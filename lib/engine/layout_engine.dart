import 'package:flutter/material.dart';

/// Maps between relative (0–1) coordinates and screen pixel coordinates.
///
/// Relative coordinates use the range [0, 1] for both axes.
/// Screen coordinates depend on the current canvas size.
class LayoutEngine {
  /// The size of the canvas in screen pixels.
  final Size canvasSize;

  /// Aspect ratio to maintain (width / height). When null the full canvas is used.
  final double? aspectRatio;

  const LayoutEngine({
    required this.canvasSize,
    this.aspectRatio,
  });

  /// The effective drawing area after applying [aspectRatio].
  Size get effectiveSize {
    if (aspectRatio == null) return canvasSize;
    final canvasAspect = canvasSize.width / canvasSize.height;
    if (canvasAspect > aspectRatio!) {
      // Canvas is wider – constrain by height.
      return Size(canvasSize.height * aspectRatio!, canvasSize.height);
    } else {
      // Canvas is taller – constrain by width.
      return Size(canvasSize.width, canvasSize.width / aspectRatio!);
    }
  }

  /// Offset of the effective drawing area within the canvas (for centring).
  Offset get effectiveOffset {
    final es = effectiveSize;
    return Offset(
      (canvasSize.width - es.width) / 2,
      (canvasSize.height - es.height) / 2,
    );
  }

  /// Converts a relative X coordinate to a screen X coordinate.
  double toScreenX(double relX) =>
      effectiveOffset.dx + relX * effectiveSize.width;

  /// Converts a relative Y coordinate to a screen Y coordinate.
  double toScreenY(double relY) =>
      effectiveOffset.dy + relY * effectiveSize.height;

  /// Converts a relative width to screen pixels.
  double toScreenWidth(double relW) => relW * effectiveSize.width;

  /// Converts a relative height to screen pixels.
  double toScreenHeight(double relH) => relH * effectiveSize.height;

  /// Converts a relative [Offset] to screen [Offset].
  Offset toScreenOffset(Offset relative) =>
      Offset(toScreenX(relative.dx), toScreenY(relative.dy));

  /// Converts a relative [Rect] to a screen [Rect].
  Rect toScreenRect(Rect relative) => Rect.fromLTWH(
        toScreenX(relative.left),
        toScreenY(relative.top),
        toScreenWidth(relative.width),
        toScreenHeight(relative.height),
      );

  /// Converts a screen [Offset] to a relative [Offset].
  Offset toRelativeOffset(Offset screen) {
    final es = effectiveSize;
    final eo = effectiveOffset;
    return Offset(
      (screen.dx - eo.dx) / es.width,
      (screen.dy - eo.dy) / es.height,
    );
  }

  /// Converts a screen delta to a relative delta.
  Offset toRelativeDelta(Offset screenDelta) => Offset(
        screenDelta.dx / effectiveSize.width,
        screenDelta.dy / effectiveSize.height,
      );

  /// Clamps a relative coordinate to [0, 1].
  static double clampRelative(double value) => value.clamp(0.0, 1.0);

  /// Clamps a relative [Offset] to [0, 1] on each axis.
  static Offset clampRelativeOffset(Offset offset) =>
      Offset(clampRelative(offset.dx), clampRelative(offset.dy));
}
