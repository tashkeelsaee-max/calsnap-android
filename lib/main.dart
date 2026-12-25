
import 'package:flutter/material.dart';

void main() {
  runApp(const CalSnapApp());
}

const Color green = Color(0xFF16A477);
const Color dark = Color(0xFF172B25);
const Color lightGreen = Color(0xFFE9F7F1);
const Color background = Color(0xFFF7FAF8);

class CalSnapApp extends StatelessWidget {
  const CalSnapApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CalSnap',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: background,
        colorScheme: ColorScheme.fromSeed(seedColor: green),
        fontFamily: 'Roboto',
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedTab = 0;
  int consumedCalories = 1250;
  final int dailyGoal = 2200;

  final List<Map<String, dynamic>> categories = [
    {'name': 'Fruits', 'emoji': '🍎'},
    {'name': 'Salads', 'emoji': '🥗'},
    {'name': 'Drinks', 'emoji': '🥤'},
    {'name': 'Chocolate', 'emoji': '🍫'},
    {'name': 'Fast Food', 'emoji': '🍔'},
    {'name': 'Pizza', 'emoji': '🍕'},
    {'name': 'Rice & Meals', 'emoji': '🍚'},
    {'name': 'Healthy Bowls', 'emoji': '🥙'},
    {'name': 'Noodles', 'emoji': '🍜'},
    {'name': 'Sandwiches', 'emoji': '🥪'},
    {'name': 'Breakfast', 'emoji': '🥞'},
    {'name': 'Desserts', 'emoji': '🍰'},
    {'name': 'Protein Foods', 'emoji': '🥚'},
  ];

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: selectedTab,
          children: [
            homePage(),
            simplePage('Food History', Icons.history),
            simplePage('Your Progress', Icons.insights),
            simplePage('Your Profile', Icons.person_outline),
          ],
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
    double progress = (consumedCalories / dailyGoal).clamp(0.0, 1.0).toDouble();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 46,
                width: 46,
                decoration: BoxDecoration(
                  color: lightGreen,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.eco_rounded,
                  color: green,
                  size: 28,
                ),
              ),
              const SizedBox(width: 11),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'CalSnap',
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w900,
                      color: dark,
                    ),
                  ),
                  Text(
                    'Eat smart. Live healthy.',
                    style: TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ),
              const Spacer(),
              IconButton(
                onPressed: () => showMessage('No new notifications'),
                icon: const Icon(Icons.notifications_none_rounded, size: 27),
              ),
              CircleAvatar(
                backgroundColor: lightGreen,
                child: const Icon(Icons.person, color: green),
              ),
            ],
          ),

          const SizedBox(height: 27),

          const Text(
            'Hello, Food Lover!',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: dark,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Track your meals and reach your goals.',
            style: TextStyle(color: Colors.grey, fontSize: 13),
          ),

          const SizedBox(height: 22),

          calorieCard(progress),

          const SizedBox(height: 25),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Explore Food',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: dark,
                ),
              ),
              TextButton(
                onPressed: () => showMessage('All food categories'),
                child: const Text('See all'),
              ),
            ],
          ),

          const SizedBox(height: 8),

          SizedBox(
            height: 102,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final item = categories[index];
                return GestureDetector(
                  onTap: () => showMessage(
                    '${item['name']} selected',
                  ),
                  child: Container(
                    width: 82,
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(17),
                      border: Border.all(color: const Color(0xFFEDF1EE)),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          item['emoji'],
                          style: const TextStyle(fontSize: 27),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          item['name'],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 25),

          const Text(
            'Scan Your Food',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: dark,
            ),
          ),

          const SizedBox(height: 12),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF173D30), Color(0xFF16A477)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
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
                  'Take a food photo and discover its calories.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => showMessage(
                          'Camera scanning will be connected next.',
                        ),
                        icon: const Icon(Icons.camera_alt_outlined),
                        label: const Text('Scan Food'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: green,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: IconButton(
                        onPressed: () => showMessage(
                          'Gallery selection will be connected next.',
                        ),
                        icon: const Icon(
                          Icons.photo_library_outlined,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Today’s Meals',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: dark,
                ),
              ),
              TextButton(
                onPressed: () => setState(() => selectedTab = 1),
                child: const Text('View all'),
              ),
            ],
          ),

          mealTile(
            Icons.free_breakfast,
            'Breakfast',
            'Oatmeal & Banana',
            '320 kcal',
            Colors.orange,
          ),
          mealTile(
            Icons.lunch_dining,
            'Lunch',
            'Chicken Rice Bowl',
            '580 kcal',
            green,
          ),
          mealTile(
            Icons.apple,
            'Snack',
            'Fresh Apple',
            '95 kcal',
            Colors.redAccent,
          ),

          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget calorieCard(double progress) {
    return Container(
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(23),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.local_fire_department, color: Colors.deepOrange),
              SizedBox(width: 7),
              Text(
                'Daily Calories',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: dark,
                ),
              ),
              Spacer(),
              Text(
                'Today',
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 19),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$consumedCalories',
                style: const TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  color: dark,
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(bottom: 6, left: 5),
                child: Text(
                  'kcal eaten',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ),
              const Spacer(),
              Text(
                '${dailyGoal - consumedCalories > 0 ? dailyGoal - consumedCalories : 0} left',
                style: const TextStyle(
                  color: green,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: lightGreen,
              valueColor: const AlwaysStoppedAnimation(green),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Daily goal: $dailyGoal kcal',
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget mealTile(
    IconData icon,
    String category,
    String name,
    String calories,
    Color color,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        children: [
          Container(
            height: 45,
            width: 45,
            decoration: BoxDecoration(
              color: color.withAlpha(22),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  name,
                  style: const TextStyle(
                    color: dark,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Text(
            calories,
            style: const TextStyle(
              color: green,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget simplePage(String title, IconData icon) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 65, color: green),
          const SizedBox(height: 15),
          Text(
            title,
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: dark,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Your CalSnap experience is coming together.',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
