import 'package:flutter_test/flutter_test.dart';
import 'package:civic_voice_main/features/issue_reporting/data/models/cached_report_model.dart';

void main() {
  group('CachedReportModel', () {
    test('sets createdAt to now when not provided', () {
      final before = DateTime.now();
      final model = CachedReportModel(
        title: 'Test',
        description: 'Desc',
        category: 'Other',
        latitude: 0,
        longitude: 0,
        localImagePath: '',
      );
      final after = DateTime.now();

      expect(model.createdAt.isAfter(before.subtract(const Duration(seconds: 1))), isTrue);
      expect(model.createdAt.isBefore(after.add(const Duration(seconds: 1))), isTrue);
    });

    test('uses provided createdAt', () {
      final date = DateTime(2026, 1, 15);
      final model = CachedReportModel(
        title: 'Test',
        description: 'Desc',
        category: 'Pothole',
        latitude: 40.0,
        longitude: -74.0,
        localImagePath: '/tmp/img.jpg',
        createdAt: date,
      );

      expect(model.createdAt, date);
      expect(model.category, 'Pothole');
    });
  });
}
