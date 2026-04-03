class Weather {
  Weather({
    required this.condition,
    required this.description,
    required this.icon,
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.pressure,
    required this.windSpeed,
  });

  final String condition;
  final String description;
  final String icon;
  final double temperature;
  final double feelsLike;
  final int humidity;
  final int pressure;
  final double windSpeed;

  Weather.fromJson(Map<String, dynamic> json)
      : this(
          condition: json['weather'][0]['main'] as String,
          description: json['weather'][0]['description'] as String,
          icon: json['weather'][0]['icon'] as String,
          temperature: json['main']['temp'] as double,
          feelsLike: json['main']['feels_like'] as double,
          humidity: json['main']['humidity'] as int,
          pressure: json['main']['pressure'] as int,
          windSpeed: (json['wind']['speed'] as num).toDouble(),
        );
}
