import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/workout_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/common/custom_button.dart';
import '../../../core/theme/app_colors.dart';

class WorkoutLoggerScreen extends StatefulWidget {
  const WorkoutLoggerScreen({super.key});

  @override
  State<WorkoutLoggerScreen> createState() => _WorkoutLoggerScreenState();
}

class _WorkoutLoggerScreenState extends State<WorkoutLoggerScreen> {
  final _workoutNameController = TextEditingController();
  bool _workoutStarted = false;

  @override
  void initState() {
    super.initState();
    _checkActiveWorkout();
  }

  void _checkActiveWorkout() {
    final workoutProvider = Provider.of<WorkoutProvider>(context, listen: false);
    if (workoutProvider.isWorkoutActive) {
      setState(() {
        _workoutStarted = true;
        _workoutNameController.text = workoutProvider.currentWorkout?.name ?? '';
      });
    }
  }

  @override
  void dispose() {
    _workoutNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Antrenman Logger'),
        actions: [
          if (_workoutStarted)
            IconButton(
              onPressed: _showFinishWorkoutDialog,
              icon: const Icon(Icons.check),
            ),
        ],
      ),
      body: _workoutStarted ? _buildActiveWorkout() : _buildStartWorkout(),
      floatingActionButton: _workoutStarted 
          ? FloatingActionButton(
              onPressed: _showAddExerciseDialog,
              backgroundColor: AppColors.primary,
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  Widget _buildStartWorkout() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.fitness_center,
              size: 60,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 32),
          const Text(
            'Yeni Antrenman',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Antrenmanına bir isim ver ve başla!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 32),
          TextField(
            controller: _workoutNameController,
            decoration: InputDecoration(
              labelText: 'Antrenman Adı',
              hintText: 'Örn: Push Day, Leg Day',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              prefixIcon: const Icon(Icons.edit),
            ),
          ),
          const SizedBox(height: 24),
          CustomButton(
            text: 'Antrenmanı Başlat',
            icon: Icons.play_arrow,
            onPressed: _startWorkout,
          ),
        ],
      ),
    );
  }

  Widget _buildActiveWorkout() {
    return Consumer<WorkoutProvider>(
      builder: (context, workoutProvider, child) {
        final currentWorkout = workoutProvider.currentWorkout;
        if (currentWorkout == null) return const SizedBox.shrink();

        return Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              color: Colors.white,
              child: Column(
                children: [
                  Text(
                    currentWorkout.name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.timer, size: 16, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      StreamBuilder(
                        stream: Stream.periodic(const Duration(seconds: 1)),
                        builder: (context, snapshot) {
                          final duration = DateTime.now().difference(currentWorkout.startTime);
                          return Text(
                            _formatDuration(duration),
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                            ),
                          );
                        },
                      ),
                      const SizedBox(width: 20),
                      const Icon(Icons.fitness_center, size: 16, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Text(
                        '${currentWorkout.exercises.length} egzersiz',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: currentWorkout.exercises.isEmpty
                  ? _buildEmptyExercises()
                  : ListView.builder(
                      itemCount: currentWorkout.exercises.length,
                      itemBuilder: (context, index) {
                        final exercise = currentWorkout.exercises[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: const BoxDecoration(
                                        color: AppColors.primary,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.fitness_center,
                                        color: Colors.white,
                                        size: 20,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            exercise.name,
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                          Text(
                                            exercise.muscleGroup,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: () => _showSetInputDialog(exercise.id, exercise.name),
                                      icon: const Icon(
                                        Icons.add_circle,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ],
                                ),
                                if (exercise.sets.isNotEmpty) ...[
                                  const SizedBox(height: 12),
                                  const Divider(),
                                  const SizedBox(height: 8),
                                  ...exercise.sets.map((set) => Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 4),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text('Set ${set.setNumber}'),
                                        ),
                                        Expanded(
                                          child: Text('${set.reps} tekrar', textAlign: TextAlign.center),
                                        ),
                                        Expanded(
                                          child: Text('${set.weight}kg', textAlign: TextAlign.center),
                                        ),
                                        Icon(
                                          set.isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
                                          color: set.isCompleted ? AppColors.success : AppColors.lightGray,
                                          size: 20,
                                        ),
                                        const SizedBox(width: 20),
                                      ],
                                    ),
                                  )),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildEmptyExercises() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_circle_outline,
              size: 80,
              color: AppColors.lightGray,
            ),
            const SizedBox(height: 16),
            const Text(
              'İlk egzersizini ekle',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Sağ alttaki + butonuna tıklayarak egzersiz ekleyebilirsin',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _startWorkout() {
    if (_workoutNameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lütfen antrenman adı girin'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final workoutProvider = Provider.of<WorkoutProvider>(context, listen: false);

    if (authProvider.user != null) {
      workoutProvider.startWorkout(
        authProvider.user!.uid,
        _workoutNameController.text.trim(),
      );
      setState(() {
        _workoutStarted = true;
      });
    }
  }

  void _showAddExerciseDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Egzersiz Ekle'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: const InputDecoration(
                labelText: 'Egzersiz Adı',
                hintText: 'Örn: Bench Press',
              ),
              onSubmitted: (value) {
                if (value.isNotEmpty) {
                  final workoutProvider = Provider.of<WorkoutProvider>(context, listen: false);
                  workoutProvider.addExercise(value, 'Strength', 'Chest');
                  Navigator.pop(context);
                }
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
        ],
      ),
    );
  }

  void _showSetInputDialog(String exerciseId, String exerciseName) {
    final repsController = TextEditingController();
    final weightController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(exerciseName),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: repsController,
              decoration: const InputDecoration(labelText: 'Tekrar'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: weightController,
              decoration: const InputDecoration(labelText: 'Ağırlık (kg)'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          TextButton(
            onPressed: () {
              final reps = int.tryParse(repsController.text);
              final weight = double.tryParse(weightController.text);
              
              if (reps != null && weight != null) {
                final workoutProvider = Provider.of<WorkoutProvider>(context, listen: false);
                workoutProvider.addSet(exerciseId, reps, weight);
                Navigator.pop(context);
              }
            },
            child: const Text('Ekle'),
          ),
        ],
      ),
    );
  }

  void _showFinishWorkoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Antrenmanı Bitir'),
        content: const Text('Antrenmanınızı bitirmek istediğinizden emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final workoutProvider = Provider.of<WorkoutProvider>(context, listen: false);
              final success = await workoutProvider.finishWorkout();
              
              if (success && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Antrenman başarıyla kaydedildi!'),
                    backgroundColor: AppColors.success,
                  ),
                );
                Navigator.pop(context);
              }
            },
            child: const Text('Bitir'),
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = twoDigits(duration.inHours);
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return duration.inHours > 0 ? '$hours:$minutes:$seconds' : '$minutes:$seconds';
  }
}