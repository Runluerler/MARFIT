class SetModel {
  final int setNumber;
  final int reps;
  final double weight;
  final int? restTime; // saniye cinsinden
  final bool isCompleted;

  SetModel({
    required this.setNumber,
    required this.reps,
    required this.weight,
    this.restTime,
    required this.isCompleted,
  });

  factory SetModel.fromMap(Map<String, dynamic> map) {
    return SetModel(
      setNumber: map['setNumber']?.toInt() ?? 0,
      reps: map['reps']?.toInt() ?? 0,
      weight: map['weight']?.toDouble() ?? 0.0,
      restTime: map['restTime']?.toInt(),
      isCompleted: map['isCompleted'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'setNumber': setNumber,
      'reps': reps,
      'weight': weight,
      'restTime': restTime,
      'isCompleted': isCompleted,
    };
  }

  SetModel copyWith({
    int? setNumber,
    int? reps,
    double? weight,
    int? restTime,
    bool? isCompleted,
  }) {
    return SetModel(
      setNumber: setNumber ?? this.setNumber,
      reps: reps ?? this.reps,
      weight: weight ?? this.weight,
      restTime: restTime ?? this.restTime,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}