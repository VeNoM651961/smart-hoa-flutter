import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/news_model.dart';

class NewsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Получение потока новостей, опционально фильтрация по дому
  Stream<List<NewsModel>> getNews({String? houseId}) {
    Query<Map<String, dynamic>> query = _firestore.collection('news');

    // Temporarily disabled to ensure all old news appears
    // if (houseId != null && houseId.isNotEmpty) {
    //   query = query.where('houseId', isEqualTo: houseId);
    // }

    return query.snapshots().map((snapshot) {
      final list = snapshot.docs
          .map((doc) => NewsModel.fromMap(doc.data(), doc.id))
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  // Добавление новости
  Future<void> addNews(NewsModel news) async {
    await _firestore.collection('news').add(news.toMap());
  }

  // Удаление новости (для председателя)
  Future<void> deleteNews(String id) async {
    await _firestore.collection('news').doc(id).delete();
  }
}
