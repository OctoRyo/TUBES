class SessionModel {
  final String id;
  final DateTime startTime;
  final DateTime? endTime;
  final int totalDetections;
  final Map<String, int> objectCounts;
  final double averageFps;
  final String? screenshotPath;
  final String? videoPath;

  SessionModel({
    required this.id,
    required this.startTime,
    this.endTime,
    this.totalDetections = 0,
    this.objectCounts = const {},
    this.averageFps = 0.0,
    this.screenshotPath,
    this.videoPath,
  });

  Duration get duration {
    final end = endTime ?? DateTime.now();
    return end.difference(startTime);
  }

  bool get isActive => endTime == null;

  SessionModel copyWith({
    String? id,
    DateTime? startTime,
    DateTime? endTime,
    int? totalDetections,
    Map<String, int>? objectCounts,
    double? averageFps,
    String? screenshotPath,
    String? videoPath,
  }) {
    return SessionModel(
      id: id ?? this.id,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      totalDetections: totalDetections ?? this.totalDetections,
      objectCounts: objectCounts ?? this.objectCounts,
      averageFps: averageFps ?? this.averageFps,
      screenshotPath: screenshotPath ?? this.screenshotPath,
      videoPath: videoPath ?? this.videoPath,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'totalDetections': totalDetections,
      'objectCounts': objectCounts,
      'averageFps': averageFps,
      'screenshotPath': screenshotPath,
      'videoPath': videoPath,
    };
  }

  factory SessionModel.fromJson(Map<String, dynamic> json) {
    return SessionModel(
      id: json['id'],
      startTime: DateTime.parse(json['startTime']),
      endTime: json['endTime'] != null ? DateTime.parse(json['endTime']) : null,
      totalDetections: json['totalDetections'] ?? 0,
      objectCounts: Map<String, int>.from(json['objectCounts'] ?? {}),
      averageFps: json['averageFps'] ?? 0.0,
      screenshotPath: json['screenshotPath'],
      videoPath: json['videoPath'],
    );
  }
}
