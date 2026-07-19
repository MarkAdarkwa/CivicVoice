import '../entities/map_report_entity.dart';
import '../entities/report_entity.dart';

abstract class ReportRepository {
  Future<String> submitReport(ReportEntity report);
  Future<List<ReportEntity>> fetchReports();
  Future<int> syncCachedReports();
  Future<List<MapReportEntity>> fetchMapReports({
    double? minLng,
    double? minLat,
    double? maxLng,
    double? maxLat,
  });
}
