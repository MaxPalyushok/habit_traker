import 'package:flutter/material.dart';
import 'package:habit_traker/pages/data/mock_data.dart';

class FriendsProvider with ChangeNotifier {
  List<Friend> _friends = [];
  bool _isLoading = false;
  String? _errorMessage;  

  List<Friend> get friends => _friends;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchFriends({bool simulateError = false}) async {

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await Future.delayed(const Duration(seconds: 2));

      if (simulateError) {
        throw Exception('Немає з\'єднання з сервером');
      }
    
    _friends = List.from(MockData.friendsList); 
      
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _friends = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

