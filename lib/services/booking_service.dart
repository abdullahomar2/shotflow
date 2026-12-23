import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/shoot_model.dart';

final ValueNotifier<List<ShootModel>> shootsNotifier = ValueNotifier([]);
final _shootsCollection = FirebaseFirestore.instance.collection('shoots');

void listenToShoots() {
  _shootsCollection.snapshots().listen((snapshot) {
    final loadedShoots = snapshot.docs.map((doc) {
      final data = doc.data();
      return ShootModel(
        id: doc.id,
        clientName: data['clientName'] ?? 'عميل',
        phone: data['phone'] ?? '',
        shootType: data['shootType'] ?? '',
        location: data['location'] ?? '',
        date: data['date'] ?? '',
        package: data['package'] ?? 'غير محددة',
        price: data['price'] ?? '0 د.ع',
      );
    }).toList();
    shootsNotifier.value = loadedShoots;
  });
}

bool isDateBooked(String date) {
  return shootsNotifier.value.any((s) => s.date == date);
}

Future<void> addShootBooking(ShootModel shoot) async {
  await _shootsCollection.doc(shoot.id).set({
    'clientName': shoot.clientName,
    'phone': shoot.phone,
    'shootType': shoot.shootType,
    'location': shoot.location,
    'date': shoot.date,
    'package': shoot.package,
    'price': shoot.price,
  });
}

Future<void> removeShootBooking(String id) async {
  await _shootsCollection.doc(id).delete();
}