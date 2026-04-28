import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  Map<String, dynamic>? _user;
  List<dynamic> _users = [];
  bool _isLoading = false;

  Map<String, dynamic>? get user => _user;
  List<dynamic> get users => _users;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;

  Future<void> fetchUsers() async {
    _isLoading = true;
    notifyListeners();
    try {
      _users = await _apiService.getUsers();
    } catch (e) {
      debugPrint('Error fetching users: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> editUser(String id, Map<String, dynamic> userData) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _apiService.updateUser(id, userData);
      await fetchUsers();
    } catch (e) {
      debugPrint('Error updating user: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> removeUser(String id) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _apiService.deleteUser(id);
      await fetchUsers();
    } catch (e) {
      debugPrint('Error deleting user: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _apiService.login(email, password);
      _user = response['user'];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> register(String username, String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _apiService.register(username, email, password);
      _user = response['user'];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _apiService.logout();
    _user = null;
    notifyListeners();
  }

  // Leaderboard logic
  List<dynamic> _leaderboard = [];
  List<dynamic> get leaderboard => _leaderboard;

  Future<void> fetchLeaderboard() async {
    _isLoading = true;
    notifyListeners();
    try {
      _leaderboard = await _apiService.getLeaderboard();
    } catch (e) {
      debugPrint('Error fetching leaderboard: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> submitScore(int score) async {
    if (_user == null) return;
    
    try {
      final currentScore = _user!['totalScore'] ?? 0;
      final newScore = currentScore + (score * 100); // 100 points per correct answer
      final newLevel = (newScore ~/ 1000) + 1;
      
      final updatedData = {
        'totalScore': newScore,
        'level': newLevel,
      };
      
      final updatedUser = await _apiService.updateUser(_user!['_id'], updatedData);
      _user = updatedUser;
      notifyListeners();
    } catch (e) {
      debugPrint('Error submitting score: $e');
    }
  }
}
