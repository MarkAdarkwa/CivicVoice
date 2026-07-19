class ReportEntity {
  final String? id;
  final String title;
  final String description;
  final String category;
  final double latitude;
  final double longitude;
  final String localImagePath;
  final String? imageUrl;
  final String status;
  final DateTime createdAt;

  ReportEntity({
    this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.latitude,
    required this.longitude,
    this.localImagePath = '',
    this.imageUrl,
    this.status = 'open',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory ReportEntity.fromSupabase(Map<String, dynamic> json) {
    double lat = 0;
    double lng = 0;

    final loc = json['location'];
    if (loc is String) {
      final match = RegExp(r'POINT\(([-\d.]+)\s+([-\d.]+)\)').firstMatch(loc);
      if (match != null) {
        lng = double.parse(match.group(1)!);
        lat = double.parse(match.group(2)!);
      }
    } else if (loc is Map) {
      final coords = loc['coordinates'] as List?;
      if (coords != null && coords.length == 2) {
        lng = (coords[0] as num).toDouble();
        lat = (coords[1] as num).toDouble();
      }
    }

    return ReportEntity(
      id: json['id'] as String?,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? 'Other',
      latitude: lat,
      longitude: lng,
      imageUrl: json['image_url'] as String?,
      status: json['status'] as String? ?? 'open',
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
