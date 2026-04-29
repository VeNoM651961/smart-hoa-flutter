import 'package:cloud_firestore/cloud_firestore.dart';

class CommentModel {
  final String id;
  final String requestId;
  final String text;
  final String userId;
  final String userName;
  final DateTime createdAt;

  CommentModel({
    required this.id,
    required this.requestId,
    required this.text,
    required this.userId,
    required this.userName,
    required this.createdAt,
  });

  factory CommentModel.fromMap(Map<String, dynamic> data, String documentId) {
    return CommentModel(
      id: documentId,
      requestId: data['requestId'] ?? '',
      text: data['text'] ?? '',
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? 'Пользователь',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'requestId': requestId,
      'text': text,
      'userId': userId,
      'userName': userName,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
