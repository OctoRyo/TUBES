import 'package:tracko/features/table_monitoring/models/normalized_rect.dart';

class TableZone {
  final String id;
  final String name;
  final NormalizedRect rect;

  const TableZone({
    required this.id,
    required this.name,
    required this.rect,
  });

  TableZone copyWith({
    String? id,
    String? name,
    NormalizedRect? rect,
  }) {
    return TableZone(
      id: id ?? this.id,
      name: name ?? this.name,
      rect: rect ?? this.rect,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'rect': rect.toJson(),
    };
  }

  factory TableZone.fromJson(Map<String, dynamic> json) {
    return TableZone(
      id: json['id'] as String,
      name: json['name'] as String,
      rect: NormalizedRect.fromJson(json['rect'] as Map<String, dynamic>),
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is TableZone &&
            id == other.id &&
            name == other.name &&
            rect == other.rect;
  }

  @override
  int get hashCode => Object.hash(id, name, rect);
}
