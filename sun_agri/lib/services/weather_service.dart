import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {
  static const String _baseUrl = 'http://10.0.2.2:3000';

  Future<Map<String, dynamic>> getWeather(double lat, double lon) async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/api/weather?lat=$lat&lon=$lon'));
      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      return {'error': 'Failed to fetch weather'};
    } catch (e) {
      return {'error': e.toString()};
    }
  }

  Future<Map<String, dynamic>> getLocationName(double lat, double lon) async {
    try {
      final response = await http.get(
        Uri.parse('https://nominatim.openstreetmap.org/reverse?format=json&lat=$lat&lon=$lon'),
        headers: {'User-Agent': 'SmartAgriAI/1.0'},
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'city': data['address']?['city'] ?? data['address']?['town'] ?? data['address']?['village'] ?? 'Current Location'
        };
      }
      return {'city': 'Unknown'};
    } catch (e) {
      return {'city': 'Unknown'};
    }
  }
}