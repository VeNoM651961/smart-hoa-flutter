import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/request_model.dart';
import '../models/comment_model.dart';
import '../models/request_log_model.dart';
import 'request_log_service.dart';

class RequestService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final RequestLogService _logService = RequestLogService();

  // Получение заявок конкретного жильца
  Stream<List<RequestModel>> getMyRequests(String residentId) {
    return _firestore
        .collection('requests')
        .where('residentId', isEqualTo: residentId)
        .snapshots()
        .map((snapshot) {
          final list = snapshot.docs
              .map((doc) => RequestModel.fromMap(doc.data(), doc.id))
              .toList();
          list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return list;
        });
  }

  // Получение ВСЕХ заявок (для председателя), опционально фильтрация по дому
  Stream<List<RequestModel>> getAllRequests({String? houseId}) {
    Query<Map<String, dynamic>> query = _firestore.collection('requests');

    // Temporarily disabled to check if requests appear regardless of houseId
    // if (houseId != null && houseId.isNotEmpty) {
    //   query = query.where('houseId', isEqualTo: houseId);
    // }

    return query.snapshots().map((snapshot) {
      final list = snapshot.docs
          .map((doc) => RequestModel.fromMap(doc.data(), doc.id))
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  // Генерация нового ID
  String getNewRequestId() {
    return _firestore.collection('requests').doc().id;
  }

  // Создание новой заявки (+ лог)
  Future<String> createRequest(RequestModel request, {String? docId, String? userName}) async {
    String finalId;
    if (docId != null) {
      await _firestore.collection('requests').doc(docId).set(request.toMap());
      finalId = docId;
    } else {
      final docRef = await _firestore.collection('requests').add(request.toMap());
      finalId = docRef.id;
    }

    // Логирование создания заявки
    await _logService.addLog(RequestLogModel(
      id: '',
      requestId: finalId,
      action: 'created',
      description: 'Заявка создана: ${request.title}',
      userId: request.residentId,
      userName: userName ?? request.residentName,
      createdAt: DateTime.now(),
    ));

    return finalId;
  }

  // Обновление статуса заявки (+ лог)
  Future<void> updateRequestStatus(String requestId, String newStatus, {String? oldStatus, String? userId, String? userName}) async {
    await _firestore.collection('requests').doc(requestId).update({
      'status': newStatus,
    });

    // Логирование смены статуса
    String statusTextOld = _translateStatus(oldStatus ?? '');
    String statusTextNew = _translateStatus(newStatus);

    await _logService.addLog(RequestLogModel(
      id: '',
      requestId: requestId,
      action: 'status_changed',
      description: 'Статус изменён: $statusTextOld → $statusTextNew',
      userId: userId ?? '',
      userName: userName ?? 'Администратор',
      createdAt: DateTime.now(),
      oldStatus: oldStatus,
      newStatus: newStatus,
    ));
  }

  String _translateStatus(String status) {
    switch (status) {
      case 'new': return 'Новая';
      case 'in_progress': return 'В работе';
      case 'done': return 'Решено';
      default: return status;
    }
  }

  // Загрузка фото в Storage
  Future<String> uploadRequestImage(File imageFile, String requestId) async {
    final storageRef = FirebaseStorage.instance.ref().child('requests').child('$requestId.jpg');
    final uploadTask = await storageRef.putFile(imageFile);
    return await uploadTask.ref.getDownloadURL();
  }

  // Получение комментариев к заявке
  Stream<List<CommentModel>> getComments(String requestId) {
    return _firestore
        .collection('requests')
        .doc(requestId)
        .collection('comments')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => CommentModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  // Добавление комментария (+ лог)
  Future<void> addComment(String requestId, CommentModel comment) async {
    await _firestore
        .collection('requests')
        .doc(requestId)
        .collection('comments')
        .add(comment.toMap());

    // Логирование добавления комментария
    await _logService.addLog(RequestLogModel(
      id: '',
      requestId: requestId,
      action: 'comment_added',
      description: 'Добавлен комментарий',
      userId: comment.userId,
      userName: comment.userName,
      createdAt: DateTime.now(),
    ));
  }
}
