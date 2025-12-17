import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String email;
  final String displayName;
  final String bio;
  final String photoUrl;
  final DateTime registrationDate;
  final bool wantsNews;

  UserModel({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.bio,
    required this.photoUrl,
    required this.registrationDate,
    this.wantsNews = false,
  });

  // Перетворення даних з Firestore у об'єкт Dart
  factory UserModel.fromMap(Map<String, dynamic> data) {
    return UserModel(
      uid: data['uid'] ?? '',
      email: data['email'] ?? '',
      displayName: data['displayName'] ?? '',
      bio: data['bio'] ?? '', // ДОДАНО
      photoUrl: data['photoUrl'] ?? '', // ДОДАНО
      // Перевірка на тип даних для дати, щоб уникнути помилок
      registrationDate: data['registrationDate'] != null 
          ? (data['registrationDate'] as Timestamp).toDate() 
          : DateTime.now(),
      wantsNews: data['settings']?['wantsNews'] ?? false,
    );
  }

  // Перетворення об'єкта Dart у JSON для Firestore
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'bio': bio, // ДОДАНО
      'photoUrl': photoUrl, // ДОДАНО
      'registrationDate': Timestamp.fromDate(registrationDate),
      'settings': {
        'wantsNews': wantsNews,
      }
    };
  }
}


