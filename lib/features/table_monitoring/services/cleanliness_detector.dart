import 'package:tracko/features/table_monitoring/models/detected_object.dart';
import 'package:tracko/features/table_monitoring/models/table_zone.dart';

abstract interface class TableCleanlinessDetector {
  bool get isModelAvailable;

  bool? checkNeedsCleaning({
    required TableZone zone,
    required List<DetectedObject> detections,
  });
}

class NoOpCleanlinessDetector implements TableCleanlinessDetector {
  const NoOpCleanlinessDetector();

  @override
  bool get isModelAvailable => false;

  @override
  bool? checkNeedsCleaning({
    required TableZone zone,
    required List<DetectedObject> detections,
  }) {
    return null;
  }
}
