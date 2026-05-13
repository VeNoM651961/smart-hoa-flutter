import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/request_log_model.dart';

class RequestLogService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Добавление записи в лог
  Future<void> addLog(RequestLogModel log) async {
    await _firestore.collection('request_logs').add(log.toMap());
  }

  // Получение логов для конкретной заявки (от новых к старым)
  Stream<List<RequestLogModel>> getLogsForRequest(String requestId) {
    return _firestore
        .collection('request_logs')
        .where('requestId', isEqualTo: requestId)
        .snapshots()
        .map((snapshot) {
          final list = snapshot.docs
              .map((doc) => RequestLogModel.fromMap(doc.data(), doc.id))
              .toList();
          list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return list;
        });
  }
}
