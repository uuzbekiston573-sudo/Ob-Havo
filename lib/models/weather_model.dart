
class WeatherModel {
  final String cityName;
  final String country;
  final double temp;
  final double feelsLike;
  final double tempMin;
  final double tempMax;
  final int humidity;
  final int pressure;
  final double windSpeed;
  final int windDeg;
  final String description;
  final String icon;
  final int weatherId;
  final int visibility;
  final int clouds;
  final DateTime sunrise;
  final DateTime sunset;
  final double lat;
  final double lon;
  final int timezoneOffset;

  WeatherModel({
    required this.cityName,
    required this.country,
    required this.temp,
    required this.feelsLike,
    required this.tempMin,
    required this.tempMax,
    required this.humidity,
    required this.pressure,
    required this.windSpeed,
    required this.windDeg,
    required this.description,
    required this.icon,
    required this.weatherId,
    required this.visibility,
    required this.clouds,
    required this.sunrise,
    required this.sunset,
    required this.lat,
    required this.lon,
    required this.timezoneOffset,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    final tzOffset = (json['timezone'] != null)
        ? (json['timezone'] as num).toInt()
        : 0;

    return WeatherModel(
      cityName: json['name'] ?? '',
      country: json['sys']?['country'] ?? '',
      temp: (json['main']['temp'] as num).toDouble(),
      feelsLike: (json['main']['feels_like'] as num).toDouble(),
      tempMin: (json['main']['temp_min'] as num).toDouble(),
      tempMax: (json['main']['temp_max'] as num).toDouble(),
      humidity: json['main']['humidity'] as int,
      pressure: json['main']['pressure'] as int,

      // OpenWeatherMap m/s qiymatini km/soatga aylantirish
      windSpeed: (json['wind']['speed'] as num).toDouble() * 3.6,

      windDeg: json['wind']?['deg'] ?? 0,
      description: json['weather'][0]['description'] ?? '',
      icon: json['weather'][0]['icon'] ?? '01d',
      weatherId: json['weather'][0]['id'] ?? 800,
      visibility: json['visibility'] ?? 10000,
      clouds: json['clouds']?['all'] ?? 0,
      sunrise: DateTime.fromMillisecondsSinceEpoch(
        (json['sys']['sunrise'] as int) * 1000,
        isUtc: true,
      ),
      sunset: DateTime.fromMillisecondsSinceEpoch(
        (json['sys']['sunset'] as int) * 1000,
        isUtc: true,
      ),
      lat: (json['coord']['lat'] as num).toDouble(),
      lon: (json['coord']['lon'] as num).toDouble(),
      timezoneOffset: tzOffset,
    );
  }

  String get iconUrl =>
      'https://openweathermap.org/img/wn/$icon@4x.png';

  DateTime toLocalTime(DateTime utcTime) {
    return utcTime.add(Duration(seconds: timezoneOffset));
  }

  DateTime get locationNow {
    final nowUtc = DateTime.now().toUtc();
    return nowUtc.add(Duration(seconds: timezoneOffset));
  }

  DateTime get localSunrise => toLocalTime(sunrise);

  DateTime get localSunset => toLocalTime(sunset);

  bool get isDay {
    final now = locationNow;
    final sr = localSunrise;
    final ss = localSunset;
    return now.isAfter(sr) && now.isBefore(ss);
  }

  String get timezoneLabel {
    final hours = timezoneOffset ~/ 3600;
    final minutes = (timezoneOffset.abs() % 3600) ~/ 60;
    final sign = hours >= 0 ? '+' : '';

    if (minutes == 0) return 'UTC$sign$hours';

    return 'UTC$sign$hours:${minutes.toString().padLeft(2, '0')}';
  }
}
