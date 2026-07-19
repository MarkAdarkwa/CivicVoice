import 'package:hive/hive.dart';

part 'cached_report_model.g.dart';

@HiveType(typeId: 0)
class CachedReportModel extends HiveObject {
  @HiveField(0)
  final String title;

  @HiveField(1)
  final String description;

  @HiveField(2)
  final double latitude;

  @HiveField(3)
  final double longitude;

  @HiveField(4)
  final String localImagePath;

  @HiveField(5)
  final String category;

  @HiveField(6)
  final DateTime createdAt;

  CachedReportModel({
    required this.title,
    required this.description,
    required this.category,
    required this.latitude,
    required this.longitude,
    required this.localImagePath,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
}
