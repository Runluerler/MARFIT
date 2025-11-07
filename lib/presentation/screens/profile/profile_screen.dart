import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../providers/auth_provider.dart';
import '../../providers/user_provider.dart';
import '../../widgets/common/custom_text_field.dart';
import '../../widgets/common/custom_button.dart';
import '../../../core/theme/app_colors.dart';
import '../auth/login_screen.dart'; // Login ekranı import'u

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  
  String _selectedGender = 'Erkek';
  String _selectedActivityLevel = 'Orta';
  String _selectedGoal = 'Kilo Koruma';

  final List<String> _genders = ['Erkek', 'Kadın'];
  final List<String> _activityLevels = ['Düşük', 'Orta', 'Yüksek', 'Çok Yüksek'];
  final List<String> _goals = ['Kilo Verme', 'Kilo Koruma', 'Kilo Alma', 'Kas Kazanma'];

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  // SharedPreferences'dan kullanıcı verilerini yükle
  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    // Kullanıcı ID'sini al
    final userId = authProvider.user?.uid;
    if (userId == null) return;
    
    setState(() {
      // Her kullanıcı için ayrı key'ler kullan
      _nameController.text = prefs.getString('${userId}_userName') ?? authProvider.user?.displayName ?? '';
      _ageController.text = prefs.getString('${userId}_userAge') ?? '';
      _weightController.text = prefs.getString('${userId}_userWeight') ?? '';
      _heightController.text = prefs.getString('${userId}_userHeight') ?? '';
      _selectedGender = prefs.getString('${userId}_userGender') ?? 'Erkek';
      _selectedActivityLevel = prefs.getString('${userId}_userActivityLevel') ?? 'Orta';
      _selectedGoal = prefs.getString('${userId}_userGoal') ?? 'Kilo Koruma';
    });
  }

  // SharedPreferences'a kullanıcı verilerini kaydet
  Future<void> _saveUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    // Kullanıcı ID'sini al
    final userId = authProvider.user?.uid;
    if (userId == null) return;
    
    // Her kullanıcı için ayrı key'ler kullan
    await prefs.setString('${userId}_userName', _nameController.text);
    await prefs.setString('${userId}_userAge', _ageController.text);
    await prefs.setString('${userId}_userWeight', _weightController.text);
    await prefs.setString('${userId}_userHeight', _heightController.text);
    await prefs.setString('${userId}_userGender', _selectedGender);
    await prefs.setString('${userId}_userActivityLevel', _selectedActivityLevel);
    await prefs.setString('${userId}_userGoal', _selectedGoal);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Profil'),
        actions: [
          IconButton(
            onPressed: _showNutritionAI,
            icon: const Icon(Icons.psychology), // AI ikonu
            tooltip: 'Beslenme AI',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildProfileHeader(),
            const SizedBox(height: 32),
            _buildPersonalInfo(),
            const SizedBox(height: 24),
            _buildPhysicalInfo(),
            const SizedBox(height: 24),
            _buildGoalsInfo(),
            const SizedBox(height: 32),
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.person,
                    size: 40,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  _nameController.text.isNotEmpty ? _nameController.text : authProvider.user?.displayName ?? 'Kullanıcı',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  authProvider.user?.email ?? '',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPersonalInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Kişisel Bilgiler',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: _nameController,
              label: 'Ad Soyad',
              prefixIcon: Icons.person_outline,
              onChanged: (value) {
                // Anlık kaydetme için (opsiyonel)
                // _saveUserData();
              },
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: _ageController,
              label: 'Yaş',
              keyboardType: TextInputType.number,
              prefixIcon: Icons.cake_outlined,
              onChanged: (value) {
                setState(() {}); // BMI hesaplaması için
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedGender,
              decoration: const InputDecoration(
                labelText: 'Cinsiyet',
                prefixIcon: Icon(Icons.wc),
                border: OutlineInputBorder(),
              ),
              items: _genders.map((gender) {
                return DropdownMenuItem(
                  value: gender,
                  child: Text(gender),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedGender = value!;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhysicalInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Fiziksel Bilgiler',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    controller: _heightController,
                    label: 'Boy (cm)',
                    keyboardType: TextInputType.number,
                    prefixIcon: Icons.height,
                    onChanged: (value) {
                      setState(() {}); // BMI hesaplaması için
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: CustomTextField(
                    controller: _weightController,
                    label: 'Kilo (kg)',
                    keyboardType: TextInputType.number,
                    prefixIcon: Icons.monitor_weight_outlined,
                    onChanged: (value) {
                      setState(() {}); // BMI hesaplaması için
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedActivityLevel,
              decoration: const InputDecoration(
                labelText: 'Aktivite Seviyesi',
                prefixIcon: Icon(Icons.directions_run),
                border: OutlineInputBorder(),
              ),
              items: _activityLevels.map((level) {
                return DropdownMenuItem(
                  value: level,
                  child: Text(level),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedActivityLevel = value!;
                });
              },
            ),
            const SizedBox(height: 12),
            if (_heightController.text.isNotEmpty && _weightController.text.isNotEmpty)
              _buildBMICard(),
          ],
        ),
      ),
    );
  }

  Widget _buildBMICard() {
    final height = double.tryParse(_heightController.text) ?? 0;
    final weight = double.tryParse(_weightController.text) ?? 0;
    
    if (height > 0 && weight > 0) {
      final bmi = weight / ((height / 100) * (height / 100));
      String bmiCategory = '';
      Color bmiColor = AppColors.primary;
      
      if (bmi < 18.5) {
        bmiCategory = 'Zayıf';
        bmiColor = AppColors.warning;
      } else if (bmi < 25) {
        bmiCategory = 'Normal';
        bmiColor = AppColors.success;
      } else if (bmi < 30) {
        bmiCategory = 'Fazla Kilolu';
        bmiColor = AppColors.warning;
      } else {
        bmiCategory = 'Obez';
        bmiColor = AppColors.error;
      }

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: bmiColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: bmiColor),
        ),
        child: Row(
          children: [
            Icon(Icons.calculate, color: bmiColor),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'BMI: ${bmi.toStringAsFixed(1)}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: bmiColor,
                  ),
                ),
                Text(
                  bmiCategory,
                  style: TextStyle(
                    fontSize: 14,
                    color: bmiColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildGoalsInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Hedefler',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedGoal,
              decoration: const InputDecoration(
                labelText: 'Ana Hedefim',
                prefixIcon: Icon(Icons.flag_outlined),
                border: OutlineInputBorder(),
              ),
              items: _goals.map((goal) {
                return DropdownMenuItem(
                  value: goal,
                  child: Text(goal),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedGoal = value!;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        CustomButton(
          text: 'Profili Güncelle',
          icon: Icons.save,
          onPressed: _saveProfile,
        ),
        const SizedBox(height: 12),
        CustomButton(
          text: 'Beslenme AI Danışmanı',
          icon: Icons.psychology,
          backgroundColor: AppColors.accent,
          onPressed: _showNutritionAI,
        ),
        const SizedBox(height: 12),
        CustomButton(
          text: 'Çıkış Yap',
          icon: Icons.logout,
          backgroundColor: AppColors.error,
          isOutlined: true,
          onPressed: _logout,
        ),
      ],
    );
  }

  Future<void> _saveProfile() async {
    // Form validasyonu
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lütfen adınızı giriniz!'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    // Verileri kaydet
    await _saveUserData();
    
    // Başarı mesajı göster
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profil başarıyla güncellendi!'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  void _showNutritionAI() {
    // Form kontrolü
    if (_weightController.text.isEmpty || _heightController.text.isEmpty || _ageController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lütfen önce profil bilgilerinizi doldurun!'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NutritionAIScreen(
          userWeight: double.tryParse(_weightController.text) ?? 70,
          userHeight: double.tryParse(_heightController.text) ?? 170,
          userAge: int.tryParse(_ageController.text) ?? 25,
          userGender: _selectedGender,
          activityLevel: _selectedActivityLevel,
          goal: _selectedGoal,
        ),
      ),
    );
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Çıkış Yap'),
        content: const Text('Çıkış yapmak istediğinizden emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          TextButton(
            onPressed: () async {
              // Dialog'u kapat
              Navigator.pop(context);
              
              try {
                // AuthProvider'ı al ve çıkış yap
                final authProvider = Provider.of<AuthProvider>(context, listen: false);
                await authProvider.signOut();
                
                // Login sayfasına yönlendir ve tüm sayfaları stack'ten temizle
                if (mounted) {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(
                      builder: (context) => const LoginScreen(), // LoginScreen'i import etmeyi unutmayın
                    ),
                    (Route<dynamic> route) => false,
                  );
                }
              } catch (e) {
                // Hata durumunda mesaj göster
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Çıkış yapılırken hata oluştu: $e'),
                      backgroundColor: AppColors.error,
                    ),
                  );
                }
              }
            },
            child: const Text('Çıkış Yap'),
          ),
        ],
      ),
    );
  }
}

// AI Beslenme Ekranı (değişiklik yok)
class NutritionAIScreen extends StatefulWidget {
  final double userWeight;
  final double userHeight;
  final int userAge;
  final String userGender;
  final String activityLevel;
  final String goal;

  const NutritionAIScreen({
    super.key,
    required this.userWeight,
    required this.userHeight,
    required this.userAge,
    required this.userGender,
    required this.activityLevel,
    required this.goal,
  });

  @override
  State<NutritionAIScreen> createState() => _NutritionAIScreenState();
}

class _NutritionAIScreenState extends State<NutritionAIScreen> {
  final _questionController = TextEditingController();
  final List<Map<String, dynamic>> _chatHistory = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _addWelcomeMessage();
  }

  void _addWelcomeMessage() {
    final bmi = widget.userWeight / ((widget.userHeight / 100) * (widget.userHeight / 100));
    final bmr = _calculateBMR();
    final dailyCalories = _calculateDailyCalories(bmr);

    _chatHistory.add({
      'isUser': false,
      'message': '''Merhaba! Ben MARFIT Beslenme AI Asistanınızım 🤖

📊 Profiliniz:
- BMI: ${bmi.toStringAsFixed(1)}
- Günlük Kalori İhtiyacı: ${dailyCalories.round()} kcal
- Hedef: ${widget.goal}

Size beslenme konusunda yardımcı olabilirim. Soru sorabilir veya öneriler isteyebilirsiniz!'''
    });
    setState(() {});
  }

  double _calculateBMR() {
    // Harris-Benedict formülü
    if (widget.userGender == 'Erkek') {
      return 88.362 + (13.397 * widget.userWeight) + (4.799 * widget.userHeight) - (5.677 * widget.userAge);
    } else {
      return 447.593 + (9.247 * widget.userWeight) + (3.098 * widget.userHeight) - (4.330 * widget.userAge);
    }
  }

  double _calculateDailyCalories(double bmr) {
    switch (widget.activityLevel) {
      case 'Düşük': return bmr * 1.2;
      case 'Orta': return bmr * 1.55;
      case 'Yüksek': return bmr * 1.725;
      case 'Çok Yüksek': return bmr * 1.9;
      default: return bmr * 1.55;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('🤖 Beslenme AI'),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _chatHistory.length,
              itemBuilder: (context, index) {
                final message = _chatHistory[index];
                return _buildChatBubble(
                  message['message'],
                  message['isUser'],
                );
              },
            ),
          ),
          _buildInputArea(),
        ],
      ),
    );
  }

  Widget _buildChatBubble(String message, bool isUser) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isUser) ...[
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: AppColors.accent,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.psychology, color: Colors.white, size: 16),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isUser ? AppColors.primary : Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                message,
                style: TextStyle(
                  color: isUser ? Colors.white : AppColors.textPrimary,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          if (isUser) ...[
            const SizedBox(width: 8),
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.person, color: Colors.white, size: 16),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _questionController,
              decoration: const InputDecoration(
                hintText: 'Beslenme hakkında soru sorun...',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              maxLines: null,
              onSubmitted: (_) => _sendMessage(),
            ),
          ),
          const SizedBox(width: 8),
          FloatingActionButton.small(
            onPressed: _isLoading ? null : _sendMessage,
            backgroundColor: AppColors.primary,
            child: _isLoading 
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Icon(Icons.send, color: Colors.white),
          ),
        ],
      ),
    );
  }

  void _sendMessage() {
    if (_questionController.text.trim().isEmpty) return;

    final userMessage = _questionController.text.trim();
    _questionController.clear();

    setState(() {
      _chatHistory.add({
        'isUser': true,
        'message': userMessage,
      });
      _isLoading = true;
    });

    // Basit AI response simülasyonu
    Future.delayed(const Duration(seconds: 2), () {
      final aiResponse = _generateAIResponse(userMessage);
      setState(() {
        _chatHistory.add({
          'isUser': false,
          'message': aiResponse,
        });
        _isLoading = false;
      });
    });
  }

  String _generateAIResponse(String question) {
    final lowerQuestion = question.toLowerCase();
    
    if (lowerQuestion.contains('kalori') || lowerQuestion.contains('günlük')) {
      final dailyCalories = _calculateDailyCalories(_calculateBMR());
      return '''📊 Günlük kalori ihtiyacınız yaklaşık ${dailyCalories.round()} kcal.

${widget.goal} hedefiniz için:
${_getCalorieAdvice()}''';
    }
    
    if (lowerQuestion.contains('protein')) {
      final protein = (widget.userWeight * 1.6).round();
      return '''🥩 Günlük protein ihtiyacınız: ${protein}g

Protein kaynakları:
- Tavuk göğsü (100g = 23g protein)
- Yumurta (1 adet = 6g protein)  
- Balık (100g = 20-25g protein)
- Baklagiller ve kuruyemişler''';
    }
    
    if (lowerQuestion.contains('su') || lowerQuestion.contains('hidrasyon')) {
      final water = (widget.userWeight * 35).round();
      return '''💧 Günlük su ihtiyacınız: ${water}ml (${(water/1000).toStringAsFixed(1)} litre)

Antrenman günlerinde +500ml ekleyin.
Su içme ipuçları:
- Sabah uyanır uyanmaz 1 bardak
- Her öğün öncesi 1 bardak
- Antrenman öncesi ve sonrası''';
    }
    
    if (lowerQuestion.contains('kilo ver') || lowerQuestion.contains('diyet')) {
      return '''🎯 Sağlıklı kilo verme önerileri:

- Günlük kaloriden 300-500 kcal eksik alın
- Porsiyon kontrolü yapın
- Bol sebze ve protein tüketin
- Şekerli içeceklerden kaçının
- Düzenli egzersiz yapın

Haftada 0.5-1 kg vermek sağlıklıdır!''';
    }
    
    if (lowerQuestion.contains('kas') || lowerQuestion.contains('bulk')) {
      return '''💪 Kas geliştirme beslenme önerileri:

- Günlük kaloriden 200-300 kcal fazla alın
- Protein: ${(widget.userWeight * 2).round()}g/gün
- Karbonhidrat: Antrenman öncesi ve sonrası
- Sağlıklı yağlar: Avokado, kuruyemiş
- 6 küçük öğün halinde beslenin''';
    }
    
    if (lowerQuestion.contains('antrenman öncesi') || lowerQuestion.contains('pre workout')) {
      return '''⚡ Antrenman öncesi beslenme (1-2 saat önce):

- Kolay sindirilebilir karbonhidrat
- Az protein
- Minimal yağ

Örnekler:
- Muz + 1 kasık protein tozu
- Yulaf ezmesi + bal
- Tam tahıl tost + reçel''';
    }
    
    if (lowerQuestion.contains('antrenman sonrası') || lowerQuestion.contains('post workout')) {
      return '''🔋 Antrenman sonrası beslenme (30 dk içinde):

- Protein + Karbonhidrat kombini
- 3:1 veya 4:1 karb:protein oranı

Örnekler:
- Protein shake + muz
- Tavuk + pilav
- Yumurta + ekmek
- Süt + meyve''';
    }

    // Genel beslenme tavsiyeleri
    return '''🍎 Genel beslenme önerileri:

- Günde 5-6 küçük öğün
- Renkli sebze ve meyveler
- Tam tahıl ürünleri tercih edin
- Bol su için
- İşlenmiş gıdalardan kaçının

Daha spesifik sorular sorabilirsiniz: kalori, protein, antrenman beslenme, kilo verme vb.''';
  }

  String _getCalorieAdvice() {
    switch (widget.goal) {
      case 'Kilo Verme':
        return '• Günlük kaloriden 300-500 kcal eksik alın\n• Hızlı kilo verme yerine yavaş ve kalıcı tercih edin';
      case 'Kilo Alma':
        return '• Günlük kalori ihtiyacınızdan 200-500 kcal fazla alın\n• Sağlıklı kilo almaya odaklanın';
      case 'Kas Kazanma':
        return '• Günlük kalori ihtiyacınızdan 200-300 kcal fazla alın\n• Protein alımını artırın';
      default:
        return '• Günlük kalori ihtiyacınız kadar alın\n• Dengeli beslenme önemli';
    }
  }

  @override
  void dispose() {
    _questionController.dispose();
    super.dispose();
  }
}