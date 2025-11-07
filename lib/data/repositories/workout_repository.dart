import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firebase_service.dart';
import '../models/workout_model.dart';

class WorkoutRepository {
  final CollectionReference _workouts = FirebaseService.workouts;

  // Antrenman kaydet
  Future<String> saveWorkout(WorkoutModel workout) async {
    try {
      DocumentReference doc = await _workouts.add(workout.toMap());
      return doc.id;
    } catch (e) {
      throw Exception('Antrenman kaydedilemedi: $e');
    }
  }

  // Kullanıcının antrenmanlarını getir
  Future<List<WorkoutModel>> getUserWorkouts(String userId) async {
    try {
      QuerySnapshot query = await _workouts
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();

      return query.docs
          .map((doc) => WorkoutModel.fromMap({
                'id': doc.id,
                ...doc.data() as Map<String, dynamic>,
              }))
          .toList();
    } catch (e) {
      throw Exception('Antrenmanlar alınamadı: $e');
    }
  }

  // Antrenman detayını getir
  Future<WorkoutModel?> getWorkout(String workoutId) async {
    try {
      DocumentSnapshot doc = await _workouts.doc(workoutId).get();
      if (doc.exists) {
        return WorkoutModel.fromMap({
          'id': doc.id,
          ...doc.data() as Map<String, dynamic>,
        });
      }
      return null;
    } catch (e) {
      throw Exception('Antrenman detayı alınamadı: $e');
    }
  }

  // Antrenman güncelle
  Future<void> updateWorkout(WorkoutModel workout) async {
    try {
      await _workouts.doc(workout.id).update(workout.toMap());
    } catch (e) {
      throw Exception('Antrenman güncellenemedi: $e');
    }
  }

  // Antrenman sil
  Future<void> deleteWorkout(String workoutId) async {
    try {
      await _workouts.doc(workoutId).delete();
    } catch (e) {
      throw Exception('Antrenman silinemedi: $e');
    }
  }

  // Kullanıcının antrenman stream'i
  Stream<List<WorkoutModel>> userWorkoutsStream(String userId) {
    return _workouts
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => WorkoutModel.fromMap({
                  'id': doc.id,
                  ...doc.data() as Map<String, dynamic>,
                }))
            .toList());
  }
}