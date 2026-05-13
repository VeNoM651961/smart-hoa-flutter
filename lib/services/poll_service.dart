import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/poll_model.dart';

class PollService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Получение опросов, опционально фильтрация по дому
  Stream<List<PollModel>> getPolls({String? houseId}) {
    Query<Map<String, dynamic>> query = _firestore.collection('polls');

    // Temporarily disabled to ensure all old polls appears
    // if (houseId != null && houseId.isNotEmpty) {
    //   query = query.where('houseId', isEqualTo: houseId);
    // }

    return query.snapshots().map((snapshot) {
      final list = snapshot.docs
          .map((doc) => PollModel.fromMap(doc.data(), doc.id))
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  Future<void> createPoll(PollModel poll) async {
    await _firestore.collection('polls').add(poll.toMap());
  }

  Future<void> vote(String pollId, String option, String userId) async {
    final docRef = _firestore.collection('polls').doc(pollId);
    
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(docRef);
      if (!snapshot.exists) return;
      
      final poll = PollModel.fromMap(snapshot.data()!, snapshot.id);
      
      if (poll.votedUsers.contains(userId)) {
        throw Exception('Вы уже проголосовали');
      }
      
      final updatedResults = Map<String, int>.from(poll.results);
      updatedResults[option] = (updatedResults[option] ?? 0) + 1;
      
      final updatedVotedUsers = List<String>.from(poll.votedUsers);
      updatedVotedUsers.add(userId);
      
      transaction.update(docRef, {
        'results': updatedResults,
        'votedUsers': updatedVotedUsers,
      });
    });
  }

  Future<void> deletePoll(String id) async {
    await _firestore.collection('polls').doc(id).delete();
  }
}
