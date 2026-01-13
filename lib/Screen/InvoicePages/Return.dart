import 'dart:convert'; // Import this to use jsonEncode and jsonDecode

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class Return extends StatefulWidget {
  final Map<String, dynamic>? initialData;

  const Return({super.key, this.initialData});

  @override
  _ReturnState createState() => _ReturnState();
}

class _ReturnState extends State<Return> {
  final _formKey = GlobalKey<FormState>();
  Map<String, dynamic>? _selectedItem;
  List<dynamic> _products = [];
  bool _isLoading = true;

  // Controllers for all fields
  final TextEditingController _itemNameController =
      TextEditingController(); // New controller for item name
  final TextEditingController _onHandController = TextEditingController();
  final TextEditingController _itemRateController = TextEditingController();
  final TextEditingController _discountController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();

  double totalReturns = 0.0; // Variable to hold total returns

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  @override
  void dispose() {
    _itemNameController.dispose();
    _onHandController.dispose();
    _itemRateController.dispose();
    _discountController.dispose();
    _quantityController.dispose();
    super.dispose();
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
        print("API Response: $decodedResponse");

        if (decodedResponse != null && decodedResponse['itemlist'] != null) {
          setState(() {
            _products = decodedResponse['itemlist'] ?? [];
            _isLoading = false;

            // Initialize with existing data after products are loaded
            if (widget.initialData != null) {
              _initializeWithExistingData();
            }
          });
        } else {
          setState(() {
            _isLoading = false;
            _products = [];
          });
        }
      } else {
        setState(() {
          _isLoading = false;
        });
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
    if (widget.initialData == null) return;

    // Find matching product from loaded list
    Map<String, dynamic>? matchingProduct;
    try {
      matchingProduct = _products.firstWhere(
        (product) => product['itemName'] == widget.initialData!['itemName'],
      );
    } catch (e) {
      matchingProduct = null;
    }

    setState(() {
      _selectedItem = matchingProduct ?? widget.initialData!;

      // Set controller values
      _itemNameController.text = widget.initialData!['itemName'] ?? '';
      _itemRateController.text = (widget.initialData!['itemRate'] ?? 0)
          .toStringAsFixed(2);
      _quantityController.text = (widget.initialData!['quantity'] ?? 0)
          .toStringAsFixed(2);

      // Calculate initial total returns
      _calculateTotalReturns();
    });
  }

  void _showSearchableItemDialog(BuildContext context) {
    TextEditingController searchController = TextEditingController();
    List<dynamic> filteredProducts = List.from(_products);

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
                        filteredProducts = _products
                            .where(
                              (product) => product['itemName']
                                  .toString()
                                  .toLowerCase()
                                  .contains(value.toLowerCase()),
                            )
                            .toList();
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
                                  _calculateTotalReturns();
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

  void _calculateTotalReturns() {
    final itemRate = double.tryParse(_itemRateController.text) ?? 0.0;
    final quantity = double.tryParse(_quantityController.text) ?? 0;

    totalReturns = itemRate * quantity; // Calculate total returns
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: AlertDialog(
        title: const Text('Return'),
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

                    // Row with Item Rate TextField
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _itemRateController,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                              labelText: 'Item Rate',
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    // Quantity TextFormField with validation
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
                        return null;
                      },
                      onChanged: (value) {
                        setState(() {
                          _calculateTotalReturns(); // Recalculate total returns when quantity changes
                        });
                      },
                    ),
                    const SizedBox(height: 20),

                    // Display Total Returns
                    Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total Returns: Rs.${totalReturns.toStringAsFixed(2)}',
                        ), // Display total returns
                      ],
                    ),
                    const SizedBox(height: 20),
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
                // Handle saving the item data here using _selectedItem and totalReturns
                Navigator.of(context).pop({
                  'itemName': _selectedItem!['itemName'],
                  'itemCode': _selectedItem!['itemCode'],
                  'quantity': double.parse(_quantityController.text),
                  'itemRate': double.tryParse(_itemRateController.text) ?? 0.0,
                  'totalReturns': totalReturns,
                });
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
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
}
