import 'package:flutter/material.dart';
import '../constants.dart';
import '../services/weather_service.dart';

class WeatherScoutScreen extends StatefulWidget {
  const WeatherScoutScreen({super.key});

  @override
  State<WeatherScoutScreen> createState() => _WeatherScoutScreenState();
}

class _WeatherScoutScreenState extends State<WeatherScoutScreen> {
  final WeatherService _weatherService = WeatherService();
  final TextEditingController _cityController = TextEditingController();

  bool _isLoading = false;
  String _cityName = 'Baghdad';
  double? _temp;
  double? _windSpeed;
  int? _condition;
  bool _isNight = false;
  String _tip = '';

  @override
  void initState() {
    super.initState();
    _fetchByCity('Baghdad');
  }

  void _updateUI(dynamic data) {
    if (data == null) {
      setState(() {
        _isLoading = false;
        _tip = 'تعذر جلب الطقس، تأكد من اسم المدينة أو الإنترنت أو مفتاح الـ API.';
      });
      return;
    }

    final condition = data['weather'][0]['id'] as int;
    final wind = (data['wind']['speed'] as num).toDouble();
    final iconCode = data['weather'][0]['icon'] as String;
    final isNight = iconCode.endsWith('n');

    setState(() {
      _cityName = data['name'] ?? _cityName;
      _temp = (data['main']['temp'] as num).toDouble();
      _windSpeed = wind;
      _condition = condition;
      _isNight = isNight;
      _tip = _weatherService.getPhotographerTip(condition, wind, isNight: isNight);
      _isLoading = false;
    });
  }

  Future<void> _fetchByCity(String city) async {
    if (city.trim().isEmpty) return;
    setState(() => _isLoading = true);
    final data = await _weatherService.getWeatherByCity(city.trim());
    _updateUI(data);
  }

  Future<void> _fetchByGPS() async {
    setState(() => _isLoading = true);
    final data = await _weatherService.getWeatherByLocation();
    _updateUI(data);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('استكشاف الطقس والمواقع'),
        actions: [
          IconButton(
            tooltip: 'موقعي الحالي',
            icon: const Icon(Icons.my_location, color: kPrimaryColor),
            onPressed: _fetchByGPS,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _cityController,
                    textAlign: TextAlign.right,
                    decoration: InputDecoration(
                      hintText: 'ابحث عن مدينة (مثال: Baghdad)',
                      prefixIcon: const Icon(Icons.search, color: kPrimaryColor),
                      filled: true,
                      fillColor: kCardDark,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onSubmitted: _fetchByCity,
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPrimaryColor,
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () => _fetchByCity(_cityController.text),
                  child: const Text('بحث', style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
            const SizedBox(height: 24),
            if (_isLoading)
              const Expanded(child: Center(child: CircularProgressIndicator()))
            else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: kCardDark,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    if (_condition != null)
                      Text(
                        _weatherService.getWeatherIcon(_condition!, isNight: _isNight),
                        style: const TextStyle(fontSize: 64),
                      ),
                    const SizedBox(height: 12),
                    Text(
                      _cityName,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    if (_temp != null)
                      Text(
                        '${_temp!.round()}°C',
                        style: const TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: kAccentColor,
                        ),
                      ),
                    const SizedBox(height: 6),
                    if (_windSpeed != null)
                      Text(
                        'سرعة الرياح: ${_windSpeed!.toStringAsFixed(1)} m/s',
                        style: kSubtitleStyle,
                      ),
                    const Divider(height: 32),
                    Row(
                      children: [
                        const Icon(Icons.camera_alt, color: kPrimaryColor, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _tip,
                            textAlign: TextAlign.right,
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}