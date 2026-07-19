import 'package:flutter_test/flutter_test.dart';
import 'package:civic_voice_main/features/issue_reporting/domain/entities/report_entity.dart';

void main() {
  group('ReportEntity', () {
    test('constructor sets defaults', () {
      final report = ReportEntity(
        title: 'Pothole on Main St',
        description: 'Large pothole near the intersection',
        category: 'Pothole',
        latitude: 40.7128,
        longitude: -74.0060,
      );

      expect(report.id, isNull);
      expect(report.status, 'open');
      expect(report.localImagePath, '');
      expect(report.imageUrl, isNull);
      expect(report.createdAt, isNotNull);
    });

    test('fromSupabase parses WKT POINT location', () {
      final json = {
        'id': 'abc-123',
        'title': 'Broken light',
        'description': 'Streetlight is out',
        'category': 'Broken Streetlight',
        'location': 'POINT(-74.006 40.7128)',
        'image_url': 'https://example.com/photo.jpg',
        'status': 'open',
        'created_at': '2026-07-13T10:00:00Z',
      };

      final report = ReportEntity.fromSupabase(json);

      expect(report.id, 'abc-123');
      expect(report.title, 'Broken light');
      expect(report.latitude, closeTo(40.7128, 0.001));
      expect(report.longitude, closeTo(-74.006, 0.001));
      expect(report.imageUrl, 'https://example.com/photo.jpg');
      expect(report.status, 'open');
    });

    test('fromSupabase parses GeoJSON location', () {
      final json = {
        'id': 'def-456',
        'title': 'Graffiti',
        'description': 'Wall tagged',
        'category': 'Graffiti',
        'location': {
          'type': 'Point',
          'coordinates': [-73.9857, 40.7484],
        },
        'status': 'resolved',
        'created_at': '2026-06-01T08:30:00Z',
      };

      final report = ReportEntity.fromSupabase(json);

      expect(report.latitude, closeTo(40.7484, 0.001));
      expect(report.longitude, closeTo(-73.9857, 0.001));
      expect(report.status, 'resolved');
    });

    test('fromSupabase handles missing fields gracefully', () {
      final json = <String, dynamic>{};

      final report = ReportEntity.fromSupabase(json);

      expect(report.title, '');
      expect(report.description, '');
      expect(report.category, 'Other');
      expect(report.latitude, 0);
      expect(report.longitude, 0);
      expect(report.status, 'open');
    });
  });
}
