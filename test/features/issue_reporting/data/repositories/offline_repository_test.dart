import 'package:civic_voice_main/features/issue_reporting/data/models/cached_report_model.dart';
import 'package:civic_voice_main/features/issue_reporting/data/repositories/report_repository_impl.dart';
import 'package:civic_voice_main/features/issue_reporting/domain/entities/report_entity.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

void main() {
  group('OfflineOnlyReportRepository', () {
    late Box<CachedReportModel> box;
    late OfflineOnlyReportRepository repo;

    setUp(() async {
      Hive.init('./test_hive');
      if (!Hive.isAdapterRegistered(0)) {
        Hive.registerAdapter(CachedReportModelAdapter());
      }
      box = await Hive.openBox<CachedReportModel>(
          'test_reports_${DateTime.now().millisecondsSinceEpoch}');
      repo = OfflineOnlyReportRepository(box);
    });

    tearDown(() async {
      await box.deleteFromDisk();
    });

    test('submitReport caches locally and returns offline', () async {
      final report = ReportEntity(
        title: 'Test pothole',
        description: 'A big hole',
        category: 'Pothole',
        latitude: 40.0,
        longitude: -74.0,
        localImagePath: '/tmp/photo.jpg',
      );

      final result = await repo.submitReport(report);

      expect(result, 'offline');
      expect(box.length, 1);
      expect(box.values.first.title, 'Test pothole');
      expect(box.values.first.category, 'Pothole');
    });

    test('fetchReports returns cached reports sorted by date', () async {
      await box.add(CachedReportModel(
        title: 'Older',
        description: 'Old report',
        category: 'Other',
        latitude: 0,
        longitude: 0,
        localImagePath: '',
        createdAt: DateTime(2026, 1, 1),
      ));
      await box.add(CachedReportModel(
        title: 'Newer',
        description: 'New report',
        category: 'Pothole',
        latitude: 0,
        longitude: 0,
        localImagePath: '',
        createdAt: DateTime(2026, 7, 1),
      ));

      final reports = await repo.fetchReports();

      expect(reports.length, 2);
      expect(reports.first.title, 'Newer');
      expect(reports.last.title, 'Older');
    });

    test('syncCachedReports returns 0 (no-op for offline repo)', () async {
      final result = await repo.syncCachedReports();
      expect(result, 0);
    });
  });
}
