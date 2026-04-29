import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:smart_hoa/models/user_model.dart';
import 'package:smart_hoa/models/house_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<AppUser?> getUserData(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (doc.exists) {
      return AppUser.fromMap(doc.data()!, doc.id);
    }
    return null;
  }

  String _translateAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'Такого пользователя не существует.';
      case 'wrong-password':
        return 'Неверный пароль. Попробуйте еще раз.';
      case 'invalid-email':
        return 'Неверный формат электронной почты.';
      case 'user-disabled':
        return 'Этот аккаунт был заблокирован.';
      case 'email-already-in-use':
        return 'Этот email уже зарегистрирован.';
      case 'weak-password':
        return 'Пароль слишком легкий. Добавьте цифры или спецсимволы.';
      case 'invalid-credential':
        return 'Неверные данные для входа (неправильная почта или пароль).';
      default:
        return 'Произошла ошибка: \${e.message}';
    }
  }

  Future<String?> signIn(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return null;
    } on FirebaseAuthException catch (e) {
      return _translateAuthError(e);
    }
  }

  Future<String?> register({
    required String email,
    required String password,
    required String fullName,
    required String apartmentNumber,
    String? entrance,
    String? houseId,
    bool isAdmin = false,
  }) async {
    try {
      UserCredential cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      AppUser newUser = AppUser(
        id: cred.user!.uid,
        email: email,
        role: isAdmin ? 'admin' : 'resident',
        fullName: fullName,
        apartmentNumber: apartmentNumber,
        entrance: entrance,
        houseId: houseId,
      );

      await _firestore.collection('users').doc(cred.user!.uid).set(newUser.toMap());
      return null;
    } on FirebaseAuthException catch (e) {
      return _translateAuthError(e);
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Получение списка домов для выбора при регистрации
  Future<List<HouseModel>> getHouses() async {
    final snapshot = await _firestore.collection('houses').orderBy('name').get();
    return snapshot.docs
        .map((doc) => HouseModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  // Получение данных одного дома
  Future<HouseModel?> getHouse(String houseId) async {
    final doc = await _firestore.collection('houses').doc(houseId).get();
    if (doc.exists) {
      return HouseModel.fromMap(doc.data()!, doc.id);
    }
    return null;
  }

  // Обновление профиля пользователя
  Future<void> updateProfile({
    required String uid,
    required String fullName,
    required String apartmentNumber,
    String? entrance,
    String? houseId,
  }) async {
    final Map<String, dynamic> data = {
      'fullName': fullName,
      'apartmentNumber': apartmentNumber,
    };
    if (entrance != null) data['entrance'] = entrance;
    if (houseId != null) data['houseId'] = houseId;

    await _firestore.collection('users').doc(uid).update(data);
  }
}
