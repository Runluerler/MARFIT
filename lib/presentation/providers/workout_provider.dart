import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../data/models/workout_model.dart';
import '../../data/models/exercise_model.dart';
import '../../data/models/set_model.dart';
import '../../data/repositories/workout_repository.dart';

class WorkoutProvider with ChangeNotifier {
  final WorkoutRepository _workoutRepository = WorkoutRepository();

  // Current workout session
  WorkoutModel? _currentWorkout;
  List<WorkoutModel> _workouts = [];
  bool _isLoading = false;
  String? _errorMessage;
  bool _isWorkoutActive = false;

  // Getters
  WorkoutModel? get currentWorkout => _currentWorkout;
  List<WorkoutModel> get workouts => _workouts;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isWorkoutActive => _isWorkoutActive;

  WorkoutProvider() {
    // Constructor'da yükleme yapma, manuel olarak çağırılacak
  }

  // Local storage metodları - kullanıcıya özel
  Future<void> _saveWorkoutsToLocal(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final workoutsJson = _workouts.map((w) => w.toMap()).toList();
      await prefs.setString('workouts_$userId', json.encode(workoutsJson));
    } catch (e) {
      print('Workout kaydetme hatası: $e');
    }
  }

  Future<void> _loadWorkoutsFromLocal(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final workoutsString = prefs.getString('workouts_$userId');
      if (workoutsString != null) {
        final workoutsJson = json.decode(workoutsString) as List;
        _workouts = workoutsJson
            .map((w) => WorkoutModel.fromMap(w))
            .toList();
      } else {
        _workouts = []; // Kullanıcının verisi yoksa boş liste
      }
      notifyListeners();
    } catch (e) {
      print('Workout yükleme hatası: $e');
      _workouts = [];
      notifyListeners();
    }
  }

  // Yeni antrenman başlat
  void startWorkout(String userId, String workoutName) {
    _currentWorkout = WorkoutModel(
      id: '',
      userId: userId,
      name: workoutName,
      exercises: [],
      startTime: DateTime.now(),
      totalDuration: 0,
      notes: '',
      createdAt: DateTime.now(),
    );
    _isWorkoutActive = true;
    notifyListeners();
  }

  // Egzersiz ekle
  void addExercise(String exerciseName, String category, String muscleGroup) {
    if (_currentWorkout == null) return;

    final exercise = ExerciseModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: exerciseName,
      category: category,
      muscleGroup: muscleGroup,
      sets: [],
      notes: '',
    );

    _currentWorkout = WorkoutModel(
      id: _currentWorkout!.id,
      userId: _currentWorkout!.userId,
      name: _currentWorkout!.name,
      exercises: [..._currentWorkout!.exercises, exercise],
      startTime: _currentWorkout!.startTime,
      endTime: _currentWorkout!.endTime,
      totalDuration: _currentWorkout!.totalDuration,
      notes: _currentWorkout!.notes,
      createdAt: _currentWorkout!.createdAt,
    );
    notifyListeners();
  }

  // Set ekle
  void addSet(String exerciseId, int reps, double weight) {
    if (_currentWorkout == null) return;

    final updatedExercises = _currentWorkout!.exercises.map((exercise) {
      if (exercise.id == exerciseId) {
        final newSet = SetModel(
          setNumber: exercise.sets.length + 1,
          reps: reps,
          weight: weight,
          isCompleted: true,
        );
        return ExerciseModel(
          id: exercise.id,
          name: exercise.name,
          category: exercise.category,
          muscleGroup: exercise.muscleGroup,
          sets: [...exercise.sets, newSet],
          notes: exercise.notes,
        );
      }
      return exercise;
    }).toList();

    _currentWorkout = WorkoutModel(
      id: _currentWorkout!.id,
      userId: _currentWorkout!.userId,
      name: _currentWorkout!.name,
      exercises: updatedExercises,
      startTime: _currentWorkout!.startTime,
      endTime: _currentWorkout!.endTime,
      totalDuration: _currentWorkout!.totalDuration,
      notes: _currentWorkout!.notes,
      createdAt: _currentWorkout!.createdAt,
    );
    notifyListeners();
  }

  // Antrenmanı bitir ve kaydet
  Future<bool> finishWorkout() async {
    if (_currentWorkout == null) return false;

    try {
      _setLoading(true);
      _clearError();

      final endTime = DateTime.now();
      final duration = endTime.difference(_currentWorkout!.startTime).inMinutes;

      final completedWorkout = WorkoutModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: _currentWorkout!.userId,
        name: _currentWorkout!.name,
        exercises: _currentWorkout!.exercises,
        startTime: _currentWorkout!.startTime,
        endTime: endTime,
        totalDuration: duration,
        notes: _currentWorkout!.notes,
        createdAt: _currentWorkout!.createdAt,
      );

      // Local storage'a kaydet
      _workouts.insert(0, completedWorkout);
      await _saveWorkoutsToLocal(completedWorkout.userId);
      
      _currentWorkout = null;
      _isWorkoutActive = false;
      
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Kullanıcının antrenmanlarını yükle
  Future<void> loadUserWorkouts(String userId) async {
    try {
      _setLoading(true);
      _clearError();
      
      // Local storage'dan kullanıcıya özel yükle
      await _loadWorkoutsFromLocal(userId);
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Antrenmanı iptal et
  void cancelWorkout() {
    _currentWorkout = null;
    _isWorkoutActive = false;
    notifyListeners();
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