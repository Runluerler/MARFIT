import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/workout_provider.dart';
import '../../providers/user_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../config/routes.dart';
import '../workout/workout_logger_screen.dart';
import '../progress/progress_screen.dart';
import '../profile/profile_screen.dart';



class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const HomeTab(),
    const WorkoutTab(),
    const ProgressTab(),
    const ProfileTab(),
  ];

 @override
void initState() {
  super.initState();
  _loadUserData();
  
  // Her sayfa açıldığında veriyi yenile
  WidgetsBinding.instance.addPostFrameCallback((_) {
    _loadUserData();
  });
}

 void _loadUserData() {
  final authProvider = Provider.of<AuthProvider>(context, listen: false);
  final userProvider = Provider.of<UserProvider>(context, listen: false);
  final workoutProvider = Provider.of<WorkoutProvider>(context, listen: false);

  if (authProvider.user != null) {
    userProvider.loadUser(authProvider.user!.uid);
    workoutProvider.loadUserWorkouts(authProvider.user!.uid);
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.gray,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Ana Sayfa',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.fitness_center),
            label: 'Antrenman',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.trending_up),
            label: 'İlerleme',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

// Home Tab
class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
// Header
Consumer<AuthProvider>(
  builder: (context, authProvider, child) {
    final user = authProvider.user;
    return Row(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: const BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.person,
            color: Colors.white,
            size: 24,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Merhaba, ${user?.displayName ?? user?.email?.split('@').first ?? 'Kullanıcı'}!',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                'Email: ${user?.email ?? 'Bilinmiyor'}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              const Text(
                'Bugün de harika bir antrenman yapalım',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () async {
            final shouldLogout = await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Çıkış Yap'),
                content: const Text('Hesabınızdan çıkmak istediğinizden emin misiniz?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('İptal'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Çıkış Yap'),
                  ),
                ],
              ),
            );

            if (shouldLogout == true && context.mounted) {
              final authProvider = Provider.of<AuthProvider>(context, listen: false);
              await authProvider.signOut();
              Navigator.pushNamedAndRemoveUntil(
                context, 
                AppRoutes.login, 
                (route) => false,
              );
            }
          },
          icon: const Icon(Icons.logout),
        ),
      ],
    );
  },
),
              const SizedBox(height: 30),

              // Quick Actions
              const Text(
                'Hızlı İşlemler',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _QuickActionCard(
                      title: 'Antrenman Başlat',
                      icon: Icons.play_arrow,
                      color: AppColors.primary,
                      onTap: () {
                        Navigator.pushNamed(context, AppRoutes.workoutLogger);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _QuickActionCard(
                      title: 'Geçmiş Antrenmanlar',
                      icon: Icons.history,
                      color: AppColors.secondary,
                      onTap: () {
                        Navigator.pushNamed(context, AppRoutes.workoutHistory);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),

              // Stats Overview
              const Text(
                'Bu Hafta',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              Consumer<WorkoutProvider>(
                builder: (context, workoutProvider, child) {
                  final weeklyWorkouts = _getWeeklyWorkouts(workoutProvider.workouts);
                  final totalDuration = _getTotalDuration(weeklyWorkouts);
                  
                  return Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          title: 'Antrenman Sayısı',
                          value: '${weeklyWorkouts.length}',
                          icon: Icons.fitness_center,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          title: 'Toplam Süre',
                          value: '${totalDuration}dk',
                          icon: Icons.timer,
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 30),

              // Recent Workouts
              const Text(
                'Son Antrenmanlar',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              Consumer<WorkoutProvider>(
                builder: (context, workoutProvider, child) {
                  if (workoutProvider.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final recentWorkouts = workoutProvider.workouts.take(3).toList();
                  
                  if (recentWorkouts.isEmpty) {
                    return const _EmptyWorkoutsWidget();
                  }

                  return Column(
                    children: recentWorkouts
                        .map((workout) => _RecentWorkoutCard(workout: workout))
                        .toList(),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<dynamic> _getWeeklyWorkouts(List<dynamic> workouts) {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    
    return workouts.where((workout) {
      final workoutDate = workout.createdAt;
      return workoutDate.isAfter(weekStart);
    }).toList();
  }

  int _getTotalDuration(List<dynamic> workouts) {
  return workouts.fold<int>(0, (sum, workout) => sum + (workout.totalDuration as int));
}
}

class _QuickActionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(
              icon,
              size: 32,
              color: AppColors.primary,
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentWorkoutCard extends StatelessWidget {
  final dynamic workout;

  const _RecentWorkoutCard({required this.workout});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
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
        title: Text(
          workout.name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${workout.exercises.length} egzersiz • ${workout.totalDuration} dakika',
        ),
        trailing: Text(
          _formatDate(workout.createdAt),
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date).inDays;
    
    if (difference == 0) return 'Bugün';
    if (difference == 1) return 'Dün';
    return '${difference} gün önce';
  }
}

class _EmptyWorkoutsWidget extends StatelessWidget {
  const _EmptyWorkoutsWidget();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          Icon(
            Icons.fitness_center,
            size: 64,
            color: AppColors.lightGray,
          ),
          const SizedBox(height: 16),
          const Text(
            'Henüz antrenman yapmadınız',
            style: TextStyle(
              fontSize: 16,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'İlk antrenmanınızı başlatmak için yukarıdaki butona tıklayın',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}


class WorkoutTab extends StatelessWidget {
  const WorkoutTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Antrenman'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.fitness_center,
              size: 80,
              color: AppColors.primary,
            ),
            const SizedBox(height: 16),
            const Text(
              'Antrenman Merkezi',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.workoutLogger);
              },
              icon: const Icon(Icons.play_arrow),
              label: const Text('Antrenman Başlat'),
            ),
          ],
        ),
      ),
    );
  }
}

class ProgressTab extends StatelessWidget {
  const ProgressTab({super.key});

  @override
  Widget build(BuildContext context) {
    return const ProgressScreen(); // Gerçek progress ekranını kullan
  }
}

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    return const ProfileScreen(); // Gerçek profile ekranını kullan
  }
}