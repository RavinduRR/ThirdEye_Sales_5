import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ProductPage extends StatefulWidget {
  const ProductPage({super.key});

  @override
  _ProductPageState createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  final storage = const FlutterSecureStorage();
  List<dynamic> _products = [];
  List<dynamic> _filteredProducts = [];
  String? _errorMessage;
  bool _isLoading = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
    _searchController.addListener(_filterProducts);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterProducts() {
    String query = _searchController.text.toLowerCase();
    setState(() {
      _filteredProducts = _products.where((product) {
        String productName =
            product['itemName']?.toString().toLowerCase() ?? '';
        return productName.contains(query);
      }).toList();
    });
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await _fetchProducts();
    } catch (e) {
      setState(() {
        _errorMessage =
            'Failed to load products. Please check your internet connection.';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _fetchProducts() async {
    try {
      final token1 = await storage.read(key: 'token1');
      final token2 = await storage.read(key: 'token2');

      if (token1 == null || token2 == null) {
        throw Exception('Tokens not found. Please log in.');
      }

      final response = await http.post(
        Uri.parse('https://208.117.85.251/main_api/Api/get_itemList'),
        body: jsonEncode({'tokenX': token1}),
      );

      if (response.statusCode == 200) {
        final decodedResponse = jsonDecode(response.body);

        if (decodedResponse is Map<String, dynamic> &&
            decodedResponse.containsKey('itemlist')) {
          final products = decodedResponse['itemlist'];

          if (products is List) {
            setState(() {
              _products = products;
              _filteredProducts = products;
              _errorMessage = null;
            });

            final prefs = await SharedPreferences.getInstance();
            await prefs.setString('products', jsonEncode(_products));
          } else {
            throw Exception('Invalid products format received from API.');
          }
        } else {
          throw Exception('Invalid data format received from API.');
        }
      } else {
        throw Exception(
          'Failed to load products. Status code: ${response.statusCode}',
        );
      }
    } catch (e) {
      setState(() {
        _errorMessage =
            'Failed to load products. Please check your internet connection.';
      });
    }
  }

  void _showProductDetails(BuildContext context, dynamic product) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(product['itemName'] ?? 'Product Details'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildDetailRow('Item Code:', product['itemCode']),
                _buildDetailRow('Product Type:', product['itemType']),
                _buildDetailRow('On Hand:', product['onHand']),
                _buildDetailRow('Unit Of Measure:', product['unitOfMesher']),
                _buildDetailRow('Item Rate:', product['itemRate']),
                _buildDetailRow('Site:', product['site']),
                _buildDetailRow('Class:', product['class']),
                _buildDetailRow('Part No:', product['partno']),
                _buildDetailRow('Item Category:', product['itemcat']),
                _buildDetailRow('Max Sales:', product['maxsales']),
                _buildDetailRow('Min Sales:', product['minsales']),
                _buildDetailRow('Max Whole:', product['maxwhole']),
                _buildDetailRow('Min Whole:', product['minwhole']),
              ],
            ),
          ),
          actions: [
            TextButton(
              child: const Text('Close'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildDetailRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(width: 8),
          Expanded(child: Text('${value ?? 'N/A'}', softWrap: true)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Product', style: TextStyle(color: Colors.white)),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF2a9d8f), Color(0xFF0077b6)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.black),
            onPressed: _loadData,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by product name...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _errorMessage != null
                ? Center(child: Text(_errorMessage!))
                : _filteredProducts.isEmpty
                ? Center(
                    child: Text(
                      _searchController.text.isEmpty
                          ? 'No products found'
                          : 'No products matching "${_searchController.text}"',
                    ),
                  )
                : ListView.builder(
                    itemCount: _filteredProducts.length,
                    itemBuilder: (context, index) {
                      final product = _filteredProducts[index];
                      return SingleChildScrollView(
                        scrollDirection: Axis.vertical,
                        child: Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          child: ListTile(
                            title: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,

                              children: [
                                Expanded(
                                  flex: 2, // Adjust flex as needed
                                  child: Text(
                                    product['itemCode'] ?? 'N/A',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(
                                  width: 8,
                                ), // Optional spacing between columns
                                Expanded(
                                  flex: 4, // Adjust flex as needed
                                  child: Text(
                                    product['itemName'] ?? 'N/A',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],

                              // ),
                              // Expanded(
                              //   child: Container(
                              //     height: 24, // Fixed height for name container
                              //     child: SingleChildScrollView(
                              //       scrollDirection: Axis.vertical,
                              //       child: Text(
                              //         product['itemName'] ?? 'Unnamed Product',
                              //         style: TextStyle(fontWeight: FontWeight.bold),
                              //       ),
                              //     ),
                              //   ),
                              // ),
                            ),
                            subtitle: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Price: ${product['itemRate'] ?? 'N/A'}',
                                  style: TextStyle(color: Colors.grey[600]),
                                ),
                                const SizedBox(width: 25),
                                Text(
                                  'On Hand: ${product['onHand'] ?? 'N/A'}',
                                  style: TextStyle(color: Colors.grey[600]),
                                ),
                              ],
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () {
                              _showProductDetails(context, product);
                            },
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
