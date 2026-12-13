import 'dart:convert';
import 'dart:io';

class LiveWeatherData {
  final int temperatureC;
  final int humidityPct;
  final String cityNameAr;
  final String cityNameEn;

  const LiveWeatherData({
    required this.temperatureC,
    required this.humidityPct,
    required this.cityNameAr,
    required this.cityNameEn,
  });
}

class WeatherCity {
  final String id;
  final String nameAr;
  final String nameEn;
  final double lat;
  final double lon;

  const WeatherCity({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.lat,
    required this.lon,
  });
}

/// Free, keyless live weather service powered by Open-Meteo.
class WeatherService {
  static const List<WeatherCity> cities = [
    WeatherCity(
      id: 'jeddah',
      nameAr: 'جدة',
      nameEn: 'Jeddah',
      lat: 21.4858,
      lon: 39.1925,
    ),
    WeatherCity(
      id: 'riyadh',
      nameAr: 'الرياض',
      nameEn: 'Riyadh',
      lat: 24.7136,
      lon: 46.6753,
    ),
    WeatherCity(
      id: 'dammam',
      nameAr: 'الدمام',
      nameEn: 'Dammam',
      lat: 26.4207,
      lon: 50.0888,
    ),
    WeatherCity(
      id: 'dubai',
      nameAr: 'دبي',
      nameEn: 'Dubai',
      lat: 25.2048,
      lon: 55.2708,
    ),
    WeatherCity(
      id: 'cairo',
      nameAr: 'القاهرة',
      nameEn: 'Cairo',
      lat: 30.0444,
      lon: 31.2357,
    ),
    WeatherCity(
      id: 'london',
      nameAr: 'لندن',
      nameEn: 'London',
      lat: 51.5072,
      lon: -0.1276,
    ),
    WeatherCity(
      id: 'paris',
      nameAr: 'باريس',
      nameEn: 'Paris',
      lat: 48.8566,
      lon: 2.3522,
    ),
    WeatherCity(
      id: 'new_york',
      nameAr: 'نيويورك',
      nameEn: 'New York',
      lat: 40.7128,
      lon: -74.0060,
    ),
  ];

  static Future<LiveWeatherData?> fetchCurrentWeather(WeatherCity city) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      final uri = Uri.parse(
        'https://api.open-meteo.com/v1/forecast'
        '?latitude=${city.lat}&longitude=${city.lon}'
        '&current=temperature_2m,relative_humidity_2m',
      );
      final request = await client.getUrl(uri);
      final response = await request.close();
      if (response.statusCode != 200) return null;

      final body = await response.transform(utf8.decoder).join();
      final jsonMap = jsonDecode(body) as Map<String, dynamic>;
      final current = jsonMap['current'] as Map<String, dynamic>?;
      if (current == null) return null;

      final temp = (current['temperature_2m'] as num?)?.round();
      final humidity = (current['relative_humidity_2m'] as num?)?.round();
      if (temp == null || humidity == null) return null;

      return LiveWeatherData(
        temperatureC: temp,
        humidityPct: humidity,
        cityNameAr: city.nameAr,
        cityNameEn: city.nameEn,
      );
    } catch (_) {
      return null;
    } finally {
      client.close(force: true);
    }
  }
}
