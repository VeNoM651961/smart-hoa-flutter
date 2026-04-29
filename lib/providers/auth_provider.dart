import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  AppUser? _currentUser;
  AppUser? get currentUser => _currentUser;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  AuthProvider() {
    FirebaseAuth.instance.authStateChanges().listen((User? user) async {
      if (user != null) {
        await _fetchUserData(user.uid);
      } else {
        _currentUser = null;
        _setLoading(false);
      }
    });
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  Future<void> _fetchUserData(String uid) async {
    try {
      _setLoading(true);
      _currentUser = await _authService.getUserData(uid);
      await _setupFCMToken(uid);
    } catch (e) {
      print("Error fetching user data: \$e");
    } finally {
      _setLoading(false);
    }
  }

  Future<void> _setupFCMToken(String uid) async {
    try {
      FirebaseMessaging messaging = FirebaseMessaging.instance;
      await messaging.requestPermission();
      
      // Добавляем таймаут, чтобы избежать бесконечной загрузки на эмуляторах без Google Play Services
      String? token = await messaging.getToken().timeout(
        const Duration(seconds: 3),
        onTimeout: () => null,
      );
      
      if (token != null) {
        await FirebaseFirestore.instance.collection('users').doc(uid).update({
          'fcmToken': token,
        });
      }
      
      messaging.onTokenRefresh.listen((newToken) {
        FirebaseFirestore.instance.collection('users').doc(uid).update({
          'fcmToken': newToken,
        });
      });
    } catch (e) {
      print("Error setting up FCM: $e");
    }
  }

  Future<String?> signIn(String email, String password) async {
    _setLoading(true);
    final result = await _authService.signIn(email, password);
    if (result != null) {
      _setLoading(false);
    }
    return result;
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
    _setLoading(true);
    final result = await _authService.register(
      email: email,
      password: password,
      fullName: fullName,
      apartmentNumber: apartmentNumber,
      entrance: entrance,
      houseId: houseId,
      isAdmin: isAdmin,
    );
    if (result != null) {
      _setLoading(false);
    }
    return result;
  }

  Future<void> signOut() async {
    _setLoading(true);
    await _authService.signOut();
    _currentUser = null;
    _setLoading(false);
  }

  Future<void> updateProfile({
    required String fullName,
    required String apartmentNumber,
    String? entrance,
    String? houseId,
  }) async {
    if (_currentUser == null) return;
    
    _setLoading(true);
    try {
      await _authService.updateProfile(
        uid: _currentUser!.id,
        fullName: fullName,
        apartmentNumber: apartmentNumber,
        entrance: entrance,
        houseId: houseId,
      );
      // Reload user data to reflect changes
      await _fetchUserData(_currentUser!.id);
    } finally {
      _setLoading(false);
    }
  }
}
