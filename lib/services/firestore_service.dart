import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:habit_traker/models/habit_model.dart';
import 'package:habit_traker/models/user_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance; // Нове

  // --- КОРИСТУВАЧІ ТА STORAGE ---

  Future<void> saveUser(UserModel user) async {
    await _db.collection('users').doc(user.uid).set(user.toMap());
  }

  Future<UserModel?> getUser(String uid) async {
    try {
      DocumentSnapshot doc = await _db.collection('users').doc(uid).get();
      if (doc.exists) {
        return UserModel.fromMap(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      print(e);
      return null;
    }
  }

  // Метод для завантаження аватара у Firebase Storage
  Future<String?> uploadAvatar(String userId, File imageFile) async {
    try {
      // Створюємо шлях: avatars/UID.jpg
      Reference ref = _storage.ref().child('avatars').child('$userId.jpg');
      
      // Завантажуємо файл
      UploadTask uploadTask = ref.putFile(imageFile);
      TaskSnapshot snapshot = await uploadTask;
      
      // Отримуємо посилання
      String downloadUrl = await snapshot.ref.getDownloadURL();
      
      // Оновлюємо посилання в профілі користувача у Firestore
      await _db.collection('users').doc(userId).update({
        'photoUrl': downloadUrl,
      });
      
      return downloadUrl;
    } catch (e) {
      print("Storage Error: $e");
      return null;
    }
  }

  // --- ЗВИЧКИ (CRUD) ---

  Future<void> addHabit(Habit habit) async {
    await _db.collection('habits').add(habit.toMap());
  }

  Stream<List<Habit>> getUserHabits(String userId) {
    return _db.collection('habits')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snaps) => snaps.docs.map((doc) => Habit.fromFirestore(doc)).toList());
  }

  Future<void> updateHabit(Habit habit) async {
    if (habit.id == null) return;
    await _db.collection('habits').doc(habit.id).update(habit.toMap());
  }

  Future<void> toggleHabitCompletion(String habitId, bool currentStatus) async {
    await _db.collection('habits').doc(habitId).update({'isCompleted': !currentStatus});
  }

  Future<void> deleteHabit(String habitId) async {
    await _db.collection('habits').doc(habitId).delete();
  }
}

