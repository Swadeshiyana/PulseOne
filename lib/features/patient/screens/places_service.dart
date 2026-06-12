import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';

class PlacesService {
  static const String _apiKey =
      'AIzaSyBaf0_tmICjkl8-u7c4akzphbv8OJ47mhM';
  static const String _baseUrl =
      'https://maps.googleapis.com/maps/api/place'
      '/nearbysearch/json';

  // ── Generic nearby fetch ──────────────────────────
  static Future<List<Map<String, dynamic>>> fetchNearby({
    required Position position,
    required String keyword,
    String type = 'hospital',
    int radiusMeters = 10000,
  }) async {
    final lat = position.latitude;
    final lng = position.longitude;

    final url = Uri.parse(
      '$_baseUrl'
          '?location=$lat,$lng'
          '&radius=$radiusMeters'
          '&type=$type'
          '&keyword=$keyword'
          '&key=$_apiKey',
    );

    try {
      final response = await http
          .get(url)
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) return [];

      final data = jsonDecode(response.body);

      if (data['status'] != 'OK' &&
          data['status'] != 'ZERO_RESULTS') {
        return [];
      }

      final List results = data['results'] ?? [];
      final List<Map<String, dynamic>> places = [];

      for (final place in results) {
        final placeLat =
        place['geometry']['location']['lat']
        as double;
        final placeLng =
        place['geometry']['location']['lng']
        as double;

        final distMeters = Geolocator.distanceBetween(
            lat, lng, placeLat, placeLng);
        final distKm = distMeters / 1000;

        places.add({
          'placeId':  place['place_id'] ?? '',
          'name':     place['name'] ?? 'Unknown',
          'address':  place['vicinity'] ?? '',
          'rating':
          (place['rating'] ?? 4.0).toDouble(),
          'lat':      placeLat,
          'lng':      placeLng,
          'distance': distKm,
          'distanceStr': distKm < 1
              ? '${distMeters.toInt()} m'
              : '${distKm.toStringAsFixed(1)} km',
          'open': place['opening_hours']
          ?['open_now'] ??
              true,
        });
      }

      places.sort((a, b) =>
          (a['distance'] as double)
              .compareTo(b['distance'] as double));

      return places;
    } catch (e) {
      return [];
    }
  }

  // ── Fetch hospitals ───────────────────────────────
  static Future<List<Map<String, dynamic>>>
  fetchHospitals(Position position) =>
      fetchNearby(
        position:     position,
        keyword:      'hospital',
        type:         'hospital',
        radiusMeters: 10000,
      );

  // ── Fetch diagnostic labs ─────────────────────────
  static Future<List<Map<String, dynamic>>>
  fetchLabs(Position position) =>
      fetchNearby(
        position:     position,
        keyword:      'pathology diagnostic lab',
        type:         'health',
        radiusMeters: 8000,
      );

  // ── Fetch clinics / doctors ───────────────────────
  static Future<List<Map<String, dynamic>>>
  fetchClinics(Position position) =>
      fetchNearby(
        position:     position,
        keyword:      'clinic doctor',
        type:         'doctor',
        radiusMeters: 8000,
      );
}