import 'dart:convert'; // Import this to use jsonEncode and jsonDecode

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class FreeIssue extends StatefulWidget {
  final Map<String, dynamic>? initialData;

  const FreeIssue({super.key, this.initialData});

  @override
  _FreeIssueState createState() => _FreeIssueState();
}

class _FreeIssueState extends State<FreeIssue> {
  final _formKey = GlobalKey<FormState>();
  Map<String, dynamic>? _selectedItem;
  List<dynamic> _products = [];
  bool _isLoading = true;

  // Controllers for all fields
  final TextEditingController _itemNameController =
      TextEditingController(); // New controller for item name
  final TextEditingController _onHandController = TextEditingController();
  final TextEditingController _itemRateController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();

  double totalDiscount = 0.0;
  double totalPrice = 0.0;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    const storage = FlutterSecureStorage();
    final token1 = await storage.read(key: 'token1');
    final token2 = await storage.read(key: 'token2');

    if (token1 == null || token2 == null) {
      throw Exception('Tokens not found');
    }

    try {
      final response = await http.post(
        Uri.parse('https://208.117.85.251/main_api/Api/get_itemList'),
        headers: {'api-key': token2},
        body: jsonEncode({'tokenX': token1}),
      );

      if (response.statusCode == 200) {
        final decodedResponse = jsonDecode(response.body);
        if (decodedResponse != null && decodedResponse['itemlist'] != null) {
          setState(() {
            _products = decodedResponse['itemlist'] ?? [];
            _isLoading = false;
            if (widget.initialData != null) {
              _initializeWithExistingData();
            }
          });
        }
      }
    } catch (e) {
      print('Error loading products: $e');
      setState(() {
        _isLoading = false;
        _products = [];
      });
    }
  }

  void _initializeWithExistingData() {
    // Find the product in the loaded list that matches the initial data
    final matchingProduct = _products.firstWhere(
      (product) => product['itemName'] == widget.initialData!['itemName'],
      orElse: () => null,
    );

    if (matchingProduct != null) {
      setState(() {
        _selectedItem = matchingProduct;
        _itemNameController.text = widget.initialData!['itemName'];
        _onHandController.text = matchingProduct['onHand']?.toString() ?? '0';
        _itemRateController.text = widget.initialData!['itemRate'].toString();
        _quantityController.text = widget.initialData!['quantity'].toString();
      });
    } else {
      // If product not found in the list, use the initial data values
      setState(() {
        _selectedItem = {
          'itemName': widget.initialData!['itemName'],
          'itemCode': widget.initialData!['itemCode'],
        };
        _itemNameController.text = widget.initialData!['itemName'];
        _onHandController.text = '0'; // Default value if product not found
        _itemRateController.text = widget.initialData!['itemRate'].toString();
        _quantityController.text = widget.initialData!['quantity'].toString();
      });
    }
  }

  void _showSearchableItemDialog(BuildContext context) {
    TextEditingController searchController = TextEditingController();
    // Initialize with products that have onHand > 0
    List<dynamic> filteredProducts = List.from(
      _products.where((product) {
        double onHand =
            double.tryParse(product['onHand']?.toString() ?? '0') ?? 0;
        return onHand > 0;
      }),
    );

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Search Item'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: searchController,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: 'Type item name',
                      prefixIcon: Icon(Icons.search),
                    ),
                    onChanged: (value) {
                      setState(() {
                        filteredProducts = _products.where((product) {
                          double onHand =
                              double.tryParse(
                                product['onHand']?.toString() ?? '0',
                              ) ??
                              0;
                          return onHand > 0 &&
                              product['itemName']
                                  .toString()
                                  .toLowerCase()
                                  .contains(value.toLowerCase());
                        }).toList();
                      });
                    },
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 300,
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
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Text(
                                  'Rate: Rs.${(double.tryParse(product['itemRate']?.toString() ?? '0') ?? 0).toStringAsFixed(2)}'
                                  '\n'
                                  'On Hand: ${(double.tryParse(product['onHand']?.toString() ?? '0') ?? 0).toStringAsFixed(2)}',
                                ),
                                onTap: () {
                                  setState(() {
                                    _selectedItem = product;
                                    _itemNameController.text =
                                        product['itemName'] ??
                                        ''; // Update item name controller
                                    _onHandController.text =
                                        product['onHand']?.toString() ?? '';
                                    _itemRateController.text =
                                        (double.tryParse(
                                                  product['itemRate']
                                                          ?.toString() ??
                                                      '0',
                                                ) ??
                                                0)
                                            .toStringAsFixed(2);
                                  });
                                  Navigator.pop(context);
                                  // _calculateTotals();
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: AlertDialog(
        title: const Text('Free Issue'),
        content: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Searchable item field - now properly controlled
                    TextField(
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: 'Select Item',
                        suffixIcon: Icon(Icons.search),
                      ),
                      controller:
                          _itemNameController, // Use the dedicated controller
                      readOnly: true,
                      onTap: () => _showSearchableItemDialog(context),
                    ),
                    const SizedBox(height: 10),

                    // Row with OnHand and Item Rate TextFields
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _onHandController,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                              labelText: 'OnHand',
                            ),
                            readOnly: true,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    // Quantity TextFormField with validation to check against OnHand
                    TextFormField(
                      controller: _quantityController,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: 'Quantity',
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Quantity is required';
                        }
                        final quantity = double.tryParse(value);
                        if (quantity == null || quantity <= 0) {
                          return 'Enter a valid quantity';
                        }
                        // Check if onHand is available
                        final onHand =
                            double.tryParse(_onHandController.text) ?? 0;
                        if (quantity > onHand) {
                          return 'Quantity exceeds available stock';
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
              if (_formKey.currentState!.validate()) {
                _formKey.currentState!.save();
                final double onHand =
                    double.tryParse(_onHandController.text) ??
                    0; // Get OnHand value
                final double quantity =
                    double.tryParse(_quantityController.text) ??
                    0; // Get entered Quantity

                // if (quantity > onHand) {
                //   // Show an error if Quantity exceeds OnHand
                //   ScaffoldMessenger.of(context).showSnackBar(
                //     const SnackBar(
                //       content: Text('Quantity cannot exceed available stock'),
                //     ),
                //   );
                //   return;
                // }

                // Return item details to the parent
                Navigator.of(context).pop({
                  'itemName': _selectedItem!['itemName'],
                  'itemCode': _selectedItem!['itemCode'],
                  'quantity': quantity,
                });
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}

Widget buildTableHeader(List<String> columns) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: columns
        .map(
          (col) => Expanded(
            child: Text(
              col,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        )
        .toList(),
  );
}

Widget buildTableValues(double discount, double total) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Expanded(
        child: Text(discount.toStringAsFixed(2), textAlign: TextAlign.center),
      ),
      Expanded(
        child: Text(total.toStringAsFixed(2), textAlign: TextAlign.center),
      ),
    ],
  );
}
