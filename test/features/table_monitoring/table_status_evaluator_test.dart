import 'package:flutter_test/flutter_test.dart';
import 'package:tracko/features/table_monitoring/models/detected_object.dart';
import 'package:tracko/features/table_monitoring/models/normalized_rect.dart';
import 'package:tracko/features/table_monitoring/models/table_monitor_state.dart';
import 'package:tracko/features/table_monitoring/models/table_status.dart';
import 'package:tracko/features/table_monitoring/models/table_zone.dart';
import 'package:tracko/features/table_monitoring/services/cleanliness_detector.dart';
import 'package:tracko/features/table_monitoring/utils/table_status_evaluator.dart';

class _FakeDirtyDishDetector implements TableCleanlinessDetector {
  final bool dirty;
  const _FakeDirtyDishDetector(this.dirty);

  @override
  bool get isModelAvailable => true;

  @override
  bool? checkNeedsCleaning({
    required TableZone zone,
    required List<DetectedObject> detections,
  }) => dirty;
}

DetectedObject _personAtBottom({
  required double centerX,
  required double bottomY,
  double width = 0.1,
  double height = 0.3,
  double confidence = 0.9,
  String className = 'person',
}) {
  return DetectedObject(
    className: className,
    confidence: confidence,
    normalizedBox: NormalizedRect(
      left: centerX - width / 2,
      top: bottomY - height,
      right: centerX + width / 2,
      bottom: bottomY,
    ),
  );
}

void main() {
  final baseTime = DateTime(2026, 12, 29, 12, 0, 0);
  DateTime atMs(int ms) => baseTime.add(Duration(milliseconds: ms));

  const zone1 = TableZone(
    id: 't1',
    name: 'Meja 1',
    rect: NormalizedRect(left: 0.2, top: 0.4, right: 0.6, bottom: 0.8),
  );

  const zone2 = TableZone(
    id: 't2',
    name: 'Meja 2',
    rect: NormalizedRect(left: 0.65, top: 0.4, right: 0.95, bottom: 0.8),
  );

  const evaluator = TableStatusEvaluator();

  group('Bottom-center containment and filtering', () {
    test('marks occupied when person bottom-center is inside table zone', () {
      final person = _personAtBottom(centerX: 0.4, bottomY: 0.6);
      expect(evaluator.isZoneOccupied(zone1, [person]), isTrue);
    });

    test('includes boundary edge as inside', () {
      final person = _personAtBottom(centerX: 0.2, bottomY: 0.8);
      expect(evaluator.isZoneOccupied(zone1, [person]), isTrue);
    });

    test('ignores person whose body overlaps zone but bottom-center is outside', () {
      final person = _personAtBottom(
        centerX: 0.4,
        bottomY: 0.9,
        height: 0.4,
      );
      expect(evaluator.isZoneOccupied(zone1, [person]), isFalse);
    });

    test('ignores non-person detections and low-confidence persons', () {
      final chair = _personAtBottom(
        centerX: 0.4,
        bottomY: 0.6,
        className: 'chair',
      );
      final lowConfPerson = _personAtBottom(
        centerX: 0.4,
        bottomY: 0.6,
        confidence: 0.44,
      );
      expect(evaluator.isZoneOccupied(zone1, [chair, lowConfPerson]), isFalse);
    });

    test('matches person class name case-insensitively at threshold', () {
      final person = _personAtBottom(
        centerX: 0.4,
        bottomY: 0.6,
        confidence: 0.45,
        className: 'Person',
      );
      expect(evaluator.isZoneOccupied(zone1, [person]), isTrue);
    });
  });

  group('5-second debounce transitions', () {
    test('transitions KOSONG -> TERISI only after 5 full seconds', () {
      final person = _personAtBottom(centerX: 0.4, bottomY: 0.6);
      var state = const TableMonitorState(zone: zone1);

      state = evaluator.evaluateZone(state, [person], atMs(0));
      expect(state.status, TableStatus.empty);
      expect(state.pendingStatus, TableStatus.occupied);

      state = evaluator.evaluateZone(state, [person], atMs(4900));
      expect(state.status, TableStatus.empty);

      state = evaluator.evaluateZone(state, [person], atMs(5000));
      expect(state.status, TableStatus.occupied);
      expect(state.pendingStatus, isNull);
    });

    test('transitions TERISI -> KOSONG only after 5 full seconds', () {
      var state = const TableMonitorState(
        zone: zone1,
        status: TableStatus.occupied,
        isRawOccupied: true,
      );

      state = evaluator.evaluateZone(state, const [], atMs(0));
      expect(state.status, TableStatus.occupied);
      expect(state.pendingStatus, TableStatus.empty);

      state = evaluator.evaluateZone(state, const [], atMs(4999));
      expect(state.status, TableStatus.occupied);

      state = evaluator.evaluateZone(state, const [], atMs(5000));
      expect(state.status, TableStatus.empty);
      expect(state.pendingStatus, isNull);
    });

    test('evaluates multiple tables independently', () {
      final personInZone1 = _personAtBottom(centerX: 0.4, bottomY: 0.6);
      var states = const [
        TableMonitorState(zone: zone1),
        TableMonitorState(zone: zone2),
      ];

      states = evaluator.evaluateAll(states, [personInZone1], atMs(0));
      states = evaluator.evaluateAll(states, [personInZone1], atMs(5000));

      expect(states[0].status, TableStatus.occupied);
      expect(states[1].status, TableStatus.empty);
    });
  });

  group('Flicker dropout tolerance (< 1 second)', () {
    test('does not reset 5s timer when person disappears for < 1s', () {
      final person = _personAtBottom(centerX: 0.4, bottomY: 0.6);
      var state = const TableMonitorState(zone: zone1);

      state = evaluator.evaluateZone(state, [person], atMs(0));
      state = evaluator.evaluateZone(state, const [], atMs(2000));
      state = evaluator.evaluateZone(state, const [], atMs(2800));
      expect(state.pendingStatus, TableStatus.occupied);
      expect(state.pendingSince, atMs(0));

      state = evaluator.evaluateZone(state, [person], atMs(2900));
      expect(state.pendingSince, atMs(0));
      expect(state.pendingMismatchSince, isNull);

      state = evaluator.evaluateZone(state, [person], atMs(5000));
      expect(state.status, TableStatus.occupied);
    });

    test('resets 5s timer when person disappears for >= 1s', () {
      final person = _personAtBottom(centerX: 0.4, bottomY: 0.6);
      var state = const TableMonitorState(zone: zone1);

      state = evaluator.evaluateZone(state, [person], atMs(0));
      state = evaluator.evaluateZone(state, const [], atMs(2000));
      state = evaluator.evaluateZone(state, const [], atMs(3000));
      expect(state.pendingStatus, isNull);
      expect(state.pendingSince, isNull);

      state = evaluator.evaluateZone(state, [person], atMs(3200));
      expect(state.status, TableStatus.empty);
      expect(state.pendingSince, atMs(3200));

      state = evaluator.evaluateZone(state, [person], atMs(8100));
      expect(state.status, TableStatus.empty);

      state = evaluator.evaluateZone(state, [person], atMs(8200));
      expect(state.status, TableStatus.occupied);
    });

    test('commits transition after brief dropout spanning the 5s mark', () {
      final person = _personAtBottom(centerX: 0.4, bottomY: 0.6);
      var state = const TableMonitorState(zone: zone1);

      state = evaluator.evaluateZone(state, [person], atMs(0));
      state = evaluator.evaluateZone(state, const [], atMs(4800));
      state = evaluator.evaluateZone(state, const [], atMs(5000));
      expect(state.status, TableStatus.empty);
      expect(state.pendingStatus, TableStatus.occupied);

      state = evaluator.evaluateZone(state, [person], atMs(5200));
      expect(state.status, TableStatus.occupied);
    });

    test('does not reset TERISI -> KOSONG timer on < 1s flicker', () {
      final person = _personAtBottom(centerX: 0.4, bottomY: 0.6);
      var state = const TableMonitorState(
        zone: zone1,
        status: TableStatus.occupied,
        isRawOccupied: true,
      );

      state = evaluator.evaluateZone(state, const [], atMs(0));
      state = evaluator.evaluateZone(state, [person], atMs(1500));
      state = evaluator.evaluateZone(state, [person], atMs(2200));
      state = evaluator.evaluateZone(state, const [], atMs(2300));
      expect(state.pendingSince, atMs(0));

      state = evaluator.evaluateZone(state, const [], atMs(5000));
      expect(state.status, TableStatus.empty);
    });
  });

  group('Needs cleaning structure without false positives', () {
    test('NoOpCleanlinessDetector never triggers needsCleaning', () {
      const enabledZone = TableZone(
        id: 't3',
        name: 'Meja 3',
        rect: NormalizedRect(left: 0.1, top: 0.1, right: 0.5, bottom: 0.5),
        dirtyDishDetectionEnabled: true,
      );
      final plate = _personAtBottom(
        centerX: 0.3,
        bottomY: 0.3,
        className: 'bowl',
      );
      var state = const TableMonitorState(zone: enabledZone);

      state = evaluator.evaluateZone(state, [plate], atMs(0));
      state = evaluator.evaluateZone(state, [plate], atMs(10000));
      expect(state.status, TableStatus.empty);
      expect(evaluator.cleanlinessDetector.isModelAvailable, isFalse);
    });

    test('supports future custom cleanliness detector when enabled', () {
      const customEvaluator = TableStatusEvaluator(
        cleanlinessDetector: _FakeDirtyDishDetector(true),
      );
      const enabledZone = TableZone(
        id: 't3',
        name: 'Meja 3',
        rect: NormalizedRect(left: 0.1, top: 0.1, right: 0.5, bottom: 0.5),
        dirtyDishDetectionEnabled: true,
      );
      var state = const TableMonitorState(zone: enabledZone);

      state = customEvaluator.evaluateZone(state, const [], atMs(0));
      state = customEvaluator.evaluateZone(state, const [], atMs(5000));
      expect(state.status, TableStatus.needsCleaning);
    });
  });

  group('TableZone serialization and NormalizedRect', () {
    test('TableZone round-trips through JSON', () {
      final restored = TableZone.fromJson(zone1.toJson());
      expect(restored, equals(zone1));
    });

    test('fromPoints normalizes drag in reverse direction', () {
      final rect = NormalizedRect.fromPoints(
        const Offset(0.8, 0.9),
        const Offset(0.2, 0.3),
      );
      expect(rect.left, closeTo(0.2, 1e-6));
      expect(rect.top, closeTo(0.3, 1e-6));
      expect(rect.right, closeTo(0.8, 1e-6));
      expect(rect.bottom, closeTo(0.9, 1e-6));
    });
  });
}
