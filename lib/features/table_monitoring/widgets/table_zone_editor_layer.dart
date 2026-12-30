import 'package:flutter/material.dart';
import 'package:tracko/features/table_monitoring/models/normalized_rect.dart';

class TableZoneEditorLayer extends StatefulWidget {
  final bool isDrawingMode;
  final ValueChanged<NormalizedRect?> onDraftChanged;
  final ValueChanged<NormalizedRect> onZoneDrawn;
  final ValueChanged<Offset> onTapNormalized;

  const TableZoneEditorLayer({
    super.key,
    required this.isDrawingMode,
    required this.onDraftChanged,
    required this.onZoneDrawn,
    required this.onTapNormalized,
  });

  @override
  State<TableZoneEditorLayer> createState() => _TableZoneEditorLayerState();
}

class _TableZoneEditorLayerState extends State<TableZoneEditorLayer> {
  Offset? _dragStartNormalized;
  NormalizedRect? _currentDraft;

  Offset _toNormalized(Offset localPosition, Size size) {
    if (size.width <= 0 || size.height <= 0) return Offset.zero;
    return Offset(
      (localPosition.dx / size.width).clamp(0.0, 1.0),
      (localPosition.dy / size.height).clamp(0.0, 1.0),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);

        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTapUp: widget.isDrawingMode
              ? null
              : (details) => widget.onTapNormalized(
                  _toNormalized(details.localPosition, size),
                ),
          onPanStart: widget.isDrawingMode
              ? (details) {
                  final start = _toNormalized(details.localPosition, size);
                  _dragStartNormalized = start;
                  _currentDraft = NormalizedRect.fromPoints(start, start);
                  widget.onDraftChanged(_currentDraft);
                }
              : null,
          onPanUpdate: widget.isDrawingMode
              ? (details) {
                  final start = _dragStartNormalized;
                  if (start == null) return;
                  final current = _toNormalized(details.localPosition, size);
                  _currentDraft = NormalizedRect.fromPoints(start, current);
                  widget.onDraftChanged(_currentDraft);
                }
              : null,
          onPanEnd: widget.isDrawingMode
              ? (_) {
                  final draft = _currentDraft;
                  _dragStartNormalized = null;
                  _currentDraft = null;
                  widget.onDraftChanged(null);
                  if (draft != null) {
                    widget.onZoneDrawn(draft);
                  }
                }
              : null,
          onPanCancel: widget.isDrawingMode
              ? () {
                  _dragStartNormalized = null;
                  _currentDraft = null;
                  widget.onDraftChanged(null);
                }
              : null,
          child: const SizedBox.expand(),
        );
      },
    );
  }
}
