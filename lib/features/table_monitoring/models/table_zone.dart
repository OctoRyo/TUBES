import 'package:tracko/features/table_monitoring/models/normalized_rect.dart';

class TableZone {
  final String id;
  final String name;
  final NormalizedRect rect;
  final bool dirtyDishDetectionEnabled;

  const TableZone({
    required this.id,
    required this.name,
    required this.rect,
    this.dirtyDishDetectionEnabled = false,
  });

  TableZone copyWith({
    String? id,
    String? name,
    NormalizedRect? rect,
    bool? dirtyDishDetectionEnabled,
  }) {
    return TableZone(
      id: id ?? this.id,
      name: name ?? this.name,
      rect: rect ?? this.rect,
      dirtyDishDetectionEnabled:
          dirtyDishDetectionEnabled ?? this.dirtyDishDetectionEnabled,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'rect': rect.toJson(),
      'dirtyDishDetectionEnabled': dirtyDishDetectionEnabled,
    };
  }

  factory TableZone.fromJson(Map<String, dynamic> json) {
    return TableZone(
      id: json['id'] as String,
      name: json['name'] as String,
      rect: NormalizedRect.fromJson(json['rect'] as Map<String, dynamic>),
      dirtyDishDetectionEnabled:
          json['dirtyDishDetectionEnabled'] as bool? ?? false,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is TableZone &&
            id == other.id &&
            name == other.name &&
            rect == other.rect &&
            dirtyDishDetectionEnabled == other.dirtyDishDetectionEnabled;
  }

  @override
  int get hashCode => Object.hash(id, name, rect, dirtyDishDetectionEnabled);
}
