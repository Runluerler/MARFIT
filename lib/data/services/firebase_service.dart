import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // Firestore instance
  static FirebaseFirestore get firestore => _firestore;
  
  // Auth instance
  static FirebaseAuth get auth => _auth;

  // Collections
  static CollectionReference get users => _firestore.collection('users');
  static CollectionReference get workouts => _firestore.collection('workouts');
  static CollectionReference get exercises => _firestore.collection('exercises');
  static CollectionReference get progress => _firestore.collection('progress');

  // Current user
  static User? get currentUser => _auth.currentUser;
  static String? get currentUserId => _auth.currentUser?.uid;
}