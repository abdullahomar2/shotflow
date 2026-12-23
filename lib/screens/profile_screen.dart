import 'package:flutter/material.dart';
import '../constants.dart';
import '../main.dart'; // حتى نكدر نتحكم بالـ themeNotifier

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('البروفايل والإعدادات')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // صورة واسم المصور
            const CircleAvatar(
              radius: 45,
              backgroundColor: kPrimaryColor,
              child: Icon(Icons.camera_alt, size: 42, color: Colors.white),
            ),
            const SizedBox(height: 14),
            const Text('ShotFlow Studio', style: kTitleStyle),
            const SizedBox(height: 4),
            const Text('بغداد، العراق', style: kSubtitleStyle),
            const SizedBox(height: 30),

            // زر تبديل الوضع الليلي والنهاري (Dark / Light Mode)
            ValueListenableBuilder<ThemeMode>(
              valueListenable: themeNotifier,
              builder: (context, currentMode, _) {
                final isDark = currentMode == ThemeMode.dark;
                return Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: SwitchListTile(
                    secondary: Icon(
                      isDark ? Icons.dark_mode : Icons.light_mode,
                      color: kPrimaryColor,
                    ),
                    title: const Text('الوضع الليلي (Dark Mode)'),
                    subtitle: Text(isDark ? 'مفعّل' : 'غير مفعّل'),
                    value: isDark,
                    onChanged: (val) {
                      themeNotifier.value =
                      val ? ThemeMode.dark : ThemeMode.light;
                    },
                  ),
                );
              },
            ),
            const SizedBox(height: 12),

            // كرت معلومات التطبيق
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: const ListTile(
                leading: Icon(Icons.info_outline, color: kPrimaryColor),
                title: Text('عن تطبيق ShotFlow'),
                subtitle: Text('حجز جلسات التصوير واستكشاف أجواء بغداد'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
