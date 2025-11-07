class ProgressModel {
  final String id;
  final String userId;
  final String exerciseName;
  final double maxWeight;
  final int totalWorkouts;
  final int totalSets;
  final int totalReps;
  final DateTime firstWorkout;
  final DateTime lastWorkout;
  final List<ProgressEntry> entries;

  ProgressModel({
    required this.id,
    required this.userId,
    required this.exerciseName,
    required this.maxWeight,
    required this.totalWorkouts,
    required this.totalSets,
    required this.totalReps,
    required this.firstWorkout,
    required this.lastWorkout,
    required this.entries,
  });

  factory ProgressModel.fromMap(Map<String, dynamic> map) {
    return ProgressModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      exerciseName: map['exerciseName'] ?? '',
      maxWeight: map['maxWeight']?.toDouble() ?? 0.0,
      totalWorkouts: map['totalWorkouts']?.toInt() ?? 0,
      totalSets: map['totalSets']?.toInt() ?? 0,
      totalReps: map['totalReps']?.toInt() ?? 0,
      firstWorkout: DateTime.parse(map['firstWorkout']),
      lastWorkout: DateTime.parse(map['lastWorkout']),
      entries: List<ProgressEntry>.from(
        map['entries']?.map((x) => ProgressEntry.fromMap(x)) ?? [],
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'exerciseName': exerciseName,
      'maxWeight': maxWeight,
      'totalWorkouts': totalWorkouts,
      'totalSets': totalSets,
      'totalReps': totalReps,
      'firstWorkout': firstWorkout.toIso8601String(),
      'lastWorkout': lastWorkout.toIso8601String(),
      'entries': entries.map((x) => x.toMap()).toList(),
    };
  }
}

class ProgressEntry {
  final DateTime date;
  final double weight;
  final int reps;
  final int sets;

  ProgressEntry({
    required this.date,
    required this.weight,
    required this.reps,
    required this.sets,
  });

  factory ProgressEntry.fromMap(Map<String, dynamic> map) {
    return ProgressEntry(
      date: DateTime.parse(map['date']),
      weight: map['weight']?.toDouble() ?? 0.0,
      reps: map['reps']?.toInt() ?? 0,
      sets: map['sets']?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'date': date.toIso8601String(),
      'weight': weight,
      'reps': reps,
      'sets': sets,
    };
  }
}