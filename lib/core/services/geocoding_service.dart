import 'dart:convert';

import 'package:http/http.dart' as http;

class GeocodingResult {
  final String displayName;
  final double latitude;
  final double longitude;

  const GeocodingResult({
    required this.displayName,
    required this.latitude,
    required this.longitude,
  });

  factory GeocodingResult.fromJson(Map<String, dynamic> json) {
    return GeocodingResult(
      displayName: json['display_name'] as String,
      latitude: double.parse(json['lat'] as String),
      longitude: double.parse(json['lon'] as String),
    );
  }
}

class GeocodingService {
  static const _baseUrl = 'https://nominatim.openstreetmap.org';

  final http.Client _client;

  GeocodingService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<GeocodingResult>> search(
    String query, {
    double? nearLat,
    double? nearLng,
  }) async {
    if (query.trim().length < 3) return [];

    final params = <String, String>{
      'q': query,
      'format': 'json',
      'limit': '5',
      'addressdetails': '1',
    };

    if (nearLat != null && nearLng != null) {
      params['viewbox'] =
          '${nearLng - 0.5},${nearLat - 0.5},${nearLng + 0.5},${nearLat + 0.5}';
      params['bounded'] = '0';
    }

    final uri = Uri.parse('$_baseUrl/search').replace(queryParameters: params);

    final response = await _client.get(uri, headers: {
      'User-Agent': 'CivicVoice/1.0',
      'Accept': 'application/json',
    });

    if (response.statusCode != 200) return [];

    final List<dynamic> data = json.decode(response.body);
    return data
        .map((e) => GeocodingResult.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  void dispose() {
    _client.close();
  }
}
