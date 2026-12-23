class ShootModel {
  final String id;
  final String clientName;
  final String phone;
  final String shootType;
  final String location;
  final String date; // بصيغة YYYY-MM-DD
  final String package;
  final String price;

  ShootModel({
    required this.id,
    required this.clientName,
    required this.phone,
    required this.shootType,
    required this.location,
    required this.date,
    required this.package,
    required this.price,
  });
}