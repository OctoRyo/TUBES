import 'dart:math' as math;
import 'dart:ui';

class NormalizedRect {
  final double left;
  final double top;
  final double right;
  final double bottom;

  const NormalizedRect({
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
  });

  factory NormalizedRect.fromPoints(
    Offset a,
    Offset b, {
    bool clampToUnit = true,
  }) {
    double minX = math.min(a.dx, b.dx);
    double maxX = math.max(a.dx, b.dx);
    double minY = math.min(a.dy, b.dy);
    double maxY = math.max(a.dy, b.dy);

    if (clampToUnit) {
      minX = minX.clamp(0.0, 1.0);
      maxX = maxX.clamp(0.0, 1.0);
      minY = minY.clamp(0.0, 1.0);
      maxY = maxY.clamp(0.0, 1.0);
    }

    return NormalizedRect(left: minX, top: minY, right: maxX, bottom: maxY);
  }

  double get width => right - left;
  double get height => bottom - top;
  double get centerX => (left + right) / 2.0;
  double get bottomCenterX => (left + right) / 2.0;
  double get bottomCenterY => bottom;

  bool containsPoint(double x, double y) {
    return x >= left && x <= right && y >= top && y <= bottom;
  }

  Rect toRect(Size size) {
    return Rect.fromLTRB(
      left * size.width,
      top * size.height,
      right * size.width,
      bottom * size.height,
    );
  }

  NormalizedRect clampedToUnit() {
    return NormalizedRect(
      left: left.clamp(0.0, 1.0),
      top: top.clamp(0.0, 1.0),
      right: right.clamp(0.0, 1.0),
      bottom: bottom.clamp(0.0, 1.0),
    );
  }

  Map<String, dynamic> toJson() {
    return {'left': left, 'top': top, 'right': right, 'bottom': bottom};
  }

  factory NormalizedRect.fromJson(Map<String, dynamic> json) {
    return NormalizedRect(
      left: (json['left'] as num).toDouble(),
      top: (json['top'] as num).toDouble(),
      right: (json['right'] as num).toDouble(),
      bottom: (json['bottom'] as num).toDouble(),
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is NormalizedRect &&
            left == other.left &&
            top == other.top &&
            right == other.right &&
            bottom == other.bottom;
  }

  @override
  int get hashCode => Object.hash(left, top, right, bottom);
}
