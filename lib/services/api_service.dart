import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/alert_model.dart';

class ApiService {
  // Android emulator  → 'http://10.0.2.2:8000/api'
  // Real phone (WiFi) → 'http://192.168.1.X:8000/api'
  // Production        → 'https://your-backend.onrender.com/api'
  String baseUrl = 
    'https://village-alerts-backend-production.up.railway.app/api';

  static const Duration _timeout = Duration(seconds: 10);

  Future<List<AlertModel>> fetchAlerts({
    double? lat,
    double? lon,
    List<String>? categories,
    String? district,
  }) async {
    final params = <String, String>{};
    if (lat != null) params['lat'] = lat.toString();
    if (lon != null) params['lon'] = lon.toString();
    if (categories != null && categories.isNotEmpty) {
      params['categories'] = categories.join(',');
    }
    if (district != null && district.isNotEmpty) {
      params['district'] = district;
    }

    final uri =
        Uri.parse('$baseUrl/alerts/').replace(queryParameters: params);
    try {
      final response = await http.get(uri).timeout(_timeout);
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((j) => AlertModel.fromJson(j)).toList();
      }
      throw Exception('Server error: ${response.statusCode}');
    } catch (e) {
      throw Exception('Failed to load alerts: $e');
    }
  }

  Future<WeatherInfo> fetchWeather(double lat, double lon) async {
    final uri = Uri.parse('$baseUrl/weather/').replace(
      queryParameters: {
        'lat': lat.toString(),
        'lon': lon.toString(),
      },
    );
    final response = await http.get(uri).timeout(_timeout);
    if (response.statusCode == 200) {
      return WeatherInfo.fromJson(json.decode(response.body));
    }
    throw Exception('Weather unavailable');
  }

  Future<void> registerDevice({
    required String fcmToken,
    String village = '',
    String district = '',
    String state = '',
    double? latitude,
    double? longitude,
    List<String>? subscribedCategories,
  }) async {
    final uri = Uri.parse('$baseUrl/devices/register/');
    await http
        .post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: json.encode({
            'fcm_token': fcmToken,
            'village': village,
            'district': district,
            'state': state,
            'latitude': latitude,
            'longitude': longitude,
            'subscribed_categories': subscribedCategories ??
                [
                  'weather', 'pest', 'water', 'market',
                  'scheme', 'community', 'emergency'
                ],
          }),
        )
        .timeout(_timeout);
  }
}
