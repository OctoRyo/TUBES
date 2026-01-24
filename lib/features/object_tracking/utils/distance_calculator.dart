class DistanceCalculator {
  static const Map<String, double> _referenceHeights = {
    'person': 170.0,
    'bicycle': 120.0,
    'car': 150.0,
    'motorcycle': 120.0,
    'airplane': 400.0,
    'bus': 300.0,
    'train': 400.0,
    'truck': 250.0,
    'boat': 200.0,
    'traffic light': 300.0,
    'fire hydrant': 90.0,
    'stop sign': 200.0,
    'bench': 80.0,
    'bird': 20.0,
    'cat': 30.0,
    'dog': 60.0,
    'horse': 160.0,
    'sheep': 100.0,
    'cow': 140.0,
    'elephant': 300.0,
    'bear': 150.0,
    'zebra': 140.0,
    'giraffe': 450.0,
    'backpack': 45.0,
    'umbrella': 100.0,
    'handbag': 30.0,
    'tie': 50.0,
    'suitcase': 70.0,
    'frisbee': 25.0,
    'skis': 170.0,
    'sports ball': 22.0,
    'kite': 100.0,
    'baseball bat': 90.0,
    'skateboard': 20.0,
    'surfboard': 200.0,
    'tennis racket': 70.0,
    'bottle': 25.0,
    'wine glass': 20.0,
    'cup': 10.0,
    'fork': 18.0,
    'knife': 20.0,
    'spoon': 18.0,
    'bowl': 10.0,
    'banana': 18.0,
    'apple': 8.0,
    'sandwich': 10.0,
    'orange': 8.0,
    'broccoli': 15.0,
    'carrot': 15.0,
    'pizza': 3.0,
    'donut': 8.0,
    'cake': 15.0,
    'chair': 90.0,
    'couch': 90.0,
    'potted plant': 40.0,
    'bed': 60.0,
    'dining table': 75.0,
    'toilet': 75.0,
    'tv': 70.0,
    'laptop': 35.0,
    'mouse': 5.0,
    'remote': 15.0,
    'keyboard': 3.0,
    'cell phone': 15.0,
    'microwave': 35.0,
    'oven': 90.0,
    'toaster': 20.0,
    'sink': 40.0,
    'refrigerator': 170.0,
    'book': 25.0,
    'clock': 30.0,
    'vase': 25.0,
    'scissors': 18.0,
    'teddy bear': 40.0,
    'hair drier': 20.0,
    'toothbrush': 18.0,
  };

  static const double _focalLength = 700.0;

  static double? estimateDistance(
    String className,
    double boxHeight,
    double imageHeight,
  ) {
    String normalizedClass = className.toLowerCase();

    double? referenceHeight;
    for (final entry in _referenceHeights.entries) {
      if (normalizedClass.contains(entry.key)) {
        referenceHeight = entry.value;
        break;
      }
    }

    if (referenceHeight == null) {
      return null;
    }

    if (boxHeight <= 0 || imageHeight <= 0) {
      return null;
    }

    final normalizedBoxHeight = (boxHeight / imageHeight) * 1000;
    final distance = (referenceHeight * _focalLength) / normalizedBoxHeight;

    return distance / 100;
  }

  static String formatDistance(double? distance) {
    if (distance == null) return '';

    if (distance < 1.0) {
      return '${(distance * 100).toStringAsFixed(0)}cm';
    } else if (distance < 10.0) {
      return '${distance.toStringAsFixed(1)}m';
    } else {
      return '${distance.toStringAsFixed(0)}m';
    }
  }
}
