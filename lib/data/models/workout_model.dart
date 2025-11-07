import 'exercise_model.dart';
import 'set_model.dart';




class WorkoutModel {
  final String id;
  final String userId;
  final String name;
  final List<ExerciseModel> exercises;
  final DateTime startTime;
  final DateTime? endTime;
  final int totalDuration; // dakika cinsinden
  final String notes;
  final DateTime createdAt;

  WorkoutModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.exercises,
    required this.startTime,
    this.endTime,
    required this.totalDuration,
    required this.notes,
    required this.createdAt,
  });

  factory WorkoutModel.fromMap(Map<String, dynamic> map) {
    return WorkoutModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      name: map['name'] ?? '',
      exercises: List<ExerciseModel>.from(
        map['exercises']?.map((x) => ExerciseModel.fromMap(x)) ?? [],
      ),
      startTime: DateTime.parse(map['startTime']),
      endTime: map['endTime'] != null ? DateTime.parse(map['endTime']) : null,
      totalDuration: map['totalDuration']?.toInt() ?? 0,
      notes: map['notes'] ?? '',
      createdAt: DateTime.parse(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'exercises': exercises.map((x) => x.toMap()).toList(),
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'totalDuration': totalDuration,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}