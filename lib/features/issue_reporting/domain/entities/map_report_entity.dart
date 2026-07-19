class MapReportEntity {
  final String id;
  final String title;
  final String description;
  final String category;
  final double latitude;
  final double longitude;
  final String? imageUrl;
  final String status;
  final DateTime createdAt;
  final String markerColorHex;
  final String iconIdentifier;
  final int priorityScore;
  final DateTime autoExpireAt;
  final int duplicateThresholdMeters;
  final String? clusterParentId;
  final String mapTooltipTitle;
  final String statusLabel;

  const MapReportEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.latitude,
    required this.longitude,
    this.imageUrl,
    required this.status,
    required this.createdAt,
    required this.markerColorHex,
    required this.iconIdentifier,
    required this.priorityScore,
    required this.autoExpireAt,
    this.duplicateThresholdMeters = 15,
    this.clusterParentId,
    required this.mapTooltipTitle,
    required this.statusLabel,
  });

  factory MapReportEntity.fromRpc(Map<String, dynamic> json) {
    return MapReportEntity(
      id: json['report_id'] as String,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? 'Other',
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      imageUrl: json['image_url'] as String?,
      status: json['status'] as String? ?? 'open',
      createdAt: DateTime.parse(json['created_at'] as String),
      markerColorHex: json['marker_color_hex'] as String? ?? '#808080',
      iconIdentifier: json['icon_identifier'] as String? ?? 'report',
      priorityScore: json['priority_score'] as int? ?? 1,
      autoExpireAt: DateTime.parse(json['auto_expire_at'] as String),
      duplicateThresholdMeters: json['duplicate_threshold_meters'] as int? ?? 15,
      clusterParentId: json['cluster_parent_id'] as String?,
      mapTooltipTitle: json['map_tooltip_title'] as String? ?? '',
      statusLabel: json['status_label'] as String? ?? 'Open',
    );
  }
}
