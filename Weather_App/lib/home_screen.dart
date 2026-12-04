
import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'weather_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController cityController = TextEditingController();

  Map<String, dynamic>? weather;
  List<Map<String, dynamic>> savedCities = [];

  bool isLoading = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadSavedCities();
  }

  Future<void> searchWeather() async {
    final city = cityController.text.trim();

    if (city.isEmpty) {
      setState(() => errorMessage = 'Please enter a city name');
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await WeatherService().getWeather(city);

      if (!mounted) return;

      setState(() {
        weather = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> saveWeather() async {
    if (weather == null) return;

    await DatabaseHelper.instance.saveWeather(weather!);
    await loadSavedCities();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Weather saved successfully!'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> loadSavedCities() async {
    final data = await DatabaseHelper.instance.getSavedWeather();

    if (!mounted) return;

    setState(() {
      savedCities = data;
    });
  }

  Future<void> deleteCity(int id) async {
    await DatabaseHelper.instance.deleteWeather(id);
    await loadSavedCities();
  }

  IconData getWeatherIcon(String condition) {
    final value = condition.toLowerCase();

    if (value.contains('cloud')) return Icons.cloud;
    if (value.contains('rain')) return Icons.cloudy_snowing;
    if (value.contains('storm')) return Icons.thunderstorm;
    if (value.contains('snow')) return Icons.ac_unit;
    if (value.contains('clear')) return Icons.wb_sunny;
    if (value.contains('mist') ||
        value.contains('fog') ||
        value.contains('haze')) {
      return Icons.foggy;
    }

    return Icons.cloud_queue;
  }

  Widget detailCard(
    IconData icon,
    String title,
    String value,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: 18,
          horizontal: 8,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.blue.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFF2589D8), size: 27),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              value,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Color(0xFF172B4D),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F7FC),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // HEADER
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(22, 25, 22, 35),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF1679D3),
                      Color(0xFF55B5F5),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(35),
                    bottomRight: Radius.circular(35),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.cloud,
                          color: Colors.white,
                          size: 30,
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'SKYCAST',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                          ),
                        ),
                        const Spacer(),
                        const Icon(
                          Icons.wb_sunny_outlined,
                          color: Colors.white,
                          size: 25,
                        ),
                      ],
                    ),

                    const SizedBox(height: 28),

                    const Text(
                      'Weather Forecast',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 27,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 7),

                    const Text(
                      'Find the weather conditions of any city',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),

                    const SizedBox(height: 25),

                    // SEARCH BAR
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 15,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            color: Color(0xFF2589D8),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: cityController,
                              textInputAction: TextInputAction.search,
                              onSubmitted: (_) => searchWeather(),
                              decoration: const InputDecoration(
                                hintText: 'Search city...',
                                border: InputBorder.none,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: isLoading ? null : searchWeather,
                            icon: const Icon(
                              Icons.search,
                              color: Color(0xFF2589D8),
                              size: 28,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    const Text(
                      'Current Weather',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF172B4D),
                      ),
                    ),

                    const SizedBox(height: 15),

                    if (isLoading)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(30),
                          child: CircularProgressIndicator(),
                        ),
                      ),

                    if (errorMessage != null)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          errorMessage!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),

                    if (weather == null && !isLoading &&
                        errorMessage == null)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(25),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: const Column(
                          children: [
                            Icon(
                              Icons.cloud_queue,
                              color: Color(0xFF55B5F5),
                              size: 65,
                            ),
                            SizedBox(height: 12),
                            Text(
                              'Search a city to see its weather',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.blueGrey,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),

                    if (weather != null) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(23),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFF2589D8),
                              Color(0xFF63B8F5),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(25),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.blue.withOpacity(0.2),
                              blurRadius: 15,
                              offset: const Offset(0, 7),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.location_on,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  weather!['city'],
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 23,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 15),

                            Icon(
                              getWeatherIcon(
                                weather!['condition'],
                              ),
                              color: Colors.white,
                              size: 85,
                            ),

                            const SizedBox(height: 8),

                            Text(
                              '${weather!['temperature'].round()}°C',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 53,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            Text(
                              weather!['condition'],
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                              ),
                            ),

                            const SizedBox(height: 22),

                            Row(
                              children: [
                                detailCard(
                                  Icons.water_drop_outlined,
                                  'Humidity',
                                  '${weather!['humidity']}%',
                                ),
                                const SizedBox(width: 12),
                                detailCard(
                                  Icons.air,
                                  'Wind Speed',
                                  '${weather!['wind']} m/s',
                                ),
                              ],
                            ),

                            const SizedBox(height: 20),

                            SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: ElevatedButton.icon(
                                onPressed: saveWeather,
                                icon: const Icon(Icons.bookmark_add),
                                label: const Text('Save Weather'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor:
                                      const Color(0xFF1679D3),
                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(14),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 28),

                    // SAVED CITIES
                    Row(
                      children: [
                        const Icon(
                          Icons.bookmarks_outlined,
                          color: Color(0xFF2589D8),
                          size: 25,
                        ),
                        const SizedBox(width: 9),
                        const Text(
                          'Saved Cities',
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF172B4D),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${savedCities.length} saved',
                          style: const TextStyle(
                            color: Colors.blueGrey,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 15),

                    if (savedCities.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: const Text(
                          'No saved cities yet. Save a weather report to see it here.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.blueGrey,
                          ),
                        ),
                      ),

                    ...savedCities.map((city) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(17),
                        ),
                        child: ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: Color(0xFFE5F3FF),
                            child: Icon(
                              Icons.cloud_outlined,
                              color: Color(0xFF2589D8),
                            ),
                          ),
                          title: Text(
                            city['city'],
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            '${city['temperature']}°C  •  ${city['condition']}',
                          ),
                          trailing: IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.red,
                            ),
                            onPressed: () => deleteCity(city['id']),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
