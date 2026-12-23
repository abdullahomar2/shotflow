import 'package:flutter/material.dart';
import '../constants.dart';
import '../models/shoot_model.dart';
import '../services/booking_service.dart';

class ShootsScreen extends StatelessWidget {
  const ShootsScreen({super.key});

  String _formatDate(DateTime d) {
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$m-$day';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الحجوزات')),
      body: ValueListenableBuilder<List<ShootModel>>(
        valueListenable: shootsNotifier,
        builder: (context, shoots, _) {
          final bookedDates = shoots.map((s) => s.date).toSet();

          return Column(
            children: [
              // تقويم يوضح الأيام المتاحة (الأيام المحجوزة غير قابلة للاختيار)
              Card(
                margin: const EdgeInsets.all(16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: CalendarDatePicker(
                  initialDate: DateTime.now(),
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                  selectableDayPredicate: (day) {
                    return !bookedDates.contains(_formatDate(day));
                  },
                  onDateChanged: (selected) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('تاريخ ${_formatDate(selected)} متاح للحجز!')),
                    );
                  },
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Text('التواريخ المحجوزة حالياً:', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: shoots.isEmpty
                    ? const Center(child: Text('لا توجد حجوزات حالياً', style: kSubtitleStyle))
                    : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: shoots.length,
                  itemBuilder: (context, index) {
                    final shoot = shoots[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: ListTile(
                        leading: const Icon(Icons.event_busy, color: Colors.redAccent),
                        title: Text('${shoot.clientName} • ${shoot.date}',
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(
                          '${shoot.location} • ${shoot.phone}\n${shoot.package} (${shoot.price})',
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                          onPressed: () => removeShootBooking(shoot.id),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}