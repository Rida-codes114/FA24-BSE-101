
import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {
  static const String apiKey = 'e63098e94527e8178d02691b43b3f848';

  Future<Map<String, dynamic>> getWeather(String city) async {
    final url = Uri.https(
      'api.openweathermap.org',
      '/data/2.5/weather',
      {
        'q': city.trim(),
        'appid': apiKey,
        'units': 'metric',
      },
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      return {
        'city': data['name'],
        'temperature': (data['main']['temp'] as num).toDouble(),
        'condition': data['weather'][0]['main'],
        'humidity': data['main']['humidity'],
        'wind': (data['wind']['speed'] as num).toDouble(),
      };
    }

    if (response.statusCode == 404) {
      throw Exception('City not found. Please enter a valid city name.');
    }

    if (response.statusCode == 401) {
      throw Exception('Invalid API key. Please check your API key.');
    }

    throw Exception(
      'Weather API Error: ${response.statusCode} - ${response.body}',
    );
  }
}
