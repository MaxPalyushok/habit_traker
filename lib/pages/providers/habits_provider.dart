import 'package:flutter/material.dart';
import 'package:habit_traker/models/habit_model.dart';
import 'package:habit_traker/services/firestore_service.dart';

class HabitsProvider with ChangeNotifier {
  final FirestoreService _service = FirestoreService();
  
  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Метод для створення нової звички
  Future<bool> createHabit(Habit habit) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _service.addHabit(habit);
      _isLoading = false;
      notifyListeners();
      return true; // Успіх
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false; // Помилка
    }
  }

  // Метод для редагування існуючої звички
  Future<bool> editHabit(Habit habit) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _service.updateHabit(habit);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}

