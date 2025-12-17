import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class Habit {
  String? id; // ID документа в базі
  final String userId; // ID власника звички
  final String title;
  final String subtitle; // Можна використовувати як опис
  final int points;
  final bool isCompleted;
  final int iconCode; // Зберігаємо код іконки (int), а не IconData
  final DateTime createdAt;

  Habit({
    this.id,
    required this.userId,
    required this.title,
    required this.subtitle,
    this.points = 10,
    this.isCompleted = false,
    required this.iconCode,
    required this.createdAt,
  });

  // Допоміжний метод для отримання IconData з коду
  IconData get icon => IconData(iconCode, fontFamily: 'MaterialIcons');

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'title': title,
      'subtitle': subtitle,
      'points': points,
      'isCompleted': isCompleted,
      'iconCode': iconCode,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory Habit.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Habit(
      id: doc.id,
      userId: data['userId'] ?? '',
      title: data['title'] ?? '',
      subtitle: data['subtitle'] ?? '',
      points: data['points'] ?? 10,
      isCompleted: data['isCompleted'] ?? false,
      iconCode: data['iconCode'] ?? 57352, // Дефолтний код іконки
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }
}

