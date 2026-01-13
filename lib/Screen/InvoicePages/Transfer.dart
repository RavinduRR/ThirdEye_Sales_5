import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class Transfer extends StatefulWidget {
  const Transfer({super.key});

  @override
  _TransferState createState() => _TransferState();
}

class _TransferState extends State<Transfer> {
  final _formKey = GlobalKey<FormState>();
  Map<String, dynamic>? _selectedItem;
  List<dynamic> _products = [];
  bool _isLoading = true;

  // Controllers for OnHand and Quantity TextFields
  final TextEditingController _onHandController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  // Load products from the API
  Future<void> _loadProducts() async {
    const storage = FlutterSecureStorage();
    final token1 = await storage.read(key: 'token1');
    final token2 = await storage.read(key: 'token2');

    if (token1 == null || token2 == null) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      final response = await http.post(
        Uri.parse('http://208.117.85.251/main_api/Api/items'),
        headers: {'api-key': token2},
        body: jsonEncode({'tokenX': token1}),
      );

      if (response.statusCode == 200) {
        final decodedResponse = jsonDecode(response.body);

        if (decodedResponse != null && decodedResponse['itemlist'] != null) {
          setState(() {
            _products = decodedResponse['itemlist'] ?? [];
            _isLoading = false;
          });
        } else {
          setState(() {
            _isLoading = false;
            _products = [];
          });
          throw Exception('itemlist not found in API response.');
        }
      } else {
        setState(() {
          _isLoading = false;
        });
        throw Exception('Failed to load products: ${response.body}');
      }
    } catch (e) {
      print('Error loading products: $e');
      setState(() {
        _isLoading = false;
        _products = [];
      });
    }
  }

  // Show a searchable item dialog
  void _showSearchableItemDialog(BuildContext context) {
    TextEditingController searchController = TextEditingController();
    List<dynamic> filteredProducts = List.from(_products);

    showDialog(
      context: context,
      builder: (context) {
        return SingleChildScrollView(
          child: StatefulBuilder(
            builder: (context, setState) {
              return AlertDialog(
                title: const Text('Search Item'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Search TextField
                    TextField(
                      controller: searchController,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: 'Type item name',
                      ),
                      onChanged: (value) {
                        // Filter the list based on the search query
                        setState(() {
                          filteredProducts = _products
                              .where(
                                (product) => product['itemName']
                                    .toLowerCase()
                                    .contains(value.toLowerCase()),
                              )
                              .toList();
                        });
                      },
                    ),
                    const SizedBox(height: 10),

                    // List of filtered items
                    SizedBox(
                      height: 200,
                      width: 300,
                      child: filteredProducts.isEmpty
                          ? const Center(child: Text('No items found'))
                          : ListView.builder(
                              itemCount: filteredProducts.length,
                              itemBuilder: (context, index) {
                                final product = filteredProducts[index];
                                return ListTile(
                                  title: Text(
                                    product['itemName'] ?? 'Unknown Item',
                                  ),
                                  subtitle: Text(
                                    'On Hand: ${product['onHand']?.toString() ?? '0'}',
                                  ),
                                  onTap: () {
                                    // Set the selected item and update the UI
                                    setState(() {
                                      _selectedItem = product;
                                      _onHandController.text =
                                          product['onHand']?.toString() ?? '0';
                                      _quantityController.text =
                                          ''; // Clear quantity field
                                    });
                                    Navigator.of(
                                      context,
                                    ).pop(); // Close the dialog
                                  },
                                );
                              },
                            ),
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop(); // Close the dialog
                    },
                    child: const Text('Cancel'),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: AlertDialog(
        title: const Text('Transfer Item'),
        content: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // TextField for searching items
                    TextField(
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: 'Search Item',
                        suffixIcon: Icon(Icons.search),
                      ),
                      onTap: () {
                        _showSearchableItemDialog(context);
                      },
                      controller: TextEditingController(
                        text: _selectedItem?['itemName'] ?? '',
                      ),
                      readOnly: true,
                    ),
                    const SizedBox(height: 10),

                    // OnHand TextField (read-only)
                    TextField(
                      controller: _onHandController,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: 'On Hand',
                      ),
                      readOnly: true,
                      keyboardType: TextInputType.number,
                    ),

                    const SizedBox(height: 10),

                    // Quantity TextFormField
                    TextFormField(
                      controller: _quantityController,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: 'Quantity',
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter quantity';
                        }
                        final quantity = double.tryParse(value);
                        if (quantity == null || quantity <= 0) {
                          return 'Enter a valid quantity';
                        }

                        // Optional: Check if quantity exceeds on hand
                        final onHand =
                            double.tryParse(_onHandController.text) ?? 0;
                        if (quantity > onHand) {
                          return 'Quantity cannot exceed on hand ($onHand)';
                        }

                        return null;
                      },
                    ),
                  ],
                ),
              ),
        actions: <Widget>[
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (_formKey.currentState!.validate() && _selectedItem != null) {
                _formKey.currentState!.save();
                final double quantity =
                    double.tryParse(_quantityController.text) ?? 0.0;

                // Return item details to the parent
                Navigator.of(context).pop({
                  'itemName': _selectedItem!['itemName'],
                  'quantity': quantity,
                  'itemCode': _selectedItem!['itemCode'],
                  'onHand': double.tryParse(_onHandController.text) ?? 0.0,
                });
              } else if (_selectedItem == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please select an item first')),
                );
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}
