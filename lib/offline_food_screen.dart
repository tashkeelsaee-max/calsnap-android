import 'package:flutter/material.dart';

const Color foodGreen = Color(0xFF16A477);
const Color foodDark = Color(0xFF172B25);

class OfflineFoodScreen extends StatefulWidget {
  const OfflineFoodScreen({super.key});

  @override
  State<OfflineFoodScreen> createState() => _OfflineFoodScreenState();
}

class _OfflineFoodScreenState extends State<OfflineFoodScreen> {
  final TextEditingController searchController = TextEditingController();
  final TextEditingController gramsController =
      TextEditingController(text: '100');

  String search = '';
  Map<String, dynamic>? selectedFood;

  final List<Map<String, dynamic>> foods = [
    {'name': 'Apple', 'calories': 52, 'protein': 0.3, 'carbs': 13.8, 'fat': 0.2},
    {'name': 'Banana', 'calories': 89, 'protein': 1.1, 'carbs': 22.8, 'fat': 0.3},
    {'name': 'Orange', 'calories': 47, 'protein': 0.9, 'carbs': 11.8, 'fat': 0.1},
    {'name': 'Mango', 'calories': 60, 'protein': 0.8, 'carbs': 15.0, 'fat': 0.4},
    {'name': 'Grapes', 'calories': 69, 'protein': 0.7, 'carbs': 18.1, 'fat': 0.2},
    {'name': 'Egg', 'calories': 155, 'protein': 13.0, 'carbs': 1.1, 'fat': 11.0},
    {'name': 'Chicken Breast', 'calories': 165, 'protein': 31.0, 'carbs': 0.0, 'fat': 3.6},
    {'name': 'Cooked Rice', 'calories': 130, 'protein': 2.7, 'carbs': 28.2, 'fat': 0.3},
    {'name': 'White Bread', 'calories': 265, 'protein': 9.0, 'carbs': 49.0, 'fat': 3.2},
    {'name': 'Whole Milk', 'calories': 61, 'protein': 3.2, 'carbs': 4.8, 'fat': 3.3},
    {'name': 'Yogurt', 'calories': 61, 'protein': 3.5, 'carbs': 4.7, 'fat': 3.3},
    {'name': 'Potato', 'calories': 87, 'protein': 1.9, 'carbs': 20.1, 'fat': 0.1},
    {'name': 'Tomato', 'calories': 18, 'protein': 0.9, 'carbs': 3.9, 'fat': 0.2},
    {'name': 'Cucumber', 'calories': 15, 'protein': 0.7, 'carbs': 3.6, 'fat': 0.1},
    {'name': 'Almonds', 'calories': 579, 'protein': 21.2, 'carbs': 21.6, 'fat': 49.9},
    {'name': 'Roti', 'calories': 297, 'protein': 9.0, 'carbs': 55.0, 'fat': 4.0},
    {'name': 'Chapati', 'calories': 297, 'protein': 9.0, 'carbs': 55.0, 'fat': 4.0},
    {'name': 'Daal', 'calories': 116, 'protein': 9.0, 'carbs': 20.1, 'fat': 0.4},
    {'name': 'Chicken Biryani', 'calories': 180, 'protein': 9.0, 'carbs': 22.0, 'fat': 6.0},
    {'name': 'Beef', 'calories': 250, 'protein': 26.0, 'carbs': 0.0, 'fat': 15.0},
    {'name': 'Fish', 'calories': 120, 'protein': 22.0, 'carbs': 0.0, 'fat': 3.0},
    {'name': 'Oats', 'calories': 389, 'protein': 16.9, 'carbs': 66.3, 'fat': 6.9},
  ];

  @override
  void dispose() {
    searchController.dispose();
    gramsController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get filteredFoods {
    return foods.where((food) {
      return food['name']
          .toString()
          .toLowerCase()
          .contains(search.toLowerCase());
    }).toList();
  }

  double get grams {
    return double.tryParse(gramsController.text.trim()) ?? 0;
  }

  double nutrition(String key) {
    if (selectedFood == null || grams <= 0) return 0;
    return (selectedFood![key] as num).toDouble() * grams / 100;
  }

  void addFood() {
    if (selectedFood == null || grams <= 0 || grams > 5000) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid serving size (1–5000 g).')),
      );
      return;
    }

    Navigator.pop(context, {
      'food_name': selectedFood!['name'],
      'portion': '${grams.toStringAsFixed(0)} g',
      'calories_kcal': nutrition('calories').round(),
      'protein_g': nutrition('protein'),
      'carbs_g': nutrition('carbs'),
      'fat_g': nutrition('fat'),
      'fiber_g': 0.0,
      'confidence': 1.0,
      'notes': 'Offline food database estimate. Check portion and nutrition.',
      'logged_at': DateTime.now().toIso8601String(),
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Offline Food Database',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: searchController,
              onChanged: (value) {
                setState(() {
                  search = value;
                  selectedFood = null;
                });
              },
              decoration: InputDecoration(
                hintText: 'Search apple, roti, rice, chicken...',
                prefixIcon: const Icon(Icons.search, color: foodGreen),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: selectedFood == null
                ? ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      const Text(
                        'Available Foods',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: foodDark,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...filteredFoods.map(
                        (food) => Card(
                          color: Colors.white,
                          child: ListTile(
                            leading: const CircleAvatar(
                              backgroundColor: Color(0xFFE9F7F1),
                              child: Icon(
                                Icons.restaurant,
                                color: foodGreen,
                              ),
                            ),
                            title: Text(
                              food['name'].toString(),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              '${food['calories']} kcal per 100 g',
                            ),
                            trailing: const Icon(
                              Icons.arrow_forward_ios,
                              size: 16,
                            ),
                            onTap: () {
                              setState(() {
                                selectedFood = food;
                                gramsController.text = '100';
                              });
                            },
                          ),
                        ),
                      ),
                      if (filteredFoods.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(25),
                          child: Text(
                            'No food found. Try another name.',
                            textAlign: TextAlign.center,
                          ),
                        ),
                    ],
                  )
                : ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      Icon(
                        Icons.restaurant_menu,
                        size: 65,
                        color: foodGreen,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        selectedFood!['name'].toString(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                          color: foodDark,
                        ),
                      ),
                      const SizedBox(height: 22),
                      const Text(
                        'Serving Size (grams)',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: gramsController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          suffixText: 'grams',
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      nutritionCard(
                        'Calories',
                        '${nutrition('calories').round()} kcal',
                        Icons.local_fire_department,
                      ),
                      nutritionCard(
                        'Protein',
                        '${nutrition('protein').toStringAsFixed(1)} g',
                        Icons.fitness_center,
                      ),
                      nutritionCard(
                        'Carbs',
                        '${nutrition('carbs').toStringAsFixed(1)} g',
                        Icons.grain,
                      ),
                      nutritionCard(
                        'Fat',
                        '${nutrition('fat').toStringAsFixed(1)} g',
                        Icons.water_drop_outlined,
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        height: 52,
                        child: ElevatedButton.icon(
                          onPressed: addFood,
                          icon: const Icon(Icons.add),
                          label: const Text('Add to Food Diary'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: foodGreen,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          setState(() => selectedFood = null);
                        },
                        child: const Text('Choose Another Food'),
                      ),
                      const Text(
                        'Nutrition values are approximate estimates per 100 g. '
                        'Actual values vary by recipe, ingredients and preparation.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget nutritionCard(String title, String value, IconData icon) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(icon, color: foodGreen),
        title: Text(title),
        trailing: Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: foodDark,
          ),
        ),
      ),
    );
  }
}
