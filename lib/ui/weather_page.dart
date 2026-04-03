import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/weather.dart';
import '../models/forecast.dart';
import '../services/openweathermap_api.dart';
import 'search_page.dart';

class WeatherPage extends StatefulWidget {
  const WeatherPage({
    required this.locationName,
    required this.latitude,
    required this.longitude,
    super.key,
  });

  final String locationName;
  final double latitude;
  final double longitude;

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  final _horizontalScrollController = ScrollController();

  @override
  void dispose() {
    _horizontalScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final openWeatherMapApi = context.read<OpenWeatherMapApi>();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.locationName),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (BuildContext context) => const SearchPage(),
                ),
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<Weather>(
        future:
            openWeatherMapApi.getWeather(widget.latitude, widget.longitude),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Une erreur est survenue.\n${snapshot.error}',
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: Text('Impossible de récupérer les données météo.'),
            );
          }

          final weather = snapshot.data!;

          return SingleChildScrollView(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Image.network(
                      openWeatherMapApi.getIconUrl(weather.icon),
                      width: 150,
                      height: 150,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      '${weather.temperature.toStringAsFixed(1)}°C',
                      style: const TextStyle(
                          fontSize: 48, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Ressenti: ${weather.feelsLike.toStringAsFixed(1)}°C',
                      style:
                          const TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      weather.condition,
                      style: const TextStyle(
                          fontSize: 28, fontWeight: FontWeight.w600),
                    ),
                    Text(
                      weather.description,
                      style: const TextStyle(fontSize: 18),
                    ),
                    const SizedBox(height: 40),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey[800],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildWeatherInfo(
                                'Humidité',
                                '${weather.humidity}%',
                                Icons.opacity,
                              ),
                              _buildWeatherInfo(
                                'Pression',
                                '${weather.pressure} hPa',
                                Icons.compress,
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          _buildWeatherInfo(
                            'Vent',
                            '${weather.windSpeed.toStringAsFixed(1)} m/s',
                            Icons.air,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),
                    const Text(
                      'Prévisions 5 jours',
                      style:
                          TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 16),
                    FutureBuilder<List<Forecast>>(
                      future: openWeatherMapApi.getForecast(
                          widget.latitude, widget.longitude),
                      builder: (context, forecastSnapshot) {
                        if (forecastSnapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const CircularProgressIndicator();
                        }

                        if (forecastSnapshot.hasError) {
                          return Text(
                              'Erreur: ${forecastSnapshot.error}');
                        }

                        if (!forecastSnapshot.hasData ||
                            forecastSnapshot.data!.isEmpty) {
                          return const Text(
                              'Aucune prévision disponible.');
                        }

                        final forecasts = forecastSnapshot.data!;
                        // Group forecasts by day and take the first one of each day
                        final Map<String, Forecast> dailyForecasts = {};
                        for (final forecast in forecasts) {
                          final dateKey =
                              DateFormat('yyyy-MM-dd').format(forecast.dateTime);
                          if (!dailyForecasts.containsKey(dateKey)) {
                            dailyForecasts[dateKey] = forecast;
                          }
                        }

                        final sortedForecasts = dailyForecasts.values.toList()
                          ..sort((a, b) =>
                              a.dateTime.compareTo(b.dateTime));

                        return CustomScrollbarWithSingleChildScrollView(
                          controller: _horizontalScrollController,
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: sortedForecasts
                                .take(5)
                                .map(
                                  (forecast) => _buildForecastCard(
                                    forecast,
                                    openWeatherMapApi,
                                  ),
                                )
                                .toList(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildWeatherInfo(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 32),
        const SizedBox(height: 8),
        Text(label,
            style: const TextStyle(fontSize: 14, color: Colors.grey)),
        Text(value,
            style: const TextStyle(
                fontSize: 18, fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _buildForecastCard(Forecast forecast, OpenWeatherMapApi api) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[800],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            DateFormat.MMMMEEEEd('fr_FR').format(forecast.dateTime),
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Image.network(
            api.getIconUrl(forecast.icon),
            width: 80,
            height: 80,
          ),
          const SizedBox(height: 8),
          Text(
            '${forecast.temperature.toStringAsFixed(1)}°C',
            style:
                const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            forecast.condition,
            style: const TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class CustomScrollbarWithSingleChildScrollView extends StatelessWidget {
  const CustomScrollbarWithSingleChildScrollView({
    required this.controller,
    required this.child,
    required this.scrollDirection,
    super.key,
  });

  final ScrollController controller;
  final Widget child;
  final Axis scrollDirection;

  @override
  Widget build(BuildContext context) {
    return ScrollConfiguration(
      behavior: const CustomScrollBehavior(),
      child: Scrollbar(
        controller: controller,
        child: SingleChildScrollView(
          controller: controller,
          scrollDirection: scrollDirection,
          child: child,
        ),
      ),
    );
  }
}

class CustomScrollBehavior extends MaterialScrollBehavior {
  const CustomScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.stylus,
        PointerDeviceKind.unknown,
      };
}
