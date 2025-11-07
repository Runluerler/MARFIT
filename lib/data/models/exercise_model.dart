import 'set_model.dart';
class ExerciseModel {
  final String id;
  final String name;
  final String category;
  final String muscleGroup;
  final List<SetModel> sets;
  final String notes;

  ExerciseModel({
    required this.id,
    required this.name,
    required this.category,
    required this.muscleGroup,
    required this.sets,
    required this.notes,
  });

  factory ExerciseModel.fromMap(Map<String, dynamic> map) {
    return ExerciseModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      category: map['category'] ?? '',
      muscleGroup: map['muscleGroup'] ?? '',
      sets: List<SetModel>.from(
        map['sets']?.map((x) => SetModel.fromMap(x)) ?? [],
      ),
      notes: map['notes'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'muscleGroup': muscleGroup,
      'sets': sets.map((x) => x.toMap()).toList(),
      'notes': notes,
    };
  }
}