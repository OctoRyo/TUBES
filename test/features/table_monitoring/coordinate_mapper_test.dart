import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tracko/features/table_monitoring/models/normalized_rect.dart';
import 'package:tracko/features/table_monitoring/utils/coordinate_mapper.dart';
import 'package:tracko/features/table_monitoring/utils/yolo_stream_adapter.dart';

void main() {
  group('CoordinateMapper', () {
    test('maps frame coords accurately under BoxFit.cover horizontal crop', () {
      const frameBox = NormalizedRect(
        left: 0.25,
        top: 0.2,
        right: 0.75,
        bottom: 0.8,
      );
      final mapped = CoordinateMapper.mapFrameRectToPreviewNormalized(
        frameBox: frameBox,
        frameSize: const Size(720, 960),
        previewSize: const Size(360, 720),
        fit: BoxFit.cover,
      );

      // Frame scaled by 0.75 -> displayed 540x720, cropped 90px on each horizontal side.
      expect(mapped.left, closeTo((0.25 * 540 - 90) / 360, 1e-6));
      expect(mapped.right, closeTo((0.75 * 540 - 90) / 360, 1e-6));
      expect(mapped.top, closeTo(0.2, 1e-6));
      expect(mapped.bottom, closeTo(0.8, 1e-6));
    });

    test('maps frame coords accurately under BoxFit.cover vertical crop', () {
      const frameBox = NormalizedRect(
        left: 0.1,
        top: 0.25,
        right: 0.9,
        bottom: 0.75,
      );
      final mapped = CoordinateMapper.mapFrameRectToPreviewNormalized(
        frameBox: frameBox,
        frameSize: const Size(500, 1000),
        previewSize: const Size(500, 500),
        fit: BoxFit.cover,
      );

      // Displayed 500x1000, cropped 250px top and bottom.
      expect(mapped.left, closeTo(0.1, 1e-6));
      expect(mapped.right, closeTo(0.9, 1e-6));
      expect(mapped.top, closeTo(0.0, 1e-6));
      expect(mapped.bottom, closeTo(1.0, 1e-6));
    });

    test('returns original rect when aspect ratios match or frameSize missing', () {
      const frameBox = NormalizedRect(
        left: 0.2,
        top: 0.3,
        right: 0.6,
        bottom: 0.7,
      );
      final sameRatio = CoordinateMapper.mapFrameRectToPreviewNormalized(
        frameBox: frameBox,
        frameSize: const Size(720, 1280),
        previewSize: const Size(360, 640),
        fit: BoxFit.cover,
      );
      final noFrame = CoordinateMapper.mapFrameRectToPreviewNormalized(
        frameBox: frameBox,
        frameSize: null,
        previewSize: const Size(360, 640),
        fit: BoxFit.cover,
      );
      expect(sameRatio.left, closeTo(frameBox.left, 1e-6));
      expect(sameRatio.bottom, closeTo(frameBox.bottom, 1e-6));
      expect(noFrame, equals(frameBox));
    });

    test('maps frame coords accurately under BoxFit.contain', () {
      const frameBox = NormalizedRect(
        left: 0.0,
        top: 0.0,
        right: 1.0,
        bottom: 1.0,
      );
      final mapped = CoordinateMapper.mapFrameRectToPreviewNormalized(
        frameBox: frameBox,
        frameSize: const Size(1000, 500),
        previewSize: const Size(500, 500),
        fit: BoxFit.contain,
      );

      expect(mapped.left, closeTo(0.0, 1e-6));
      expect(mapped.right, closeTo(1.0, 1e-6));
      expect(mapped.top, closeTo(0.25, 1e-6));
      expect(mapped.bottom, closeTo(0.75, 1e-6));
    });
  });

  group('YoloStreamAdapter', () {
    test('parses valid stream payload and ignores malformed entries', () {
      final parsed = YoloStreamAdapter.parse({
        'imageWidth': 720,
        'imageHeight': 1280,
        'detections': [
          {
            'className': 'person',
            'confidence': 0.87,
            'normalizedBox': {
              'left': 0.1,
              'top': 0.2,
              'right': 0.5,
              'bottom': 0.9,
            },
          },
          {'className': 'broken'},
        ],
      });

      expect(parsed.frameSize, const Size(720, 1280));
      expect(parsed.detections, hasLength(1));
      expect(parsed.detections.first.className, 'person');
      expect(parsed.detections.first.bottomCenterX, closeTo(0.3, 1e-6));
      expect(parsed.detections.first.bottomCenterY, closeTo(0.9, 1e-6));
    });
  });
}
