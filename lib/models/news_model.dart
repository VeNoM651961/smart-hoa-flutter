import 'package:cloud_firestore/cloud_firestore.dart';

class NewsModel {
  final String id;
  final String title;
  final String content;
  final DateTime createdAt;
  final String authorId;
  final String authorName;
  final String? houseId;

  NewsModel({
    required this.id,
    required this.title,
    required this.content,
    required this.createdAt,
    required this.authorId,
    required this.authorName,
    this.houseId,
  });

  factory NewsModel.fromMap(Map<String, dynamic> data, String documentId) {
    return NewsModel(
      id: documentId,
      title: data['title'] ?? '',
      content: data['content'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      authorId: data['authorId'] ?? '',
      authorName: data['authorName'] ?? 'Аноним',
      houseId: data['houseId'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'content': content,
      'createdAt': Timestamp.fromDate(createdAt),
      'authorId': authorId,
      'authorName': authorName,
      if (houseId != null) 'houseId': houseId,
    };
  }
}
