import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'food_scanner_screen.dart';
import 'barcode_scanner_screen.dart';
import 'offline_food_screen.dart';

const Color green = Color(0xFF19A77A);
const Color mint = Color(0xFF75E5B0);
const Color dark = Color(0xFF102A21);
const Color background = Color(0xFFF5F9F6);
const Color lightGreen = Color(0xFFE8F5ED);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CalSnapApp());
}

class CalSnapApp extends StatelessWidget {
  const CalSnapApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CalSnap',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: green),
        scaffoldBackgroundColor: background,
        fontFamily: 'Roboto',
      ),
      home: const StartScreen(),
    );
  }
}

class StartScreen extends StatefulWidget {
  const StartScreen({super.key});

  @override
  State<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen> {
  Map<String, dynamic>? profile;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('calsnap_profile');

    if (!mounted) return;

    setState(() {
      if (saved != null) {
        profile = Map<String, dynamic>.from(jsonDecode(saved));
      }
      loading = false;
    });
  }

  Future<void> saveProfile(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('calsnap_profile', jsonEncode(data));

    if (!mounted) return;
    setState(() => profile = data);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('calsnap_profile');

    if (!mounted) return;
    setState(() => profile = null);
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: green)),
      );
    }

    if (profile == null) {
      return ProfileForm(onSave: saveProfile);
    }

    return HomeScreen(
      profile: profile!,
      onLogout: logout,
      onSaveProfile: saveProfile,
    );
  }
}

// ------------------------------------------------------------
// PROFILE FORM
// ------------------------------------------------------------

class ProfileForm extends StatefulWidget {
  final Function(Map<String, dynamic>) onSave;
  final Map<String, dynamic>? existing;

  const ProfileForm({
    super.key,
    required this.onSave,
    this.existing,
  });

  @override
  State<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<ProfileForm> {
  final formKey = GlobalKey<FormState>();

  late final TextEditingController name;
  late final TextEditingController age;
  late final TextEditingController height;
  late final TextEditingController weight;
  late final TextEditingController targetWeight;
  late final TextEditingController allergies;
  late final TextEditingController medical;
  late final TextEditingController otherNotes;

  String gender = 'Prefer not to say';
  String activity = 'Moderately active';
  String goal = 'Maintain weight';
  String diet = 'Non-Vegetarian';
  bool saving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.existing ?? {};

    name = TextEditingController(text: p['name'] ?? '');
    age = TextEditingController(text: p['age']?.toString() ?? '');
    height = TextEditingController(text: p['height']?.toString() ?? '');
    weight = TextEditingController(text: p['weight']?.toString() ?? '');
    targetWeight = TextEditingController(
      text: p['targetWeight']?.toString() ?? '',
    );
    allergies = TextEditingController(text: p['allergies'] ?? '');
    medical = TextEditingController(text: p['medical'] ?? '');
    otherNotes = TextEditingController(text: p['notes'] ?? '');

    gender = p['gender'] ?? gender;
    activity = p['activity'] ?? activity;
    goal = p['goal'] ?? goal;
    diet = p['diet'] ?? diet;
  }

  @override
  void dispose() {
    name.dispose();
    age.dispose();
    height.dispose();
    weight.dispose();
    targetWeight.dispose();
    allergies.dispose();
    medical.dispose();
    otherNotes.dispose();
    super.dispose();
  }

  void message(String value) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(value)),
    );
  }

  Widget field(
    String label,
    TextEditingController controller, {
    String? hint,
    TextInputType keyboard = TextInputType.text,
    bool required = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboard,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
        ),
        validator: (value) {
          if (required && (value == null || value.trim().isEmpty)) {
            return 'This field is required';
          }
          return null;
        },
      ),
    );
  }

  Widget dropdown(
    String label,
    String value,
    List<String> options,
    Function(String) onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: DropdownButtonFormField<String>(
        initialValue: value,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
        ),
        items: options.map((item) {
          return DropdownMenuItem(value: item, child: Text(item));
        }).toList(),
        onChanged: (value) {
          if (value != null) onChanged(value);
        },
      ),
    );
  }

  Future<void> submit() async {
    if (!formKey.currentState!.validate()) return;

    final ageValue = int.tryParse(age.text.trim());
    final heightValue = double.tryParse(height.text.trim());
    final weightValue = double.tryParse(weight.text.trim());
    final targetValue = double.tryParse(targetWeight.text.trim());

    if (ageValue == null || ageValue < 13 || ageValue > 120) {
      message('Please enter a valid age (13–120).');
      return;
    }

    if (heightValue == null || heightValue < 80 || heightValue > 250) {
      message('Please enter a valid height in cm.');
      return;
    }

    if (weightValue == null || weightValue < 20 || weightValue > 400) {
      message('Please enter a valid weight in kg.');
      return;
    }

    if (targetValue == null || targetValue < 20 || targetValue > 400) {
      message('Please enter a valid target weight in kg.');
      return;
    }

    setState(() => saving = true);

    final data = {
      'name': name.text.trim(),
      'age': ageValue,
      'gender': gender,
      'height': heightValue,
      'weight': weightValue,
      'targetWeight': targetValue,
      'activity': activity,
      'goal': goal,
      'diet': diet,
      'allergies': allergies.text.trim(),
      'medical': medical.text.trim(),
      'notes': otherNotes.text.trim(),
    };

    await widget.onSave(data);

    if (mounted) setState(() => saving = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'CalSnap',
          style: TextStyle(fontWeight: FontWeight.bold, color: dark),
        ),
        backgroundColor: background,
      ),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Icon(Icons.eco_rounded, color: green, size: 48),
            const SizedBox(height: 12),
            Text(
              widget.existing == null
                  ? 'Create Your Profile'
                  : 'Edit Your Profile',
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: dark,
              ),
            ),
            const SizedBox(height: 7),
            const Text(
              'Personalize your health and nutrition journey.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 25),
            const Text(
              'PERSONAL INFORMATION',
              style: TextStyle(color: green, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 13),
            field('Full Name', name, required: true),
            field('Age', age,
                keyboard: TextInputType.number, required: true),
            dropdown(
              'Gender',
              gender,
              ['Male', 'Female', 'Other', 'Prefer not to say'],
              (v) => setState(() => gender = v),
            ),
            field(
              'Height (cm)',
              height,
              keyboard: TextInputType.number,
              required: true,
            ),
            field(
              'Current Weight (kg)',
              weight,
              keyboard: const TextInputType.numberWithOptions(decimal: true),
              required: true,
            ),
            field(
              'Target Weight (kg)',
              targetWeight,
              keyboard: const TextInputType.numberWithOptions(decimal: true),
              required: true,
            ),
            const SizedBox(height: 12),
            const Text(
              'FITNESS DETAILS',
              style: TextStyle(color: green, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 13),
            dropdown(
              'Activity Level',
              activity,
              [
                'Sedentary',
                'Lightly active',
                'Moderately active',
                'Very active',
                'Extra active',
              ],
              (v) => setState(() => activity = v),
            ),
            dropdown(
              'Fitness Goal',
              goal,
              ['Lose weight', 'Maintain weight', 'Gain weight'],
              (v) => setState(() => goal = v),
            ),
            dropdown(
              'Dietary Preference',
              diet,
              [
                'Non-Vegetarian',
                'Vegetarian',
                'Vegan',
                'Pescatarian',
                'Other',
              ],
              (v) => setState(() => diet = v),
            ),
            const SizedBox(height: 12),
            const Text(
              'HEALTH INFORMATION',
              style: TextStyle(color: green, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Optional. Only enter information you are comfortable storing on this device.',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 13),
            field('Food Allergies', allergies),
            field('Medical Conditions', medical),
            field('Other Health Notes', otherNotes),
            const SizedBox(height: 10),
            SizedBox(
              height: 54,
              child: ElevatedButton(
                onPressed: saving ? null : submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: green,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: saving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                        widget.existing == null
                            ? 'Save Profile & Continue'
                            : 'Update Profile',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------
// HOME SCREEN
// ------------------------------------------------------------

class HomeScreen extends StatefulWidget {
  final Map<String, dynamic> profile;
  final VoidCallback onLogout;
  final Function(Map<String, dynamic>) onSaveProfile;

  const HomeScreen({
    super.key,
    required this.profile,
    required this.onLogout,
    required this.onSaveProfile,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  int selectedTab = 0;
  List<Map<String, dynamic>> meals = [];
  bool diaryLoading = true;

  late final AnimationController tickerController;
  final ImagePicker imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();

    tickerController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 22),
    )..repeat();

    loadMeals();
  }

  @override
  void dispose() {
    tickerController.dispose();
    super.dispose();
  }

  Future<void> loadMeals() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('calsnap_food_diary');

    if (!mounted) return;

    setState(() {
      if (saved != null) {
        final decoded = jsonDecode(saved) as List;
        meals = decoded
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
      }
      diaryLoading = false;
    });
  }

  Future<void> saveMeals() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('calsnap_food_diary', jsonEncode(meals));
  }

  int number(dynamic value) {
    if (value is num) return value.round();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  double decimal(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  bool isToday(Map<String, dynamic> meal) {
    final date = DateTime.tryParse(meal['logged_at']?.toString() ?? '');
    if (date == null) return false;

    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  int get consumedCalories => meals
      .where(isToday)
      .fold(0, (sum, meal) => sum + number(meal['calories_kcal']));

  int get dailyGoal {
    if (widget.profile['goal'] == 'Lose weight') return 1800;
    if (widget.profile['goal'] == 'Gain weight') return 2500;
    return 2200;
  }

  Future<void> addMealToDiary(Map<String, dynamic> result) async {
    final meal = Map<String, dynamic>.from(result);
    meal['logged_at'] ??= DateTime.now().toIso8601String();

    setState(() => meals.insert(0, meal));
    await saveMeals();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${meal['food_name'] ?? 'Food'} added to your diary!'),
      ),
    );
  }

  Future<void> openScanner() async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (_) => const FoodScannerScreen()),
    );
    if (result == null || !mounted) return;
    await addMealToDiary(result);
  }

  Future<void> openBarcodeScanner() async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (_) => const BarcodeScannerScreen()),
    );
    if (result == null || !mounted) return;
    await addMealToDiary(result);
  }

  Future<void> openOfflineFood() async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (_) => const OfflineFoodScreen()),
    );
    if (result == null || !mounted) return;
    await addMealToDiary(result);
  }

  Future<void> deleteMeal(int index) async {
    setState(() => meals.removeAt(index));
    await saveMeals();
  }

  Future<void> chooseProfilePhoto() async {
    try {
      final picked = await imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1000,
      );

      if (picked == null || !mounted) return;

      final updated = Map<String, dynamic>.from(widget.profile);
      updated['photoPath'] = picked.path;

      await widget.onSaveProfile(updated);
      setState(() {});
    } catch (e) {
      if (!mounted) return;
      message('Could not select photo: $e');
    }
  }

  Future<void> removeProfilePhoto() async {
    final updated = Map<String, dynamic>.from(widget.profile);
    updated.remove('photoPath');
    await widget.onSaveProfile(updated);
    if (mounted) setState(() {});
  }

  void message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  void showPremium() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PremiumScreen()),
    );
  }

  Widget profileAvatar({double radius = 23}) {
    final path = widget.profile['photoPath']?.toString();

    return CircleAvatar(
      radius: radius,
      backgroundColor: lightGreen,
      backgroundImage: path != null && File(path).existsSync()
          ? FileImage(File(path))
          : null,
      child: path == null || !File(path).existsSync()
          ? Icon(Icons.person, color: green, size: radius * 1.15)
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      homePage(),
      historyPage(),
      progressPage(),
      profilePage(),
    ];

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: selectedTab,
          children: pages,
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedTab,
        onDestinationSelected: (index) {
          setState(() => selectedTab = index);
        },
        backgroundColor: Colors.white,
        indicatorColor: lightGreen,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: green),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.history),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            label: 'Progress',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------------
  // CONTINUOUSLY MOVING FOOD CATEGORY TICKER
  // ----------------------------------------------------------

  Widget foodTicker() {
    const items = [
      '🍕  Pizza',
      '🍚  Rice & Meals',
      '🥑  Healthy Bowls',
      '🥗  Fresh Salads',
      '🍲  Soups',
      '🍓  Fruits',
      '🥚  Protein Foods',
    ];

    return ClipRect(
      child: SizedBox(
        height: 66,
        child: AnimatedBuilder(
          animation: tickerController,
          builder: (context, child) {
            return LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final offset = tickerController.value * width;

                return Stack(
                  children: [
                    Positioned(
                      left: -offset,
                      top: 0,
                      bottom: 0,
                      child: Row(
                        children: [
                          ...items.map((item) => tickerChip(item)),
                          ...items.map((item) => tickerChip(item)),
                          ...items.map((item) => tickerChip(item)),
                        ],
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget tickerChip(String label) {
    return Container(
      margin: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF18382B),
        border: Border.all(color: const Color(0xFF315D47)),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // ----------------------------------------------------------
  // HOME PAGE
  // ----------------------------------------------------------

  Widget homePage() {
    final progress = (consumedCalories / dailyGoal).clamp(0.0, 1.0);
    final remaining = (dailyGoal - consumedCalories).clamp(0, dailyGoal);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      children: [
        Row(
          children: [
            Container(
              width: 43,
              height: 43,
              decoration: BoxDecoration(
                color: lightGreen,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.eco_rounded, color: green, size: 28),
            ),
            const SizedBox(width: 10),
            const Text(
              'CalSnap',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.w900,
                color: dark,
                letterSpacing: -0.8,
              ),
            ),
            const Spacer(),
            IconButton(
              onPressed: () => message('You are all caught up!'),
              icon: const Icon(Icons.notifications_none_rounded, color: dark),
            ),
            GestureDetector(
              onTap: () => setState(() => selectedTab = 3),
              child: profileAvatar(radius: 22),
            ),
          ],
        ),

        const SizedBox(height: 25),

        Text(
          'Hello, ${widget.profile['name']} 👋',
          style: const TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.w800,
            color: dark,
            letterSpacing: -0.7,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Make every bite count.',
          style: TextStyle(color: Colors.grey, fontSize: 15),
        ),

        const SizedBox(height: 22),

        // PREMIUM DAILY OVERVIEW CARD
        Container(
          padding: const EdgeInsets.all(21),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF173D2E), Color(0xFF10271E)],
            ),
            borderRadius: BorderRadius.circular(27),
            boxShadow: [
              BoxShadow(
                color: dark.withValues(alpha: 0.12),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'DAILY OVERVIEW',
                          style: TextStyle(
                            color: mint,
                            fontSize: 11,
                            letterSpacing: 2,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Your calorie budget',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => setState(() => selectedTab = 3),
                    child: const Text(
                      'My goals',
                      style: TextStyle(color: mint),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  SizedBox(
                    width: 125,
                    height: 125,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 120,
                          height: 120,
                          child: CircularProgressIndicator(
                            value: progress.toDouble(),
                            strokeWidth: 10,
                            backgroundColor: Colors.white12,
                            valueColor:
                                const AlwaysStoppedAnimation(mint),
                          ),
                        ),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '$remaining',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 27,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Text(
                              'kcal left',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$consumedCalories',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 34,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const Text(
                          'Calories consumed',
                          style: TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 9),
                        Text(
                          'Daily goal: $dailyGoal kcal',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: progress.toDouble(),
                            minHeight: 8,
                            backgroundColor: Colors.white12,
                            valueColor:
                                const AlwaysStoppedAnimation(mint),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 21),
              Row(
                children: [
                  macroCard('Protein', todayMacro('protein_g'), 'g'),
                  const SizedBox(width: 9),
                  macroCard('Carbs', todayMacro('carbs_g'), 'g'),
                  const SizedBox(width: 9),
                  macroCard('Fat', todayMacro('fat_g'), 'g'),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // MOVING CATEGORY LINE
        foodTicker(),

        const SizedBox(height: 19),

        // SCANNER SECTION
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFE5EEE8)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'YOUR FOOD, UNDERSTOOD',
                style: TextStyle(
                  color: green,
                  fontSize: 11,
                  letterSpacing: 1.7,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 7),
              const Text(
                'What are you eating today?',
                style: TextStyle(
                  color: dark,
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Track your meals in seconds with smart food tools.',
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
              const SizedBox(height: 18),
              scannerButton(
                'AI Photo Scanner',
                'Estimate food nutrition from a photo',
                Icons.camera_alt_outlined,
                openScanner,
                filled: true,
              ),
              const SizedBox(height: 10),
              scannerButton(
                'Scan Product Barcode',
                'Check packaged food nutrition',
                Icons.qr_code_scanner_rounded,
                openBarcodeScanner,
              ),
              const SizedBox(height: 10),
              scannerButton(
                'Offline Food Database',
                'Browse common foods anytime',
                Icons.restaurant_menu_rounded,
                openOfflineFood,
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // PREMIUM UPGRADE CARD
        GestureDetector(
          onTap: showPremium,
          child: Container(
            padding: const EdgeInsets.all(21),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF193C2D), Color(0xFF285D43)],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              children: [
                Container(
                  width: 49,
                  height: 49,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Icon(
                    Icons.workspace_premium_rounded,
                    color: mint,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Meet CalSnap Premium',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Unlock more ways to reach your goals.',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios,
                    color: mint, size: 17),
              ],
            ),
          ),
        ),

        const SizedBox(height: 23),

        Row(
          children: [
            const Expanded(
              child: Text(
                'Your health snapshot',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: dark,
                ),
              ),
            ),
            TextButton(
              onPressed: () => setState(() => selectedTab = 2),
              child: const Text('View progress'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: infoCard(
                'Current weight',
                '${widget.profile['weight']} kg',
                Icons.monitor_weight_outlined,
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: infoCard(
                'Target weight',
                '${widget.profile['targetWeight']} kg',
                Icons.flag_outlined,
              ),
            ),
          ],
        ),
      ],
    );
  }

  double todayMacro(String key) {
    return meals
        .where(isToday)
        .fold<double>(0, (sum, meal) => sum + decimal(meal[key]));
  }

  Widget macroCard(String title, double value, String unit) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 5),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          children: [
            Text(
              '${value.toStringAsFixed(0)}$unit',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget scannerButton(
    String title,
    String subtitle,
    IconData icon,
    VoidCallback onTap, {
    bool filled = false,
  }) {
    return Material(
      color: filled ? green : background,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        borderRadius: BorderRadius.circular(17),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Row(
            children: [
              Container(
                width: 41,
                height: 41,
                decoration: BoxDecoration(
                  color: filled ? Colors.white24 : lightGreen,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  icon,
                  color: filled ? Colors.white : green,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: filled ? Colors.white : dark,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: filled ? Colors.white70 : Colors.grey,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 15,
                color: filled ? Colors.white : green,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ----------------------------------------------------------
  // HISTORY
  // ----------------------------------------------------------

  Widget historyPage() {
    if (diaryLoading) {
      return const Center(
        child: CircularProgressIndicator(color: green),
      );
    }

    if (meals.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history, color: green, size: 55),
            SizedBox(height: 12),
            Text(
              'Food History',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: dark,
              ),
            ),
            SizedBox(height: 7),
            Text(
              'Your scanned meals will appear here.',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Food History',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
            color: dark,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '${meals.length} saved meal(s)',
          style: const TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 15),
        ...List.generate(meals.length, (index) {
          final meal = meals[index];
          final date = DateTime.tryParse(
            meal['logged_at']?.toString() ?? '',
          );

          return Card(
            color: Colors.white,
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: lightGreen,
                child: Icon(Icons.restaurant, color: green),
              ),
              title: Text(
                meal['food_name']?.toString() ?? 'Food',
                style: const TextStyle(
                  color: dark,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(
                '${number(meal['calories_kcal'])} kcal'
                ' • P ${decimal(meal['protein_g']).toStringAsFixed(1)}g'
                ' • C ${decimal(meal['carbs_g']).toStringAsFixed(1)}g'
                ' • F ${decimal(meal['fat_g']).toStringAsFixed(1)}g'
                '${date == null ? '' : '\n${date.toLocal()}'}',
              ),
              isThreeLine: true,
              trailing: IconButton(
                tooltip: 'Delete meal',
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                onPressed: () => deleteMeal(index),
              ),
            ),
          );
        }),
      ],
    );
  }

  // ----------------------------------------------------------
  // PROGRESS
  // ----------------------------------------------------------

  Widget progressPage() {
    final todayMeals = meals.where(isToday).toList();

    final protein = todayMeals.fold<double>(
      0,
      (sum, meal) => sum + decimal(meal['protein_g']),
    );
    final carbs = todayMeals.fold<double>(
      0,
      (sum, meal) => sum + decimal(meal['carbs_g']),
    );
    final fat = todayMeals.fold<double>(
      0,
      (sum, meal) => sum + decimal(meal['fat_g']),
    );

    return ListView(
      padding: const EdgeInsets.all(22),
      children: [
        const Text(
          'Your Progress',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
            color: dark,
          ),
        ),
        const SizedBox(height: 20),
        infoCard('Calories Today', '$consumedCalories kcal',
            Icons.local_fire_department),
        const SizedBox(height: 12),
        infoCard('Protein Today', '${protein.toStringAsFixed(1)} g',
            Icons.fitness_center),
        const SizedBox(height: 12),
        infoCard('Carbs Today', '${carbs.toStringAsFixed(1)} g',
            Icons.grain),
        const SizedBox(height: 12),
        infoCard('Fat Today', '${fat.toStringAsFixed(1)} g',
            Icons.water_drop_outlined),
        const SizedBox(height: 12),
        infoCard('Current Weight', '${widget.profile['weight']} kg',
            Icons.monitor_weight_outlined),
        const SizedBox(height: 12),
        infoCard('Target Weight', '${widget.profile['targetWeight']} kg',
            Icons.flag_outlined),
        const SizedBox(height: 12),
        infoCard('Fitness Goal', widget.profile['goal'].toString(),
            Icons.track_changes),
        const SizedBox(height: 12),
        infoCard('Activity Level', widget.profile['activity'].toString(),
            Icons.directions_walk),
      ],
    );
  }

  // ----------------------------------------------------------
  // PROFILE
  // ----------------------------------------------------------

  Widget profilePage() {
    final photoPath = widget.profile['photoPath']?.toString();
    final hasPhoto =
        photoPath != null && File(photoPath).existsSync();

    return ListView(
      padding: const EdgeInsets.all(22),
      children: [
        const Text(
          'Your Profile',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
            color: dark,
          ),
        ),
        const SizedBox(height: 22),
        Center(
          child: Stack(
            children: [
              CircleAvatar(
                radius: 52,
                backgroundColor: lightGreen,
                backgroundImage:
                    hasPhoto ? FileImage(File(photoPath!)) : null,
                child: !hasPhoto
                    ? const Icon(Icons.person, color: green, size: 55)
                    : null,
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Material(
                  color: green,
                  shape: const CircleBorder(),
                  child: IconButton(
                    onPressed: chooseProfilePhoto,
                    icon: const Icon(
                      Icons.camera_alt,
                      color: Colors.white,
                      size: 19,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 9),
        Center(
          child: TextButton(
            onPressed: chooseProfilePhoto,
            child: Text(hasPhoto ? 'Change photo' : 'Upload profile photo'),
          ),
        ),
        if (hasPhoto)
          Center(
            child: TextButton(
              onPressed: removeProfilePhoto,
              child: const Text(
                'Remove photo',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ),
        const SizedBox(height: 12),
        Center(
          child: Text(
            widget.profile['name'].toString(),
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: dark,
            ),
          ),
        ),
        const SizedBox(height: 24),
        profileItem('Age', '${widget.profile['age']} years'),
        profileItem('Gender', widget.profile['gender'].toString()),
        profileItem('Height', '${widget.profile['height']} cm'),
        profileItem('Weight', '${widget.profile['weight']} kg'),
        profileItem('Target Weight', '${widget.profile['targetWeight']} kg'),
        profileItem('Activity', widget.profile['activity'].toString()),
        profileItem('Goal', widget.profile['goal'].toString()),
        profileItem('Diet', widget.profile['diet'].toString()),
        profileItem('Allergies', widget.profile['allergies'].toString()),
        profileItem('Health Conditions', widget.profile['medical'].toString()),
        profileItem('Other Notes', widget.profile['notes'].toString()),
        const SizedBox(height: 18),
        ElevatedButton.icon(
          onPressed: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => EditProfileScreen(
                  profile: widget.profile,
                  onSave: widget.onSaveProfile,
                ),
              ),
            );
            if (mounted) setState(() {});
          },
          icon: const Icon(Icons.edit),
          label: const Text('Edit Profile'),
          style: ElevatedButton.styleFrom(
            backgroundColor: green,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.all(15),
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: showPremium,
          icon: const Icon(Icons.workspace_premium),
          label: const Text('Explore CalSnap Premium'),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () {
            showDialog(
              context: context,
              builder: (dialogContext) => AlertDialog(
                title: const Text('Reset Profile?'),
                content: const Text(
                  'Your saved profile will be removed from this device. '
                  'Your food diary will remain saved.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                      widget.onLogout();
                    },
                    child: const Text('Reset'),
                  ),
                ],
              ),
            );
          },
          icon: const Icon(Icons.logout),
          label: const Text('Reset Profile'),
        ),
      ],
    );
  }

  Widget infoCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFEAF0EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: green),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(color: Colors.grey, fontSize: 11),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: dark,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget profileItem(String title, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(title, style: const TextStyle(color: Colors.grey)),
          ),
          Flexible(
            child: Text(
              value.isEmpty ? 'Not provided' : value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: dark,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------
// PREMIUM SUBSCRIPTION SCREEN
// ------------------------------------------------------------

class PremiumScreen extends StatefulWidget {
  const PremiumScreen({super.key});

  @override
  State<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends State<PremiumScreen> {
  String selectedPlan = 'Annual';

  @override
  Widget build(BuildContext context) {
    final annual = selectedPlan == 'Annual';

    return Scaffold(
      backgroundColor: const Color(0xFF0B1711),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B1711),
        foregroundColor: Colors.white,
        title: const Text('CalSnap Premium'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF193C2D), Color(0xFF10271E)],
                ),
                borderRadius: BorderRadius.circular(27),
                border: Border.all(color: const Color(0xFF315D47)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'CALSNAP PREMIUM',
                    style: TextStyle(
                      color: mint,
                      letterSpacing: 2,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    'Your Nutrition.\nWithout Limits.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 31,
                      height: 1.15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Unlock powerful tools for your health journey.',
                    style: TextStyle(color: Colors.white70, fontSize: 15),
                  ),
                  const SizedBox(height: 27),
                  premiumFeature('Unlimited AI food scans'),
                  premiumFeature('Advanced macro tracking'),
                  premiumFeature('Full meal history'),
                  premiumFeature('Personalized nutrition tips'),
                  premiumFeature('Detailed progress insights'),
                  const SizedBox(height: 24),
                  planTile(
                    title: 'Annual Plan',
                    price: '\$59.99',
                    detail: '7-day free trial • Per year',
                    selected: annual,
                    onTap: () => setState(() => selectedPlan = 'Annual'),
                  ),
                  const SizedBox(height: 12),
                  planTile(
                    title: 'Monthly Plan',
                    price: '\$9.99',
                    detail: 'Flexible billing • Per month',
                    selected: !annual,
                    onTap: () => setState(() => selectedPlan = 'Monthly'),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Subscription checkout is not connected yet. '
                              'Google Play Billing integration is required.',
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: mint,
                        foregroundColor: dark,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: Text(
                        annual ? 'Continue with Free Trial' : 'Choose Monthly Plan',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Secure checkout will be available after Google Play payment integration.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white60,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget premiumFeature(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: mint, size: 21),
          const SizedBox(width: 11),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget planTile({
    required String title,
    required String price,
    required String detail,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFF244734)
              : const Color(0xFF15291D),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? mint : const Color(0xFF31503C),
            width: selected ? 2.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
              color: selected ? mint : Colors.white54,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    detail,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              price,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------
// EDIT PROFILE
// ------------------------------------------------------------

class EditProfileScreen extends StatelessWidget {
  final Map<String, dynamic> profile;
  final Function(Map<String, dynamic>) onSave;

  const EditProfileScreen({
    super.key,
    required this.profile,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ProfileForm(
        existing: profile,
        onSave: (data) async {
          data['photoPath'] = profile['photoPath'];
          await onSave(data);
          if (context.mounted) Navigator.pop(context);
        },
      ),
    );
  }
}

