import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ImportPage extends StatefulWidget {
  const ImportPage({super.key});

  @override
  _ImportPageState createState() => _ImportPageState();
}

class _ImportPageState extends State<ImportPage> {
  bool _isCustomerLoading = false;
  bool _isProductLoading = false;
  final storage = const FlutterSecureStorage();

  @override
  void initState() {
    super.initState();
    _loadLastImportData(); // Load saved data when widget initializes
  }

  Future<void> _loadLastImportData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _lastCustomerImport = prefs.getString('lastCustomerImport') != null
          ? DateTime.parse(prefs.getString('lastCustomerImport')!)
          : null;
      _customerCount = prefs.getInt('customerCount') ?? 0;
      _lastProductImport = prefs.getString('lastProductImport') != null
          ? DateTime.parse(prefs.getString('lastProductImport')!)
          : null;
      _productCount = prefs.getInt('productCount') ?? 0;
    });
  }

  Future<void> _saveImportData(bool isCustomer) async {
    final prefs = await SharedPreferences.getInstance();
    if (isCustomer) {
      await prefs.setString(
        'lastCustomerImport',
        _lastCustomerImport!.toIso8601String(),
      );
      await prefs.setInt('customerCount', _customerCount);
    } else {
      await prefs.setString(
        'lastProductImport',
        _lastProductImport!.toIso8601String(),
      );
      await prefs.setInt('productCount', _productCount);
    }
  }

  // Track last import information
  DateTime? _lastCustomerImport;
  int _customerCount = 0;
  DateTime? _lastProductImport;
  int _productCount = 0;

  Future<void> _importCustomerData() async {
    setState(() {
      _isCustomerLoading = true;
    });

    try {
      final token1 = await storage.read(key: 'token1');
      final token2 = await storage.read(key: 'token2');

      if (token1 == null || token2 == null) {
        throw Exception('Tokens not found. Please log in.');
      }

      final response = await http.post(
        Uri.parse('http://208.117.85.251/main_api/Api/customers2'),
        headers: {'api-key': token2, 'Content-Type': 'application/json'},
        body: jsonEncode({'tokenX': token1}),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        print('Full Customer API Response: $responseData'); // Debug log

        if (responseData['result'] == 'success') {
          // CORRECTED: Use 'customerlist' instead of 'customers'
          final customers = responseData['customerlist'] as List? ?? [];
          final count = customers.length;

          print('Customer Data Parsed:');
          print('Customer list length: $count');
          if (count > 0) {
            print('First customer: ${customers[0]}');
          }

          // Update last import info
          setState(() {
            _lastCustomerImport = DateTime.now();
            _customerCount = count;
          });

          await _saveImportData(true); // Save the customer import data

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('$_customerCount customers imported successfully!'),
              duration: const Duration(seconds: 3),
            ),
          );
        } else {
          throw Exception(
            'API returned error: ${responseData['message'] ?? 'Unknown error'}',
          );
        }
      } else {
        throw Exception('Failed to load customer data: ${response.statusCode}');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Customer import failed: ${e.toString()}'),
          duration: const Duration(seconds: 3),
        ),
      );
    } finally {
      setState(() {
        _isCustomerLoading = false;
      });
    }
  }

  Future<void> _importProductData() async {
    setState(() {
      _isProductLoading = true;
    });

    try {
      final token1 = await storage.read(key: 'token1');
      final token2 = await storage.read(key: 'token2');

      if (token1 == null || token2 == null) {
        throw Exception('Tokens not found. Please log in.');
      }

      final response = await http.post(
        Uri.parse('http://208.117.85.251/main_api/Api/items'),
        headers: {'api-key': token2, 'Content-Type': 'application/json'},
        body: jsonEncode({'tokenX': token1}),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);

        if (responseData['result'] == 'success') {
          final products = responseData['itemlist'] as List? ?? [];
          final count = products.length;

          // Print the received data to terminal
          print('Product Data Received:');
          print('Number of products: $count');
          print(json.encode(responseData));

          // Update last import info
          setState(() {
            _lastProductImport = DateTime.now();
            _productCount = count;
          });

          await _saveImportData(false); // Save the product import data

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('$_productCount products imported successfully!'),
              duration: const Duration(seconds: 3),
            ),
          );
        } else {
          throw Exception(
            'API returned error: ${responseData['message'] ?? 'Unknown error'}',
          );
        }
      } else {
        throw Exception('Failed to load product data: ${response.statusCode}');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Product import failed: ${e.toString()}'),
          duration: const Duration(seconds: 3),
        ),
      );
    } finally {
      setState(() {
        _isProductLoading = false;
      });
    }
  }

  Widget _buildImportCustomerBox() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Import Customers',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),

          if (_lastCustomerImport != null) ...[
            Text(
              'Last imported: ${DateFormat('yyyy-MM-dd HH:mm').format(_lastCustomerImport!)}',
              style: TextStyle(color: Colors.grey[600]),
            ),
            Text(
              'Customers count: $_customerCount',
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
          ] else ...[
            Text('Not imported yet', style: TextStyle(color: Colors.grey[600])),
            const SizedBox(height: 8),
          ],

          Row(
            children: [
              if (_isCustomerLoading)
                const CircularProgressIndicator()
              else
                ElevatedButton(
                  onPressed: _importCustomerData,
                  child: const Text('Import Now'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildImportProductBox() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Import Products',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),

          if (_lastProductImport != null) ...[
            Text(
              'Last imported: ${DateFormat('yyyy-MM-dd HH:mm').format(_lastProductImport!)}',
              style: TextStyle(color: Colors.grey[600]),
            ),
            Text(
              'Products count: $_productCount',
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
          ] else ...[
            Text('Not imported yet', style: TextStyle(color: Colors.grey[600])),
            const SizedBox(height: 8),
          ],

          Row(
            children: [
              if (_isProductLoading)
                const CircularProgressIndicator()
              else
                ElevatedButton(
                  onPressed: _importProductData,
                  child: const Text('Import Now'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Import Data', style: TextStyle(color: Colors.white)),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF2a9d8f), Color(0xFF0077b6)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        elevation: 5, // Remove shadow to make the rounded corners visible
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildImportCustomerBox(),
            const SizedBox(height: 24),
            _buildImportProductBox(),
          ],
        ),
      ),
    );
  }
}
