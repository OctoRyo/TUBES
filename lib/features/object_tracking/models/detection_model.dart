class BoundingBox {
  final double x1;
  final double y1;
  final double x2;
  final double y2;

  BoundingBox({
    required this.x1,
    required this.y1,
    required this.x2,
    required this.y2,
  });

  factory BoundingBox.fromJson(Map<String, dynamic> json) {
    return BoundingBox(
      x1: (json['x1'] as num).toDouble(),
      y1: (json['y1'] as num).toDouble(),
      x2: (json['x2'] as num).toDouble(),
      y2: (json['y2'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'x1': x1, 'y1': y1, 'x2': x2, 'y2': y2};
  }
}

class Detection {
  final int classId;
  final String className;
  final double confidence;
  final int trackId;
  final BoundingBox boundingBox;
  final double? estimatedDistance;

  Detection({
    required this.classId,
    required this.className,
    required this.confidence,
    required this.trackId,
    required this.boundingBox,
    this.estimatedDistance,
  });

  factory Detection.fromJson(Map<String, dynamic> json) {
    return Detection(
      classId: json['class_id'] as int,
      className: json['class_name'] as String,
      confidence: (json['confidence'] as num).toDouble(),
      trackId: json['track_id'] as int,
      boundingBox: BoundingBox.fromJson(
        json['bounding_box'] as Map<String, dynamic>,
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'class_id': classId,
      'class_name': className,
      'confidence': confidence,
      'track_id': trackId,
      'bounding_box': boundingBox.toJson(),
      'estimated_distance': estimatedDistance,
    };
  }
}

class TrackingResult {
  final bool success;
  final int count;
  final List<Detection> objects;
  final int imageWidth;
  final int imageHeight;

  TrackingResult({
    required this.success,
    required this.count,
    required this.objects,
    required this.imageWidth,
    required this.imageHeight,
  });

  factory TrackingResult.fromJson(Map<String, dynamic> json) {
    final objectsList = json['objects'] as List<dynamic>;
    final imageShape = json['image_shape'] as Map<String, dynamic>;

    return TrackingResult(
      success: json['success'] as bool,
      count: json['count'] as int,
      objects: objectsList
          .map((obj) => Detection.fromJson(obj as Map<String, dynamic>))
          .toList(),
      imageWidth: imageShape['width'] as int,
      imageHeight: imageShape['height'] as int,
    );
  }
}
