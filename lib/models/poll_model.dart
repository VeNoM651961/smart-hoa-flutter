import 'package:cloud_firestore/cloud_firestore.dart';

class PollModel {
  final String id;
  final String title;
  final String description;
  final DateTime createdAt;
  final List<String> options; // варианты ответа
  final Map<String, int> results; // option: count
  final List<String> votedUsers; // список id проголосовавших
  final String? houseId;

  PollModel({
    required this.id,
    required this.title,
    required this.description,
    required this.createdAt,
    required this.options,
    required this.results,
    required this.votedUsers,
    this.houseId,
  });

  factory PollModel.fromMap(Map<String, dynamic> data, String documentId) {
    return PollModel(
      id: documentId,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      options: List<String>.from(data['options'] ?? []),
      results: Map<String, int>.from(data['results'] ?? {}),
      votedUsers: List<String>.from(data['votedUsers'] ?? []),
      houseId: data['houseId'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'createdAt': Timestamp.fromDate(createdAt),
      'options': options,
      'results': results,
      'votedUsers': votedUsers,
      if (houseId != null) 'houseId': houseId,
    };
  }
}
