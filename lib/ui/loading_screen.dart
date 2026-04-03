import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/geolocation_service.dart';
import '../services/openweathermap_api.dart';
import 'search_page.dart';
import 'weather_page.dart';

class LoadingScreen extends StatefulWidget {
  const LoadingScreen({super.key});

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen> {
  @override
  void initState() {
    super.initState();
    getLocationData();
  }

  void getLocationData() async {
    final geolocationService = context.read<GeolocationService>();
    final openWeatherMapApi = context.read<OpenWeatherMapApi>();

    final position = await geolocationService.getCurrentPosition();

    if (!mounted) {
      return;
    }

    if (position != null) {
      String locationName = 'Ma position';
      try {
        final cityName = await openWeatherMapApi.reversedGeocode(
          position.latitude,
          position.longitude,
        );
        if (cityName != null) {
          locationName = cityName;
        }
      } catch (_) {
        // Géolocalisation inverse échouée, utiliser le nom par défaut
      }

      if (!mounted) {
        return;
      }

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => WeatherPage(
            locationName: locationName,
            latitude: position.latitude,
            longitude: position.longitude,
          ),
        ),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const SearchPage(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
