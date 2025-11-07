import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firebase_service.dart';
import '../models/user_model.dart';

class UserRepository {
  final CollectionReference _users = FirebaseService.users;

  // Kullanıcı oluştur
  Future<void> createUser(UserModel user) async {
    try {
      await _users.doc(user.id).set(user.toMap());
    } catch (e) {
      throw Exception('Kullanıcı oluşturulamadı: $e');
    }
  }

  // Kullanıcı bilgilerini getir
  Future<UserModel?> getUser(String userId) async {
    try {
      DocumentSnapshot doc = await _users.doc(userId).get();
      if (doc.exists) {
        return UserModel.fromMap(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      throw Exception('Kullanıcı bilgileri alınamadı: $e');
    }
  }

  // Kullanıcı bilgilerini güncelle
  Future<void> updateUser(UserModel user) async {
    try {
      await _users.doc(user.id).update(
        user.copyWith(updatedAt: DateTime.now()).toMap(),
      );
    } catch (e) {
      throw Exception('Kullanıcı bilgileri güncellenemedi: $e');
    }
  }

  // Kullanıcı stream'i
  Stream<UserModel?> userStream(String userId) {
    return _users.doc(userId).snapshots().map((doc) {
      if (doc.exists) {
        return UserModel.fromMap(doc.data() as Map<String, dynamic>);
      }
      return null;
    });
  }
}