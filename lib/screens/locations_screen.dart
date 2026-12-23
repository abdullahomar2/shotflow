import 'package:flutter/material.dart';
import '../constants.dart';
import '../models/location_model.dart';
import '../models/shoot_model.dart';
import '../services/booking_service.dart';
import '../services/weather_service.dart';

const _packages = [
  {'name': 'باقة بورتريه سريعة (ساعة)', 'price': '75,000 د.ع'},
  {'name': 'باقة جلسة كاملة (ساعتين)', 'price': '125,000 د.ع'},
  {'name': 'باقة ريلز + صور', 'price': '200,000 د.ع'},
];

class LocationsScreen extends StatelessWidget {
  const LocationsScreen({super.key});

  void _showBookingForm(
      BuildContext context,
      String locationName,
      String vibe, {
        double lat = 33.3152,
        double lon = 44.3661,
      }) {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final customLocCtrl = TextEditingController(text: locationName);
    DateTime? selectedDate;
    Map<String, String> selectedPackage = _packages.first;
    String? weatherText;
    bool loadingWeather = false;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setState) {
            String formatDate(DateTime d) =>
                '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

            return AlertDialog(
              title: const Text('تأكيد حجز الجلسة'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(labelText: 'الاسم الكامل'),
                    ),
                    TextField(
                      controller: phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(labelText: 'رقم الهاتف'),
                    ),
                    TextField(
                      controller: customLocCtrl,
                      decoration: const InputDecoration(labelText: 'المكان'),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'اختر الباقة:',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonFormField(
                      initialValue: selectedPackage,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      ),
                      items: _packages.map((pkg) {
                        return DropdownMenuItem(
                          value: pkg,
                          child: Text(
                            '${pkg['name']} - ${pkg['price']}',
                            style: const TextStyle(fontSize: 13),
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => selectedPackage = val);
                        }
                      },
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.calendar_today),
                        label: Text(
                          selectedDate == null ? 'اختر التاريخ' : formatDate(selectedDate!),
                        ),
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: ctx,
                            initialDate: DateTime.now(),
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now().add(const Duration(days: 365)),
                            selectableDayPredicate: (day) => !isDateBooked(formatDate(day)),
                          );
                          if (picked != null) {
                            setState(() {
                              selectedDate = picked;
                              loadingWeather = true;
                              weatherText = null;
                            });
                            final forecast = await WeatherService().getForecastForDate(lat, lon, picked);
                            setState(() {
                              loadingWeather = false;
                              if (forecast != null) {
                                final temp = (forecast['main']['temp'] as num).round();
                                final wind = (forecast['wind']['speed'] as num).toStringAsFixed(1);
                                final cond = forecast['weather'][0]['id'] as int;
                                final isNight = (forecast['weather'][0]['icon'] as String).endsWith('n');
                                final icon = WeatherService().getWeatherIcon(cond, isNight: isNight);
                                weatherText = '$icon درجة الحرارة المتوقعة: $temp°C | رياح $wind m/s';
                              } else {
                                weatherText = 'التوقعات متوفرة فقط للأيام الـ 5 القادمة ';
                              }
                            });
                          }
                        },
                      ),
                    ),
                    if (loadingWeather)
                      const Padding(
                        padding: EdgeInsets.only(top: 10),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (weatherText != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Text(
                          weatherText!,
                          style: const TextStyle(fontSize: 13, color: kAccentColor),
                        ),
                      ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('إلغاء'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: kPrimaryColor),
                  onPressed: () async {
                    if (nameCtrl.text.trim().isEmpty ||
                        phoneCtrl.text.trim().isEmpty ||
                        customLocCtrl.text.trim().isEmpty ||
                        selectedDate == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('يرجى ملء جميع الحقول واختيار التاريخ')),
                      );
                      return;
                    }
                    final dateStr = formatDate(selectedDate!);
                    if (isDateBooked(dateStr)) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('هذا التاريخ محجوز مسبقاً، اختر يوماً آخر')),
                      );
                      return;
                    }
                    await addShootBooking(
                      ShootModel(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        clientName: nameCtrl.text.trim(),
                        phone: phoneCtrl.text.trim(),
                        shootType: vibe,
                        location: customLocCtrl.text.trim(),
                        date: dateStr,
                        package: selectedPackage['name']!,
                        price: selectedPackage['price']!,
                      ),
                    );
                    if (ctx.mounted) Navigator.pop(ctx);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'تم حجز "${customLocCtrl.text.trim()}" بتاريخ $dateStr (${selectedPackage['price']})',
                          ),
                        ),
                      );
                    }
                  },
                  child: const Text('تأكيد الحجز', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showLocationDetails(BuildContext context, LocationModel location) {
    final weatherService = WeatherService();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: kCardDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: FutureBuilder(
            future: weatherService.getWeatherByCoordinates(location.lat, location.lon),
            builder: (context, snapshot) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(location.name, style: kTitleStyle),
                  const SizedBox(height: 4),
                  Text('${location.area} • ${location.vibe}', style: kSubtitleStyle),
                  const SizedBox(height: 12),
                  Text(location.description, style: const TextStyle(fontSize: 15)),
                  const Divider(height: 28),
                  if (snapshot.connectionState == ConnectionState.waiting)
                    const Center(child: CircularProgressIndicator())
                  else if (snapshot.hasData && snapshot.data != null)
                    Builder(
                      builder: (_) {
                        final data = snapshot.data as Map;
                        final temp = (data['main']['temp'] as num).toDouble();
                        final wind = (data['wind']['speed'] as num).toDouble();
                        final condition = data['weather'][0]['id'] as int;
                        final isNight = (data['weather'][0]['icon'] as String).endsWith('n');
                        final tip = weatherService.getPhotographerTip(condition, wind, isNight: isNight);

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  weatherService.getWeatherIcon(condition, isNight: isNight),
                                  style: const TextStyle(fontSize: 36),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  '${temp.round()}°C  |  رياح ${wind.toStringAsFixed(1)} m/s',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: kAccentColor,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text('نصيحة التصوير: $tip', style: const TextStyle(fontSize: 14)),
                          ],
                        );
                      },
                    )
                  else
                    const Text(
                      'تعذر جلب الطقس حالياً.',
                      style: TextStyle(color: Colors.amber),
                    ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kPrimaryColor,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        _showBookingForm(
                          context,
                          location.name,
                          location.vibe,
                          lat: location.lat,
                          lon: location.lon,
                        );
                      },
                      icon: const Icon(Icons.event_available, color: Colors.white),
                      label: const Text(
                        'احجز بهذا المكان',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('مواقع التصوير في بغداد'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: TextButton.icon(
              onPressed: () => _showBookingForm(context, '', 'مكان خاص'),
              icon: const Icon(Icons.add_location_alt, size: 20, color: kPrimaryColor),
              label: const Text(
                'حجز مكان خاص',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: kPrimaryColor),
              ),
            ),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: baghdadLocations.length,
        itemBuilder: (context, index) {
          final location = baghdadLocations[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: CircleAvatar(
                backgroundColor: kPrimaryColor.withValues(alpha: 0.2),
                child: const Icon(Icons.location_on, color: kPrimaryColor),
              ),
              title: Text(
                location.name,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text('${location.area} • ${location.vibe}\n${location.description}'),
              ),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => _showLocationDetails(context, location),
            ),
          );
        },
      ),
    );
  }
}