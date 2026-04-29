import 'package:cloud_firestore/cloud_firestore.dart';

class HouseModel {
  final String id;
  final String address;
  final String name; // Краткое название (например, "Дом на Абая 10")
  final DateTime createdAt;

  HouseModel({
    required this.id,
    required this.address,
    required this.name,
    required this.createdAt,
  });

  factory HouseModel.fromMap(Map<String, dynamic> data, String documentId) {
    return HouseModel(
      id: documentId,
      address: data['address'] ?? '',
      name: data['name'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'address': address,
      'name': name,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
