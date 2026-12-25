
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mobile_scanner/mobile_scanner.dart';

const Color barcodeGreen = Color(0xFF16A477);
const Color barcodeDark = Color(0xFF172B25);

class BarcodeScannerScreen extends StatefulWidget {
  const BarcodeScannerScreen({super.key});

  @override
  State<BarcodeScannerScreen> createState() =>
      _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState extends State<BarcodeScannerScreen> {
  final MobileScannerController controller = MobileScannerController();

  bool loading = false;
  bool scanned = false;
  String error = '';

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> onDetect(BarcodeCapture capture) async {
    if (scanned || loading) return;

    final barcode = capture.barcodes.firstOrNull?.rawValue;

    if (barcode == null || barcode.isEmpty) return;

    setState(() {
      scanned = true;
      loading = true;
      error = '';
    });

    await controller.stop();
    await lookupProduct(barcode);
  }

  Future<void> lookupProduct(String barcode) async {
    try {
      final uri = Uri.parse(
        'https://world.openfoodfacts.org/api/v2/product/'
        '$barcode.json',
      );

      final response = await http.get(
        uri,
        headers: {
          'User-Agent': 'CalSnap/1.0 (Android food tracking app)',
        },
      ).timeout(const Duration(seconds: 20));

      if (response.statusCode != 200) {
        throw Exception('Product database is unavailable.');
      }

      final data = jsonDecode(response.body);
      final status = data['status'];

      if (status != 1 || data['product'] == null) {
        throw Exception(
          'Product not found. Try another barcode or enter food manually.',
        );
      }

      final product = data['product'] as Map<String, dynamic>;
      final nutriments =
          product['nutriments'] as Map<String, dynamic>? ?? {};

      final name = product['product_name']?.toString().trim();

      if (name == null || name.isEmpty) {
        throw Exception('Product name is not available.');
      }

      final calories = readNutrient(
        nutriments,
        ['energy-kcal_100g', 'energy-kcal_value'],
      );

      final protein = readNutrient(
        nutriments,
        ['proteins_100g', 'proteins_value'],
      );

      final carbs = readNutrient(
        nutriments,
        ['carbohydrates_100g', 'carbohydrates_value'],
      );

      final fat = readNutrient(
        nutriments,
        ['fat_100g', 'fat_value'],
      );

      if (!mounted) return;

      setState(() => loading = false);

      await showProductDetails(
        barcode: barcode,
        name: name,
        brand: product['brands']?.toString() ?? '',
        caloriesPer100g: calories,
        proteinPer100g: protein,
        carbsPer100g: carbs,
        fatPer100g: fat,
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
        error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  double readNutrient(
    Map<String, dynamic> nutrients,
    List<String> keys,
  ) {
    for (final key in keys) {
      final value = nutrients[key];

      if (value is num) return value.toDouble();

      if (value != null) {
        final parsed = double.tryParse(value.toString());
        if (parsed != null) return parsed;
      }
    }

    return 0;
  }

  Future<void> showProductDetails({
    required String barcode,
    required String name,
    required String brand,
    required double caloriesPer100g,
    required double proteinPer100g,
    required double carbsPer100g,
    required double fatPer100g,
  }) async {
    final servingController = TextEditingController(text: '100');

    if (!mounted) return;

    final grams = await showDialog<double>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Product Found'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              if (brand.isNotEmpty) ...[
                const SizedBox(height: 5),
                Text(
                  brand,
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
              const SizedBox(height: 18),
              const Text('Nutrition values are per 100g.'),
              const SizedBox(height: 12),
              TextField(
                controller: servingController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Your serving size (grams)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final value = double.tryParse(
                  servingController.text.trim(),
                );

                if (value == null || value <= 0 || value > 2000) {
                  return;
                }

                Navigator.pop(dialogContext, value);
              },
              child: const Text('Calculate'),
            ),
          ],
        );
      },
    );

    servingController.dispose();

    if (!mounted) return;

    if (grams == null) {
      resetScanner();
      return;
    }

    final factor = grams / 100;

    final result = <String, dynamic>{
      'food_name': name,
      'brand': brand,
      'barcode': barcode,
      'portion': '${grams.toStringAsFixed(0)} g',
      'calories_kcal': (caloriesPer100g * factor).round(),
      'protein_g': proteinPer100g * factor,
      'carbs_g': carbsPer100g * factor,
      'fat_g': fatPer100g * factor,
      'fiber_g': 0,
      'source': 'Open Food Facts',
      'logged_at': DateTime.now().toIso8601String(),
    };

    Navigator.pop(context, result);
  }

  Future<void> resetScanner() async {
    if (!mounted) return;

    setState(() {
      scanned = false;
      loading = false;
      error = '';
    });

    await controller.start();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Barcode Scanner'),
        actions: [
          IconButton(
            onPressed: () => controller.toggleTorch(),
            icon: const Icon(Icons.flash_on),
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: controller,
            onDetect: onDetect,
          ),
          Center(
            child: Container(
              width: 280,
              height: 190,
              decoration: BoxDecoration(
                border: Border.all(
                  color: barcodeGreen,
                  width: 3,
                ),
                borderRadius: BorderRadius.circular(18),
              ),
            ),
          ),
          Positioned(
            left: 25,
            right: 25,
            bottom: 55,
            child: Column(
              children: [
                if (loading)
                  const CircularProgressIndicator(
                    color: barcodeGreen,
                  )
                else if (error.isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.black87,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      error,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: resetScanner,
                    child: const Text('Scan Again'),
                  ),
                ] else
                  const Text(
                    'Place the product barcode inside the frame',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
