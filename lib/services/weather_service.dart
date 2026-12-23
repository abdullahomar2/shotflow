import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

class WeatherService {
  // ضع مفتاحك الحقيقي من OpenWeatherMap هنا
  final String _apiKey = 'c4d73713951ad89a7430b4bcdea0cfb1';

  // جلب الطقس حسب موقع المصور الحالي (GPS)
  Future getWeatherByLocation() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return null;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final url = Uri.parse(
        'https://api.openweathermap.org/data/2.5/weather?lat=${position.latitude}&lon=${position.longitude}&appid=$_apiKey&units=metric',
      );
      final response = await http.get(url);

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
    } catch (e) {
      print('Weather Location Error: $e');
    }
    return null;
  }

  // جلب الطقس حسب اسم المدينة (مثل Baghdad)
  Future getWeatherByCity(String city) async {
    try {
      final url = Uri.parse(
        'https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$_apiKey&units=metric',
      );
      final response = await http.get(url);

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
    } catch (e) {
      print('Weather City Error: $e');
    }
    return null;
  }

  // جلب الطقس الحالي حسب الإحداثيات
  Future getWeatherByCoordinates(double lat, double lon) async {
    try {
      final url = Uri.parse(
        'https://api.openweathermap.org/data/2.5/weather?lat=$lat&lon=$lon&appid=$_apiKey&units=metric',
      );
      final response = await http.get(url);

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
    } catch (e) {
      print('Weather Coordinates Error: $e');
    }
    return null;
  }

  // جلب توقعات الطقس ليوم محدد (متوفر لـ 5 أيام قادمة)
  Future getForecastForDate(double lat, double lon, DateTime targetDate) async {
    try {
      final url = Uri.parse(
        'https://api.openweathermap.org/data/2.5/forecast?lat=$lat&lon=$lon&appid=$_apiKey&units=metric',
      );
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List list = data['list'];
        final targetStr =
            '${targetDate.year}-${targetDate.month.toString().padLeft(2, '0')}-${targetDate.day.toString().padLeft(2, '0')}';

        dynamic match;
        for (final item in list) {
          final dtTxt = item['dt_txt'] as String;
          if (dtTxt.startsWith(targetStr)) {
            match = item;
            if (dtTxt.contains('12:00:00')) break;
          }
        }
        return match;
      }
    } catch (e) {
      print('Forecast Error: $e');
    }
    return null;
  }

  // أيقونة مناسبة لحالة الطقس (تميز بين الليل والنهار)
  String getWeatherIcon(int condition, {bool isNight = false}) {
    if (condition < 300) return '🌩';
    if (condition < 400) return '🌧';
    if (condition < 600) return '☔️';
    if (condition < 700) return '☃️';
    if (condition < 800) return '🌫';
    if (condition == 800) return isNight ? '🌙' : '☀️';
    if (condition <= 804) return '☁️';
    return isNight ? '🌙' : '🌤';
  }

  // نصيحة ذكية مخصصة للمصورين حسب الجو والرياح والوقت
  String getPhotographerTip(int condition, double windSpeed, {bool isNight = false}) {
    if (condition < 600) {
      return 'الجو ممطر: يُنصح بتأجيل التصوير الخارجي أو حماية الكاميرا بـ Rain Cover.';
    } else if (windSpeed > 8.0) {
      return 'رياح قوية (${windSpeed.toStringAsFixed(1)} m/s): ثبّت الـ Tripod والإضاءة جيداً.';
    } else if (condition == 800) {
      return isNight
          ? 'سماء صافية ليلاً: وقت ممتاز للتصوير الليلي (Night Photography) مع فتحة عدسة واسعة أو Tripod.'
          : 'سماء صافية: تجنب شمس الظهيرة، واستغل الـ Golden Hour قبل الغروب بساعة لإضاءة دافئة.';
    } else if (condition <= 804) {
      return isNight
          ? 'الجو غائم ليلاً: استغل إضاءة الشوارع والمحلات كإضاءة محيطية (Ambient Light).'
          : 'الجو غائم: إضاءة طبيعية ناعمة (Softbox طبيعي) ممتازة جداً للبورتريه والـ Reels!';
    }
    return 'تحقق من اتجاه الإضاءة قبل تثبيت زاوية التصوير.';
  }
}