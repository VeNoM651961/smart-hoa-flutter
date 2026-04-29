import 'package:cloud_firestore/cloud_firestore.dart';

class RequestLogModel {
  final String id;
  final String requestId;
  final String action; // 'created', 'status_changed', 'comment_added'
  final String description;
  final String userId;
  final String userName;
  final DateTime createdAt;
  final String? oldStatus;
  final String? newStatus;

  RequestLogModel({
    required this.id,
    required this.requestId,
    required this.action,
    required this.description,
    required this.userId,
    required this.userName,
    required this.createdAt,
    this.oldStatus,
    this.newStatus,
  });

  factory RequestLogModel.fromMap(Map<String, dynamic> data, String documentId) {
    return RequestLogModel(
      id: documentId,
      requestId: data['requestId'] ?? '',
      action: data['action'] ?? '',
      description: data['description'] ?? '',
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      oldStatus: data['oldStatus'],
      newStatus: data['newStatus'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'requestId': requestId,
      'action': action,
      'description': description,
      'userId': userId,
      'userName': userName,
      'createdAt': Timestamp.fromDate(createdAt),
      if (oldStatus != null) 'oldStatus': oldStatus,
      if (newStatus != null) 'newStatus': newStatus,
    };
  }
}
