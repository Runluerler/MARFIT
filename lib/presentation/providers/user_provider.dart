import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../data/models/user_model.dart';
import '../../data/repositories/user_repository.dart';

class UserProvider with ChangeNotifier {
  final UserRepository _userRepository = UserRepository();

  UserModel? _user;
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Local storage metodları
  Future<void> _saveUserToLocal(String userId, UserModel user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_$userId', json.encode(user.toMap()));
    } catch (e) {
      print('User kaydetme hatası: $e');
    }
  }

  Future<UserModel?> _loadUserFromLocal(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userString = prefs.getString('user_$userId');
      if (userString != null) {
        final userJson = json.decode(userString);
        return UserModel.fromMap(userJson);
      }
      return null;
    } catch (e) {
      print('User yükleme hatası: $e');
      return null;
    }
  }

  // Kullanıcı bilgilerini yükle
  Future<void> loadUser(String userId) async {
    try {
      _setLoading(true);
      _clearError();
      
      // Local storage'dan yükle
      _user = await _loadUserFromLocal(userId);
      
      // Eğer local'da yoksa varsayılan user oluştur
      if (_user == null) {
        _user = UserModel(
          id: userId,
          email: 'test@example.com',
          name: 'Test User',
          age: 25,
          weight: 70.0,
          height: 175.0,
          fitnessLevel: 'beginner',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        await _saveUserToLocal(userId, _user!);
      }
      
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Kullanıcı bilgilerini güncelle
  Future<bool> updateUser(UserModel user) async {
    try {
      _setLoading(true);
      _clearError();
      
      // Local storage'a kaydet
      await _saveUserToLocal(user.id, user);
      _user = user;
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}