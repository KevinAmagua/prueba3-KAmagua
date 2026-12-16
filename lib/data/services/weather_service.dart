import 'dart:convert';
import 'package:http/http.dart' as http;

/// Único acceso a la API externa de clima (Open-Meteo, tier gratuito).
class WeatherService {
  Future<Map<String, dynamic>> getWeather(double lat, double lon) async {
    try {
      final url = Uri.parse(
        'https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lon'
        '&current=temperature_2m,relative_humidity_2m,wind_speed_10m,weather_code',
      );
      final response = await http.get(url).timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) {
        return {'error': 'No se pudo obtener el clima'};
      }

      final current = json.decode(response.body)['current'];
      return {
        'temperature': current['temperature_2m'],
        'windSpeed': current['wind_speed_10m'],
        'condition': _getWeatherCondition(current['weather_code']),
      };
    } catch (_) {
      return {'error': 'No se pudo obtener el clima'};
    }
  }

  String _getWeatherCondition(int code) {
    if (code == 0) return 'Despejado';
    if (code >= 1 && code <= 3) return 'Parcialmente nublado';
    if (code >= 51 && code <= 67) return 'Lluvia / Nevada';
    if (code >= 71 && code <= 77) return 'Nevada';
    if (code >= 95) return 'Tormenta eléctrica';
    return 'Nublado / Variable';
  }
}
