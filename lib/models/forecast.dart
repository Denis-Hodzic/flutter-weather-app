class Forecast {
  Forecast({
    required this.dateTime,
    required this.condition,
    required this.description,
    required this.icon,
    required this.temperature,
    required this.humidity,
  });

  final DateTime dateTime;
  final String condition;
  final String description;
  final String icon;
  final double temperature;
  final int humidity;

  Forecast.fromJson(Map<String, dynamic> json)
      : this(
          dateTime: DateTime.parse(json['dt_txt'] as String),
          condition: json['weather'][0]['main'] as String,
          description: json['weather'][0]['description'] as String,
          icon: json['weather'][0]['icon'] as String,
          temperature: json['main']['temp'] as double,
          humidity: json['main']['humidity'] as int,
        );
}
