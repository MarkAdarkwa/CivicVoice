import 'dart:io';

import 'package:hive/hive.dart';
import 'package:path/path.dart' as p;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/map_report_entity.dart';
import '../../domain/entities/report_entity.dart';
import '../../domain/repository/report_repository.dart';
import '../models/cached_report_model.dart';

class ReportRepositoryImpl implements ReportRepository {
  final SupabaseClient _supabaseClient;
  final Box<CachedReportModel> _reportBox;

  ReportRepositoryImpl(this._supabaseClient, this._reportBox);

  @override
  Future<String> submitReport(ReportEntity report) async {
    try {
      final imageUrl = await _uploadImage(report.localImagePath);
      final wktLocation = 'POINT(${report.longitude} ${report.latitude})';

      await _supabaseClient.from('reports').insert({
        'user_id': _supabaseClient.auth.currentUser?.id,
        'title': report.title,
        'description': report.description,
        'category': report.category,
        'location': wktLocation,
        'image_url': imageUrl,
        'status': 'open',
      });

      return 'online';
    } on SocketException {
      await _cacheReportOffline(report);
      return 'offline';
    } catch (e) {
      if (_isNetworkError(e)) {
        await _cacheReportOffline(report);
        return 'offline';
      }
      rethrow;
    }
  }

  @override
  Future<List<ReportEntity>> fetchReports() async {
    try {
      final response = await _supabaseClient
          .from('reports')
          .select()
          .order('created_at', ascending: false);

      final cloudReports = (response as List)
          .map((json) => ReportEntity.fromSupabase(json as Map<String, dynamic>))
          .toList();

      return cloudReports;
    } catch (e) {
      return [];
    }
  }

  @override
  Future<List<MapReportEntity>> fetchMapReports({
    double? minLng,
    double? minLat,
    double? maxLng,
    double? maxLat,
  }) async {
    try {
      final params = <String, dynamic>{};
      if (minLng != null && minLat != null && maxLng != null && maxLat != null) {
        params['p_min_lng'] = minLng;
        params['p_min_lat'] = minLat;
        params['p_max_lng'] = maxLng;
        params['p_max_lat'] = maxLat;
      }

      final response = await _supabaseClient.rpc(
        'get_map_reports',
        params: params,
      );

      return (response as List)
          .map((json) => MapReportEntity.fromRpc(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  @override
  Future<int> syncCachedReports() async {
    final cached = _reportBox.values.toList();
    if (cached.isEmpty) return 0;

    int synced = 0;
    final keysToDelete = <dynamic>[];

    for (final report in cached) {
      try {
        final imageUrl = await _uploadImage(report.localImagePath);
        final wktLocation = 'POINT(${report.longitude} ${report.latitude})';

        await _supabaseClient.from('reports').insert({
          'user_id': _supabaseClient.auth.currentUser?.id,
          'title': report.title,
          'description': report.description,
          'category': report.category,
          'location': wktLocation,
          'image_url': imageUrl,
          'status': 'open',
        });

        keysToDelete.add(report.key);
        synced++;
      } catch (e) {
        if (_isNetworkError(e)) break;
      }
    }

    for (final key in keysToDelete) {
      await _reportBox.delete(key);
    }

    return synced;
  }

  Future<String?> _uploadImage(String localPath) async {
    if (localPath.isEmpty) return null;

    final file = File(localPath);
    if (!await file.exists()) return null;

    final fileName =
        '${DateTime.now().millisecondsSinceEpoch}_${p.basename(file.path)}';

    await _supabaseClient.storage.from('issue-photos').upload(
          fileName,
          file,
          fileOptions: const FileOptions(cacheControl: '3600', upsert: false),
        );

    return _supabaseClient.storage.from('issue-photos').getPublicUrl(fileName);
  }

  Future<void> _cacheReportOffline(ReportEntity report) async {
    final cachedReport = CachedReportModel(
      title: report.title,
      description: report.description,
      category: report.category,
      latitude: report.latitude,
      longitude: report.longitude,
      localImagePath: report.localImagePath,
    );
    await _reportBox.add(cachedReport);
  }

  bool _isNetworkError(Object e) {
    if (e is SocketException) return true;
    final msg = e.toString();
    return msg.contains('ClientException') ||
        msg.contains('HandshakeException') ||
        msg.contains('SocketException');
  }
}

const _offlineTtlDays = <String, int>{
  'Flooding': 2,
  'Broken Streetlight': 30,
  'Graffiti': 14,
  'Pothole': 45,
  'Illegal Dumping': 7,
  'Damaged Sign': 30,
  'Fallen Tree': 30,
  'Broken Sidewalk': 30,
  'Other': 30,
};

const _offlinePriority = <String, int>{
  'Flooding': 5,
  'Illegal Dumping': 5,
  'Pothole': 4,
  'Fallen Tree': 4,
  'Broken Streetlight': 3,
  'Broken Sidewalk': 3,
  'Damaged Sign': 3,
  'Graffiti': 2,
  'Other': 1,
};

const _offlineIcons = <String, String>{
  'Flooding': 'water_drop',
  'Broken Streetlight': 'lightbulb_outline',
  'Graffiti': 'brush',
  'Pothole': 'construction',
  'Illegal Dumping': 'delete',
  'Fallen Tree': 'park',
  'Broken Sidewalk': 'construction',
  'Damaged Sign': 'warning',
  'Other': 'report',
};

String _statusColor(String status) {
  return switch (status) {
    'open' => '#FF0000',
    'in_progress' => '#FFD700',
    'resolved' => '#008000',
    _ => '#808080',
  };
}

String _statusLabel(String status) {
  return switch (status) {
    'open' => 'Open',
    'in_progress' => 'In Progress',
    'resolved' => 'Resolved',
    _ => status,
  };
}

class OfflineOnlyReportRepository implements ReportRepository {
  final Box<CachedReportModel> _reportBox;

  OfflineOnlyReportRepository(this._reportBox);

  @override
  Future<String> submitReport(ReportEntity report) async {
    final cachedReport = CachedReportModel(
      title: report.title,
      description: report.description,
      category: report.category,
      latitude: report.latitude,
      longitude: report.longitude,
      localImagePath: report.localImagePath,
    );
    await _reportBox.add(cachedReport);
    return 'offline';
  }

  @override
  Future<List<ReportEntity>> fetchReports() async {
    return _reportBox.values
        .map((m) => ReportEntity(
              title: m.title,
              description: m.description,
              category: m.category,
              latitude: m.latitude,
              longitude: m.longitude,
              localImagePath: m.localImagePath,
              createdAt: m.createdAt,
            ))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<List<MapReportEntity>> fetchMapReports({
    double? minLng,
    double? minLat,
    double? maxLng,
    double? maxLat,
  }) async {
    final now = DateTime.now();
    final reports = _reportBox.values.toList();
    final result = <MapReportEntity>[];

    for (final m in reports) {
      final ttlDays = _offlineTtlDays[m.category] ?? 30;
      final expiry = m.createdAt.add(Duration(days: ttlDays));
      if (expiry.isBefore(now)) continue;

      result.add(MapReportEntity(
        id: m.key.toString(),
        title: m.title,
        description: m.description,
        category: m.category,
        latitude: m.latitude,
        longitude: m.longitude,
        status: 'open',
        createdAt: m.createdAt,
        markerColorHex: _statusColor('open'),
        iconIdentifier: _offlineIcons[m.category] ?? 'report',
        priorityScore: _offlinePriority[m.category] ?? 1,
        autoExpireAt: expiry,
        mapTooltipTitle: '${m.category}: ${m.title.length > 40 ? m.title.substring(0, 40) : m.title}',
        statusLabel: _statusLabel('open'),
      ));
    }

    result.sort((a, b) => b.priorityScore.compareTo(a.priorityScore));
    return result;
  }

  @override
  Future<int> syncCachedReports() async => 0;
}
