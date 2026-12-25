
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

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
  bool found = false;
  String error = '';
  Map<String, dynamic>? product;

  Future<void> lookupProduct(String barcode) async {
    if (loading || found) return;

    setState(() {
      loading = true;
      error = '';
    });

    await controller.stop();

    try {
      final url = Uri.parse(
        'https://world.openfoodfacts.org/api/v2/product/$barcode.json',
      );

      final response = await http.get(
        url,
        headers: {'User-Agent': 'CalSnap/1.0'},
      ).timeout(const Duration(seconds: 20));

      if (response.statusCode != 200) {
        throw Exception('Product database is unavailable.');
      }

      final data = jsonDecode(response.body);

      if (data['status'] != 1 || data['product'] == null) {
        throw Exception('Product not found. Try another barcode.');
      }

      final item = Map<String, dynamic>.from(data['product']);
      final nutrients =
          Map<String, dynamic>.from(item['nutriments'] ?? {});

      if (!mounted) return;

      setState(() {
        product = {
          'barcode': barcode,
          'name': item['product_name'] ??
              item['product_name_en'] ??
              'Unknown Product',
          'brand': item['brands'] ?? '',
          'serving': item['serving_size'] ?? '100 g',
          'calories': nutrients['energy-kcal_100g'] ??
              nutrients['energy-kcal_value'] ??
              0,
          'protein': nutrients['proteins_100g'] ?? 0,
          'carbs': nutrients['carbohydrates_100g'] ?? 0,
          'fat': nutrients['fat_100g'] ?? 0,
          'fiber': nutrients['fiber_100g'] ?? 0,
        };
        found = true;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        error = e.toString().replaceFirst('Exception: ', '');
      });
      await controller.start();
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  void addToDiary() {
    if (product == null) return;

    final result = <String, dynamic>{
      'food_name': product!['name'],
      'calories_kcal': product!['calories'],
      'protein_g': product!['protein'],
      'carbs_g': product!['carbs'],
      'fat_g': product!['fat'],
      'fiber_g': product!['fiber'],
      'portion': '100 g',
      'source': 'barcode',
      'barcode': product!['barcode'],
      'logged_at': DateTime.now().toIso8601String(),
    };

    Navigator.pop(context, result);
  }

  Future<void> scanAgain() async {
    setState(() {
      found = false;
      product = null;
      error = '';
    });
    await controller.start();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Widget nutritionTile(String title, dynamic value, String unit) {
    final number = value is num
        ? value.toDouble()
        : double.tryParse(value.toString()) ?? 0;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          Text(
            number.toStringAsFixed(1),
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: barcodeDark,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            '$title ($unit)',
            style: const TextStyle(color: Colors.grey),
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
          'Barcode Scanner',
          style: TextStyle(
            color: barcodeDark,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: barcodeDark,
        actions: [
          IconButton(
            onPressed: () => controller.toggleTorch(),
            icon: const Icon(Icons.flash_on),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          if (!found) ...[
            const Text(
              'Scan Food Barcode',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: barcodeDark,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Place the product barcode inside the scanning frame.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: SizedBox(
                height: 320,
                child: MobileScanner(
                  controller: controller,
                  onDetect: (capture) {
                    final barcode = capture.barcodes.firstOrNull?.rawValue;
                    if (barcode != null && barcode.isNotEmpty) {
                      lookupProduct(barcode);
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 18),
            if (loading)
              const Center(
                child: CircularProgressIndicator(color: barcodeGreen),
              ),
            if (error.isNotEmpty)
              Text(
                error,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
          ] else ...[
            const Icon(
              Icons.check_circle,
              color: barcodeGreen,
              size: 55,
            ),
            const SizedBox(height: 12),
            Text(
              product!['name'].toString(),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: barcodeDark,
              ),
            ),
            if (product!['brand'].toString().isNotEmpty)
              Text(
                product!['brand'].toString(),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey),
              ),
            const SizedBox(height: 22),
            const Text(
              'Nutrition per 100 g',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: barcodeDark,
              ),
            ),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              children: [
                nutritionTile('Calories', product!['calories'], 'kcal'),
                nutritionTile('Protein', product!['protein'], 'g'),
                nutritionTile('Carbs', product!['carbs'], 'g'),
                nutritionTile('Fat', product!['fat'], 'g'),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: addToDiary,
              icon: const Icon(Icons.add),
              label: const Text('Add to Food Diary'),
              style: ElevatedButton.styleFrom(
                backgroundColor: barcodeGreen,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(16),
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: scanAgain,
              child: const Text('Scan Another Product'),
            ),
          ],
        ],
      ),
    );
  }
}
