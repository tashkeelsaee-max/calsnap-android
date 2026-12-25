
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'food_scanner_screen.dart';
import 'barcode_scanner_screen.dart';
import 'offline_food_screen.dart';

const Color green = Color(0xFF16A477);
const Color dark = Color(0xFF172B25);
const Color lightGreen = Color(0xFFE9F7F1);
const Color background = Color(0xFFF7FAF8);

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

  void message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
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
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboard,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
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
      padding: const EdgeInsets.only(bottom: 15),
      child: DropdownButtonFormField<String>(
        initialValue: value,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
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
              'Tell us about yourself to personalize your health journey.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 25),
            const Text(
              'PERSONAL INFORMATION',
              style: TextStyle(color: green, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 13),
            field('Full Name', name, required: true),
            field(
              'Age',
              age,
              keyboard: TextInputType.number,
              required: true,
            ),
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
            const SizedBox(height: 6),
            const Text(
              'Optional. Only enter information you are comfortable storing on this device.',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 13),
            field('Food Allergies', allergies, hint: 'Example: Peanuts, milk'),
            field('Medical Conditions', medical, hint: 'Optional'),
            field('Other Health Notes', otherNotes, hint: 'Optional'),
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

class _HomeScreenState extends State<HomeScreen> {
  int selectedTab = 0;
  List<Map<String, dynamic>> meals = [];
  bool diaryLoading = true;

  @override
  void initState() {
    super.initState();
    loadMeals();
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

  int get consumedCalories {
    return meals
        .where(isToday)
        .fold(0, (sum, meal) => sum + number(meal['calories_kcal']));
  }

  int get dailyGoal {
    final goal = widget.profile['goal'];
    if (goal == 'Lose weight') return 1800;
    if (goal == 'Gain weight') return 2500;
    return 2200;
  }

  Future<void> addMealToDiary(Map<String, dynamic> result) async {
    final meal = Map<String, dynamic>.from(result);
    meal['logged_at'] ??= DateTime.now().toIso8601String();

    setState(() {
      meals.insert(0, meal);
    });

    await saveMeals();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${meal['food_name'] ?? 'Food'} added to your diary!',
        ),
      ),
    );
  }

  Future<void> openScanner() async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => const FoodScannerScreen(),
      ),
    );

    if (result == null || !mounted) return;
    await addMealToDiary(result);
  }

  Future<void> openBarcodeScanner() async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => const BarcodeScannerScreen(),
      ),
    );

    if (result == null || !mounted) return;
    await addMealToDiary(result);
  }

  // Third scanner: Offline Food Database.
  Future<void> openOfflineFood() async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => const OfflineFoodScreen(),
      ),
    );

    if (result == null || !mounted) return;
    await addMealToDiary(result);
  }

  Future<void> deleteMeal(int index) async {
    setState(() => meals.removeAt(index));
    await saveMeals();
  }

  void message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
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

  Widget homePage() {
    final progress = (consumedCalories / dailyGoal).clamp(0.0, 1.0);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 15, 20, 25),
      children: [
        Row(
          children: [
            const Icon(Icons.eco_rounded, color: green, size: 38),
            const SizedBox(width: 10),
            const Text(
              'CalSnap',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: dark,
              ),
            ),
            const Spacer(),
            IconButton(
              onPressed: () => message('No new notifications'),
              icon: const Icon(Icons.notifications_none),
            ),
            const CircleAvatar(
              backgroundColor: lightGreen,
              child: Icon(Icons.person, color: green),
            ),
          ],
        ),
        const SizedBox(height: 25),
        Text(
          'Hello, ${widget.profile['name']}!',
          style: const TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
            color: dark,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Track your meals and reach your goals.',
          style: TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(23),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.local_fire_department, color: Colors.deepOrange),
                  SizedBox(width: 8),
                  Text(
                    'Daily Calories',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                      color: dark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Text(
                    '$consumedCalories',
                    style: const TextStyle(
                      fontSize: 35,
                      fontWeight: FontWeight.w900,
                      color: dark,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'kcal eaten',
                    style: TextStyle(color: Colors.grey),
                  ),
                  const Spacer(),
                  Text(
                    '${(dailyGoal - consumedCalories).clamp(0, dailyGoal)} left',
                    style: const TextStyle(
                      color: green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 13),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: LinearProgressIndicator(
                  value: progress.toDouble(),
                  minHeight: 10,
                  backgroundColor: lightGreen,
                  valueColor: const AlwaysStoppedAnimation(green),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Daily goal: $dailyGoal kcal',
                style: const TextStyle(color: Colors.grey),
              ),
              if (diaryLoading)
                const Padding(
                  padding: EdgeInsets.only(top: 10),
                  child: LinearProgressIndicator(),
                ),
            ],
          ),
        ),
        const SizedBox(height: 25),
        const Text(
          'Scan Your Food',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: dark,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF173D30), green],
            ),
            borderRadius: BorderRadius.circular(23),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Know what you eat.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 7),
              const Text(
                'Choose how you want to track your food.',
                style: TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 17),

              // AI PHOTO SCANNER
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: openScanner,
                  icon: const Icon(Icons.camera_alt_outlined),
                  label: const Text('AI Photo Scanner'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: green,
                    padding: const EdgeInsets.all(14),
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // BARCODE SCANNER
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: openBarcodeScanner,
                  icon: const Icon(Icons.qr_code_scanner),
                  label: const Text('Scan Product Barcode'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white),
                    padding: const EdgeInsets.all(14),
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // OFFLINE FOOD DATABASE
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: openOfflineFood,
                  icon: const Icon(Icons.restaurant_menu),
                  label: const Text('Offline Food Database'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white),
                    padding: const EdgeInsets.all(14),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 25),
        const Text(
          'Your Health Snapshot',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: dark,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: infoCard(
                'Current Weight',
                '${widget.profile['weight']} kg',
                Icons.monitor_weight_outlined,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: infoCard(
                'Target Weight',
                '${widget.profile['targetWeight']} kg',
                Icons.flag_outlined,
              ),
            ),
          ],
        ),
      ],
    );
  }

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
        infoCard(
          'Calories Today',
          '$consumedCalories kcal',
          Icons.local_fire_department,
        ),
        const SizedBox(height: 12),
        infoCard(
          'Protein Today',
          '${protein.toStringAsFixed(1)} g',
          Icons.fitness_center,
        ),
        const SizedBox(height: 12),
        infoCard(
          'Carbs Today',
          '${carbs.toStringAsFixed(1)} g',
          Icons.grain,
        ),
        const SizedBox(height: 12),
        infoCard(
          'Fat Today',
          '${fat.toStringAsFixed(1)} g',
          Icons.water_drop_outlined,
        ),
        const SizedBox(height: 12),
        infoCard(
          'Current Weight',
          '${widget.profile['weight']} kg',
          Icons.monitor_weight_outlined,
        ),
        const SizedBox(height: 12),
        infoCard(
          'Target Weight',
          '${widget.profile['targetWeight']} kg',
          Icons.flag_outlined,
        ),
        const SizedBox(height: 12),
        infoCard(
          'Fitness Goal',
          widget.profile['goal'].toString(),
          Icons.track_changes,
        ),
        const SizedBox(height: 12),
        infoCard(
          'Activity Level',
          widget.profile['activity'].toString(),
          Icons.directions_walk,
        ),
      ],
    );
  }

  Widget profilePage() {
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
        const SizedBox(height: 20),
        const CircleAvatar(
          radius: 38,
          backgroundColor: lightGreen,
          child: Icon(Icons.person, color: green, size: 42),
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
        const SizedBox(height: 25),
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
        const SizedBox(height: 20),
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
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
            child: Text(
              title,
              style: const TextStyle(color: Colors.grey),
            ),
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
          await onSave(data);
          if (context.mounted) Navigator.pop(context);
        },
      ),
    );
  }
}
