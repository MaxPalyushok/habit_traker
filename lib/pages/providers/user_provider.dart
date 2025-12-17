import 'dart:io';
import 'package:flutter/material.dart';
import 'package:habit_traker/services/firestore_service.dart';
import 'package:habit_traker/models/user_model.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserProvider with ChangeNotifier {
  final FirestoreService _service = FirestoreService();
  
  bool _isUploading = false;
  String? _photoUrl;
  String _displayName = "";
  String _bio = "";
  String _email = ""; // ДОДАНО: поле для емейлу
  DateTime? _registrationDate;

  bool get isUploading => _isUploading;
  String? get photoUrl => _photoUrl;
  String get displayName => _displayName;
  String get bio => _bio;
  String get email => _email; // ДОДАНО: геттер

  // Метод для завантаження даних з Firestore
  Future<void> fetchUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      // Спочатку встановлюємо емейл з Auth, щоб він був доступний одразу
      _email = user.email ?? "";
      
      UserModel? userData = await _service.getUser(user.uid);
      if (userData != null) {
        _displayName = userData.displayName;
        _bio = userData.bio;
        _photoUrl = userData.photoUrl;
        _email = userData.email; // Якщо в базі інший емейл, оновлюємо
        _registrationDate = userData.registrationDate;
      }
      notifyListeners(); // Оновлюємо UI
    }
  }

  // Оновлений метод збереження
  Future<void> updateUserData({required String name, required String bio}) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        UserModel updatedUser = UserModel(
          uid: user.uid,
          email: _email, // Використовуємо поточний емейл
          displayName: name,
          bio: bio,
          photoUrl: _photoUrl ?? "",
          registrationDate: _registrationDate ?? DateTime.now(),
        );

        await _service.saveUser(updatedUser);
        
        _displayName = name;
        _bio = bio;
        
        notifyListeners(); 
      } catch (e) {
        debugPrint("Помилка оновлення Firestore: $e");
      }
    }
  }

  Future<void> updateProfileImage(String userId, File image) async {
    _isUploading = true;
    notifyListeners();

    String? url = await _service.uploadAvatar(userId, image);
    if (url != null) {
      _photoUrl = url;
    }

    _isUploading = false;
    notifyListeners();
  }
}

