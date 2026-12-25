
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

const scannerGreen = Color(0xFF16A477);
const scannerDark = Color(0xFF172B25);

class FoodScannerScreen extends StatefulWidget {
  const FoodScannerScreen({super.key});

  @override
  State<FoodScannerScreen> createState() => _FoodScannerScreenState();
}

class _FoodScannerScreenState extends State<FoodScannerScreen> {
  final ImagePicker picker = ImagePicker();

  File? selectedImage;
  Map<String, dynamic>? nutrition;
  bool loading = false;
  String error = '';

  static const String apiUrl =
      'https://calsnap-ai.onrender.com/analyze-food';

  Future<void> chooseImage(ImageSource source) async {
    try {
      final image = await picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1600,
      );

      if (image == null || !mounted) return;

      setState(() {
        selectedImage = File(image.path);
        nutrition = null;
        error = '';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => error = 'Unable to select image: $e');
    }
  }

  Future<void> analyzeFood() async {
    if (selectedImage == null) return;

    setState(() {
      loading = true;
      error = '';
      nutrition = null;
    });

    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse(apiUrl),
      );

      request.files.add(
        await http.MultipartFile.fromPath(
          'image',
          selectedImage!.path,
        ),
      );

      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 90),
      );

      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode != 200) {
        throw Exception(
          'Server error ${response.statusCode}: ${response.body}',
        );
      }

      final data = jsonDecode(response.body);

      if (data is! Map<String, dynamic>) {
        throw Exception('Invalid response from AI server.');
      }

      if (data['is_food'] != true) {
        throw Exception('No food detected. Please select another photo.');
      }

      if (!mounted) return;

      setState(() {
        nutrition = data;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        error = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  void addToDiary() {
    if (nutrition == null) return;

    final result = Map<String, dynamic>.from(nutrition!);

    result['logged_at'] = DateTime.now().toIso8601String();

    Navigator.pop(context, result);
  }

  Widget nutritionItem(String title, dynamic value, String unit) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          Text(
            '${value ?? 0}',
            style: const TextStyle(
              color: scannerDark,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            '$title ($unit)',
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF8),
      appBar: AppBar(
        title: const Text(
          'AI Food Scanner',
          style: TextStyle(
            color: scannerDark,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFFF7FAF8),
        foregroundColor: scannerDark,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Discover your food nutrition',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: scannerDark,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Take a photo or choose a food image from your gallery.',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 22),

          Container(
            height: 260,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
            ),
            clipBehavior: Clip.antiAlias,
            child: selectedImage == null
                ? const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.fastfood_outlined,
                        size: 65,
                        color: scannerGreen,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Your food photo will appear here',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  )
                : Image.file(
                    selectedImage!,
                    fit: BoxFit.cover,
                  ),
          ),

          const SizedBox(height: 18),

          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: loading
                      ? null
                      : () => chooseImage(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Camera'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: scannerGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: loading
                      ? null
                      : () => chooseImage(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Gallery'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: scannerGreen,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          SizedBox(
            height: 53,
            child: ElevatedButton(
              onPressed: selectedImage == null || loading
                  ? null
                  : analyzeFood,
              style: ElevatedButton.styleFrom(
                backgroundColor: scannerDark,
                foregroundColor: Colors.white,
              ),
              child: loading
                  ? const SizedBox(
                      height: 23,
                      width: 23,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      'Analyze Food with AI',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
            ),
          ),

          if (error.isNotEmpty) ...[
            const SizedBox(height: 15),
            Text(
              error,
              style: const TextStyle(color: Colors.red),
            ),
          ],

          if (nutrition != null) ...[
            const SizedBox(height: 25),
            const Text(
              'Nutrition Results',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: scannerDark,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              nutrition!['food_name']?.toString() ?? 'Detected Food',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: scannerGreen,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'Estimated portion: ${nutrition!['portion'] ?? 'Not available'}',
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 15),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              children: [
                nutritionItem(
                  'Calories',
                  nutrition!['calories_kcal'],
                  'kcal',
                ),
                nutritionItem(
                  'Protein',
                  nutrition!['protein_g'],
                  'g',
                ),
                nutritionItem(
                  'Carbs',
                  nutrition!['carbs_g'],
                  'g',
                ),
                nutritionItem(
                  'Fat',
                  nutrition!['fat_g'],
                  'g',
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'AI estimates are approximate and may vary with ingredients and portion size.',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 54,
              child: ElevatedButton.icon(
                onPressed: addToDiary,
                icon: const Icon(Icons.add_circle_outline),
                label: const Text(
                  'Add to Food Diary',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: scannerGreen,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
