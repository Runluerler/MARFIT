import 'package:flutter/foundation.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/user_repository.dart';

class AuthProvider with ChangeNotifier {
  final AuthRepository _authRepository = AuthRepository();
  final UserRepository _userRepository = UserRepository();

  dynamic _user; // Mock user için dynamic
  UserModel? _userModel;
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  dynamic get user => _user;
  UserModel? get userModel => _userModel;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _user != null;

  AuthProvider() {
    _init();
  }

void _init() {
  // Başlangıçta kullanıcı yok
  _user = null;
  notifyListeners();
}

  // Email ile giriş
Future<bool> signInWithEmail(String email, String password) async {
  try {
    _setLoading(true);
    _clearError();
    
    // Email'e göre benzersiz kullanıcı oluştur
    _user = MockUser(email: email);
    notifyListeners(); // Bu çok önemli!
    return true;
  } catch (e) {
    _setError(e.toString());
    return false;
  } finally {
    _setLoading(false);
  }
}

// Email ile kayıt
Future<bool> registerWithEmail(String email, String password, String name) async {
  try {
    _setLoading(true);
    _clearError();
    
    // Kayıt için benzersiz kullanıcı oluştur
    _user = MockUser(email: email, displayName: name);
    notifyListeners(); // Bu çok önemli!
    return true;
  } catch (e) {
    _setError(e.toString());
    return false;
  } finally {
    _setLoading(false);
  }
}

// Google ile giriş
Future<bool> signInWithGoogle() async {
  try {
    _setLoading(true);
    _clearError();
    
    // Google için rastgele email oluştur
    final googleEmail = 'google.user.${DateTime.now().millisecondsSinceEpoch}@gmail.com';
    _user = MockUser(email: googleEmail, displayName: 'Google User');
    notifyListeners(); // Bu çok önemli!
    return true;
  } catch (e) {
    _setError(e.toString());
    return false;
  } finally {
    _setLoading(false);
  }
}

  // Çıkış yap
Future<void> signOut() async {
  try {
    _setLoading(true);
    _user = null;
    _userModel = null;
    notifyListeners();
  } catch (e) {
    _setError(e.toString());
  } finally {
    _setLoading(false);
  }
}

  // Şifre sıfırlama
  Future<bool> resetPassword(String email) async {
    try {
      _setLoading(true);
      _clearError();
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

// Mock user class'ı
class MockUser {
  final String uid;
  final String? email;
  final String? displayName;

  MockUser({
    String? email,
    String? displayName,
  }) : uid = 'user-${(email ?? 'anonymous').hashCode.abs()}',
        email = email ?? 'test@example.com',
        displayName = displayName ?? email?.split('@').first ?? 'Test User';
        
  @override
  String toString() => 'MockUser(uid: $uid, email: $email, displayName: $displayName)';
}