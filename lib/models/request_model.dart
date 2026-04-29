import 'package:cloud_firestore/cloud_firestore.dart';

class RequestModel {
  final String id;
  final String title;
  final String description;
  final String status; // 'new', 'in_progress', 'done'
  final DateTime createdAt;
  final String residentId;
  final String residentName;
  final String apartmentNumber;
  final String? imageUrl;
  final String? houseId;
  final double? mapX;
  final double? mapY;

  RequestModel({
    required this.id,
    required this.title,
    required this.description,
    this.status = 'new',
    required this.createdAt,
    required this.residentId,
    required this.residentName,
    required this.apartmentNumber,
    this.imageUrl,
    this.houseId,
    this.mapX,
    this.mapY,
  });

  factory RequestModel.fromMap(Map<String, dynamic> data, String documentId) {
    return RequestModel(
      id: documentId,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      status: data['status'] ?? 'new',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      residentId: data['residentId'] ?? '',
      residentName: data['residentName'] ?? '',
      apartmentNumber: data['apartmentNumber'] ?? '',
      imageUrl: data['imageUrl'],
      houseId: data['houseId'],
      mapX: (data['mapX'] as num?)?.toDouble(),
      mapY: (data['mapY'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      'residentId': residentId,
      'residentName': residentName,
      'apartmentNumber': apartmentNumber,
      if (imageUrl != null) 'imageUrl': imageUrl,
      if (houseId != null) 'houseId': houseId,
      if (mapX != null) 'mapX': mapX,
      if (mapY != null) 'mapY': mapY,
    };
  }
}
