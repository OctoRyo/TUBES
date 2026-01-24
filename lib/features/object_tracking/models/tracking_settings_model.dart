class TrackingSettings {
  final double confidenceThreshold;
  final String yoloModel;
  final String cameraResolution;
  final bool showDistance;
  final bool showConfidence;
  final bool showTrackId;
  final bool enableSound;
  final bool showGrid;
  final bool enableHeatMap;
  final bool enablePathTracking;
  final bool enableCollisionAlerts;
  final Map<String, bool> enabledObjectClasses;

  TrackingSettings({
    this.confidenceThreshold = 0.5,
    this.yoloModel = 'yolov8n',
    this.cameraResolution = 'medium',
    this.showDistance = true,
    this.showConfidence = true,
    this.showTrackId = true,
    this.enableSound = false,
    this.showGrid = false,
    this.enableHeatMap = false,
    this.enablePathTracking = false,
    this.enableCollisionAlerts = false,
    this.enabledObjectClasses = const {},
  });

  TrackingSettings copyWith({
    double? confidenceThreshold,
    String? yoloModel,
    String? cameraResolution,
    bool? showDistance,
    bool? showConfidence,
    bool? showTrackId,
    bool? enableSound,
    bool? showGrid,
    bool? enableHeatMap,
    bool? enablePathTracking,
    bool? enableCollisionAlerts,
    Map<String, bool>? enabledObjectClasses,
  }) {
    return TrackingSettings(
      confidenceThreshold: confidenceThreshold ?? this.confidenceThreshold,
      yoloModel: yoloModel ?? this.yoloModel,
      cameraResolution: cameraResolution ?? this.cameraResolution,
      showDistance: showDistance ?? this.showDistance,
      showConfidence: showConfidence ?? this.showConfidence,
      showTrackId: showTrackId ?? this.showTrackId,
      enableSound: enableSound ?? this.enableSound,
      showGrid: showGrid ?? this.showGrid,
      enableHeatMap: enableHeatMap ?? this.enableHeatMap,
      enablePathTracking: enablePathTracking ?? this.enablePathTracking,
      enableCollisionAlerts:
          enableCollisionAlerts ?? this.enableCollisionAlerts,
      enabledObjectClasses: enabledObjectClasses ?? this.enabledObjectClasses,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'confidenceThreshold': confidenceThreshold,
      'yoloModel': yoloModel,
      'cameraResolution': cameraResolution,
      'showDistance': showDistance,
      'showConfidence': showConfidence,
      'showTrackId': showTrackId,
      'enableSound': enableSound,
      'showGrid': showGrid,
      'enableHeatMap': enableHeatMap,
      'enablePathTracking': enablePathTracking,
      'enableCollisionAlerts': enableCollisionAlerts,
      'enabledObjectClasses': enabledObjectClasses,
    };
  }

  factory TrackingSettings.fromJson(Map<String, dynamic> json) {
    return TrackingSettings(
      confidenceThreshold: json['confidenceThreshold'] ?? 0.5,
      yoloModel: json['yoloModel'] ?? 'yolov8n',
      cameraResolution: json['cameraResolution'] ?? 'medium',
      showDistance: json['showDistance'] ?? true,
      showConfidence: json['showConfidence'] ?? true,
      showTrackId: json['showTrackId'] ?? true,
      enableSound: json['enableSound'] ?? false,
      showGrid: json['showGrid'] ?? false,
      enableHeatMap: json['enableHeatMap'] ?? false,
      enablePathTracking: json['enablePathTracking'] ?? false,
      enableCollisionAlerts: json['enableCollisionAlerts'] ?? false,
      enabledObjectClasses: Map<String, bool>.from(
        json['enabledObjectClasses'] ?? {},
      ),
    );
  }
}
