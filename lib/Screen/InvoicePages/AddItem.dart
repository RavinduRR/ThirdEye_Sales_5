// import 'dart:convert';

// import 'package:flutter/material.dart';
// import 'package:flutter_secure_storage/flutter_secure_storage.dart';
// import 'package:http/http.dart' as http;

// class AddItemDialog extends StatefulWidget {
//   final Map<String, dynamic>? initialData;

//   const AddItemDialog({super.key, this.initialData});

//   @override
//   _AddItemDialogState createState() => _AddItemDialogState();
// }

// class _AddItemDialogState extends State<AddItemDialog> {
//   final _formKey = GlobalKey<FormState>();
//   Map<String, dynamic>? _selectedItem;
//   List<dynamic> _products = [];
//   bool _isLoading = true;

//   // Controllers for all fields
//   final TextEditingController _itemNameController =
//       TextEditingController(); // New controller for item name
//   final TextEditingController _onHandController = TextEditingController();
//   final TextEditingController _itemRateController = TextEditingController();
//   final TextEditingController _discountController = TextEditingController();
//   final TextEditingController _quantityController = TextEditingController();

//   double totalDiscount = 0.0;
//   double totalPrice = 0.0;

//   @override
//   void initState() {
//     super.initState();
//     _loadProducts();
//   }

//   @override
//   void dispose() {
//     _itemNameController.dispose();
//     _onHandController.dispose();
//     _itemRateController.dispose();
//     _discountController.dispose();
//     _quantityController.dispose();
//     super.dispose();
//   }

//   Future<void> _loadProducts() async {
//     const storage = FlutterSecureStorage();
//     final token1 = await storage.read(key: 'token1');
//     final token2 = await storage.read(key: 'token2');

//     if (token1 == null || token2 == null) {
//       throw Exception('Tokens not found');
//     }

//     try {
//       final response = await http.post(
//         Uri.parse('https://www.cloudaccountz.com/main_api/Api/get_itemList'),
//         headers: {'api-key': token2},
//         body: jsonEncode({'tokenX': token1}),
//       );

//       if (response.statusCode == 200) {
//         final decodedResponse = jsonDecode(response.body);
//         print("API Response: $decodedResponse");

//         if (decodedResponse != null && decodedResponse['itemlist'] != null) {
//           setState(() {
//             _products = decodedResponse['itemlist'] ?? [];
//             _isLoading = false;

//             // Initialize with existing data after products are loaded
//             if (widget.initialData != null) {
//               _initializeWithExistingData();
//             }
//           });
//         } else {
//           setState(() {
//             _isLoading = false;
//             _products = [];
//           });
//         }
//       } else {
//         setState(() {
//           _isLoading = false;
//         });
//       }
//     } catch (e) {
//       print('Error loading products: $e');
//       setState(() {
//         _isLoading = false;
//         _products = [];
//       });
//     }
//   }

//   void _initializeWithExistingData() {
//     // Find the product in the loaded list that matches the initial data
//     final matchingProduct = _products.firstWhere(
//       (product) => product['itemName'] == widget.initialData!['itemName'],
//       orElse: () => null,
//     );

//     if (matchingProduct != null) {
//       setState(() {
//         _selectedItem = matchingProduct;
//         _itemNameController.text = widget.initialData!['itemName'];
//         _onHandController.text = matchingProduct['onHand']?.toString() ?? '0';
//         _itemRateController.text = widget.initialData!['itemRate'].toString();
//         _discountController.text = widget.initialData!['Discount'].toString();
//         _quantityController.text = widget.initialData!['quantity'].toString();

//         // Calculate initial totals
//         _calculateTotals();
//       });
//     } else {
//       // If product not found in the list, use the initial data values
//       setState(() {
//         _selectedItem = {
//           'itemName': widget.initialData!['itemName'],
//           'itemCode': widget.initialData!['itemCode'],
//         };
//         _itemNameController.text = widget.initialData!['itemName'];
//         _onHandController.text = '0'; // Default value if product not found
//         _itemRateController.text = widget.initialData!['itemRate'].toString();
//         _discountController.text = widget.initialData!['Discount'].toString();
//         _quantityController.text = widget.initialData!['quantity'].toString();

//         // Calculate initial totals
//         _calculateTotals();
//       });
//     }
//   }

//   void _showSearchableItemDialog(BuildContext context) {
//     TextEditingController searchController = TextEditingController();
//     // Initialize with products that have onHand > 0
//     List<dynamic> filteredProducts = List.from(
//       _products.where((product) {
//         double onHand =
//             double.tryParse(product['onHand']?.toString() ?? '0') ?? 0;
//         return onHand > 0;
//       }),
//     );

//     showDialog(
//       context: context,
//       builder: (context) {
//         return StatefulBuilder(
//           builder: (context, setState) {
//             return SingleChildScrollView(
//               child: AlertDialog(
//                 title: const Text('Search Item'),
//                 content: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     TextField(
//                       controller: searchController,
//                       decoration: const InputDecoration(
//                         border: OutlineInputBorder(),
//                         labelText: 'Type item name',
//                         prefixIcon: Icon(Icons.search),
//                       ),
//                       onChanged: (value) {
//                         setState(() {
//                           filteredProducts = _products.where((product) {
//                             double onHand =
//                                 double.tryParse(
//                                   product['onHand']?.toString() ?? '0',
//                                 ) ??
//                                 0;
//                             return onHand > 0 &&
//                                 product['itemName']
//                                     .toString()
//                                     .toLowerCase()
//                                     .contains(value.toLowerCase());
//                           }).toList();
//                         });
//                       },
//                     ),
//                     const SizedBox(height: 10),
//                     SizedBox(
//                       height: 300,
//                       width: 300,
//                       child: filteredProducts.isEmpty
//                           ? const Center(child: Text('No items found'))
//                           : ListView.builder(
//                               itemCount: filteredProducts.length,
//                               itemBuilder: (context, index) {
//                                 final product = filteredProducts[index];
//                                 return ListTile(
//                                   title: Text(
//                                     product['itemName'] ?? 'Unknown Item',
//                                     style: const TextStyle(
//                                       fontSize: 16,
//                                       fontWeight: FontWeight.bold,
//                                     ),
//                                   ),
//                                   subtitle: Text(
//                                     'Rate: Rs.${(double.tryParse(product['itemRate']?.toString() ?? '0') ?? 0).toStringAsFixed(2)}'
//                                     '\n'
//                                     'On Hand: ${(double.tryParse(product['onHand']?.toString() ?? '0') ?? 0).toStringAsFixed(2)}',
//                                   ),
//                                   onTap: () {
//                                     setState(() {
//                                       _selectedItem = product;
//                                       _itemNameController.text =
//                                           product['itemName'] ??
//                                           ''; // Update item name controller
//                                       _onHandController.text =
//                                           product['onHand']?.toString() ?? '';
//                                       _itemRateController.text =
//                                           (double.tryParse(
//                                                     product['itemRate']
//                                                             ?.toString() ??
//                                                         '0',
//                                                   ) ??
//                                                   0)
//                                               .toStringAsFixed(2);
//                                     });
//                                     Navigator.pop(context);
//                                     _calculateTotals();
//                                   },
//                                 );
//                               },
//                             ),
//                     ),
//                   ],
//                 ),
//                 actions: [
//                   TextButton(
//                     onPressed: () => Navigator.pop(context),
//                     child: const Text('Cancel'),
//                   ),
//                 ],
//               ),
//             );
//           },
//         );
//       },
//     );
//   }

//   void _calculateTotals() {
//     double itemRate = double.tryParse(_itemRateController.text) ?? 0.0;
//     double quantity = double.tryParse(_quantityController.text) ?? 0.0;
//     double discount = _discountController.text.isEmpty
//         ? 0.0
//         : double.tryParse(_discountController.text) ?? 0.0;

//     totalDiscount = discount * quantity;
//     totalPrice = (itemRate * quantity) - totalDiscount;
//   }

//   @override
//   Widget build(BuildContext context) {
//     return SingleChildScrollView(
//       child: AlertDialog(
//         title: const Text('Add Item'),
//         content: _isLoading
//             ? const Center(child: CircularProgressIndicator())
//             : Form(
//                 key: _formKey,
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     // Searchable item field - now properly controlled
//                     TextField(
//                       decoration: const InputDecoration(
//                         border: OutlineInputBorder(),
//                         labelText: 'Select Item',
//                         suffixIcon: Icon(Icons.search),
//                       ),
//                       controller:
//                           _itemNameController, // Use the dedicated controller
//                       readOnly: true,
//                       onTap: () => _showSearchableItemDialog(context),
//                     ),
//                     const SizedBox(height: 10),

//                     // Row with OnHand and Item Rate TextFields
//                     Row(
//                       children: [
//                         Expanded(
//                           child: TextField(
//                             controller: _onHandController,
//                             decoration: const InputDecoration(
//                               border: OutlineInputBorder(),
//                               labelText: 'OnHand',
//                             ),
//                             readOnly: true,
//                             keyboardType: TextInputType.number,
//                           ),
//                         ),
//                         const SizedBox(width: 10),
//                         Expanded(
//                           child: TextField(
//                             controller: _itemRateController,
//                             decoration: const InputDecoration(
//                               border: OutlineInputBorder(),
//                               labelText: 'Item Rate',
//                             ),
//                             keyboardType: TextInputType.number,
//                             onChanged: (value) {
//                               _calculateTotals();
//                             },
//                           ),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 10),

//                     // Discount TextField
//                     TextField(
//                       controller: _discountController,
//                       decoration: const InputDecoration(
//                         border: OutlineInputBorder(),
//                         labelText: 'Discount For One Item',
//                       ),
//                       keyboardType: TextInputType.number,
//                       onChanged: (value) {
//                         _calculateTotals();
//                       },
//                     ),
//                     const SizedBox(height: 10),

//                     // Quantity TextFormField with validation
//                     TextFormField(
//                       controller: _quantityController,
//                       decoration: const InputDecoration(
//                         border: OutlineInputBorder(),
//                         labelText: 'Quantity',
//                       ),
//                       keyboardType: TextInputType.number,
//                       validator: (value) {
//                         if (value == null || value.isEmpty) {
//                           return 'Quantity is required';
//                         }
//                         final quantity = double.tryParse(value);
//                         if (quantity == null || quantity <= 0) {
//                           return 'Enter a valid quantity';
//                         }
//                         // Check if onHand is available
//                         final onHand =
//                             double.tryParse(_onHandController.text) ?? 0;
//                         if (quantity > onHand) {
//                           return 'Quantity exceeds available stock';
//                         }
//                         return null;
//                       },
//                       onChanged: (value) {
//                         setState(() {
//                           _calculateTotals();
//                         });
//                       },
//                     ),
//                     const SizedBox(height: 10),

//                     const SizedBox(height: 20),

//                     Column(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Text(
//                           'Total Discount: Rs.${totalDiscount.toStringAsFixed(2)}',
//                         ),
//                         Text(
//                           'Total Price: Rs.${totalPrice.toStringAsFixed(2)}',
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//         actions: <Widget>[
//           TextButton(
//             onPressed: () {
//               Navigator.of(context).pop();
//             },
//             child: const Text('Cancel'),
//           ),
//           ElevatedButton(
//             onPressed: () {
//               if (_formKey.currentState!.validate()) {
//                 _formKey.currentState!.save();
//                 final double onHand =
//                     double.tryParse(_onHandController.text) ?? 0.0;
//                 final double quantity =
//                     double.tryParse(_quantityController.text) ?? 0.0;

//                 if (_selectedItem == null) {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     const SnackBar(content: Text('Please select an item')),
//                   );
//                   return;
//                 }

//                 Navigator.of(context).pop({
//                   'itemName': _selectedItem!['itemName'],
//                   'itemCode': _selectedItem!['itemCode'],
//                   'quantity': quantity,
//                   'itemRate': double.tryParse(_itemRateController.text) ?? 0.0,
//                   'totalPrice': totalPrice,
//                   'Discount': double.tryParse(_discountController.text) ?? 0.0,
//                 });
//               }
//             },
//             child: const Text('Add'),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class AddItemDialog extends StatefulWidget {
  final Map<String, dynamic>? initialData;

  const AddItemDialog({super.key, this.initialData});

  @override
  _AddItemDialogState createState() => _AddItemDialogState();
}

class _AddItemDialogState extends State<AddItemDialog> {
  final _formKey = GlobalKey<FormState>();
  Map<String, dynamic>? _selectedItem;
  List<dynamic> _products = [];
  bool _isLoading = true;

  // Controllers for all fields
  final TextEditingController _itemNameController = TextEditingController();
  final TextEditingController _onHandController = TextEditingController();
  final TextEditingController _itemRateController = TextEditingController();
  final TextEditingController _discountController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();

  double totalDiscount = 0.0;
  double totalPrice = 0.0;
  double _itemDiscountPrect = 0.0;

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
        _discountController.text = widget.initialData!['Discount'].toString();
        _quantityController.text = widget.initialData!['quantity'].toString();

        // Calculate initial discount percentage
        double itemRate = double.tryParse(_itemRateController.text) ?? 0.0;
        double discount = double.tryParse(_discountController.text) ?? 0.0;
        if (itemRate > 0) {
          _itemDiscountPrect = (discount / itemRate) * 100;
        }

        // Calculate initial totals
        _calculateTotals();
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
        _discountController.text = widget.initialData!['Discount'].toString();
        _quantityController.text = widget.initialData!['quantity'].toString();

        // Calculate initial discount percentage
        double itemRate = double.tryParse(_itemRateController.text) ?? 0.0;
        double discount = double.tryParse(_discountController.text) ?? 0.0;
        if (itemRate > 0) {
          _itemDiscountPrect = (discount / itemRate) * 100;
        }

        // Calculate initial totals
        _calculateTotals();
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
            return SingleChildScrollView(
              child: AlertDialog(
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
                                          product['itemName'] ?? '';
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
                                      // Reset discount when selecting new item
                                      _discountController.text = '0';
                                      _itemDiscountPrect = 0.0;
                                    });
                                    Navigator.pop(context);
                                    _calculateTotals();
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
              ),
            );
          },
        );
      },
    );
  }

  void _calculateDiscountFromPercentage(String percentageText) {
    if (percentageText.isNotEmpty) {
      double itemRate = double.tryParse(_itemRateController.text) ?? 0.0;
      double discountPercent = double.tryParse(percentageText) ?? 0.0;

      if (itemRate > 0 && discountPercent > 0) {
        double discountAmount = (itemRate * discountPercent) / 100;
        setState(() {
          _discountController.text = discountAmount.toStringAsFixed(2);
          _itemDiscountPrect = discountPercent;
        });
      } else {
        setState(() {
          _discountController.text = '0';
          _itemDiscountPrect = 0.0;
        });
      }
    } else {
      setState(() {
        _discountController.text = '0';
        _itemDiscountPrect = 0.0;
      });
    }
    _calculateTotals();
  }

  void _calculatePercentageFromDiscount(String discountText) {
    if (discountText.isNotEmpty) {
      double itemRate = double.tryParse(_itemRateController.text) ?? 0.0;
      double discountAmount = double.tryParse(discountText) ?? 0.0;

      if (itemRate > 0 && discountAmount > 0) {
        double discountPercent = (discountAmount / itemRate) * 100;
        setState(() {
          _itemDiscountPrect = discountPercent;
        });
      } else {
        setState(() {
          _itemDiscountPrect = 0.0;
        });
      }
    } else {
      setState(() {
        _itemDiscountPrect = 0.0;
      });
    }
    _calculateTotals();
  }

  void _calculateTotals() {
    double itemRate = double.tryParse(_itemRateController.text) ?? 0.0;
    double quantity = double.tryParse(_quantityController.text) ?? 0.0;
    double discount = _discountController.text.isEmpty
        ? 0.0
        : double.tryParse(_discountController.text) ?? 0.0;

    totalDiscount = discount * quantity;
    totalPrice = (itemRate * quantity) - totalDiscount;

    // Update the UI
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: AlertDialog(
        title: const Text('Add Item'),
        content: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Searchable item field
                    TextField(
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: 'Select Item',
                        suffixIcon: Icon(Icons.search),
                      ),
                      controller: _itemNameController,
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
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _itemRateController,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                              labelText: 'Item Rate',
                            ),
                            readOnly: true,
                            keyboardType: TextInputType.number,
                            onChanged: (value) {
                              // Recalculate discount if percentage exists
                              if (_itemDiscountPrect > 0) {
                                _calculateDiscountFromPercentage(
                                  _itemDiscountPrect.toString(),
                                );
                              }
                              _calculateTotals();
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Percentage input field
                    TextFormField(
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: 'Enter Discount Percentage',
                        suffixText: '%',
                      ),
                      keyboardType: TextInputType.number,
                      onChanged: (value) {
                        _calculateDiscountFromPercentage(value);
                      },
                    ),

                    const SizedBox(height: 10),

                    // Combined discount field with percentage and amount
                    TextFormField(
                      controller: _discountController,
                      decoration: InputDecoration(
                        border: const OutlineInputBorder(),
                        labelText: 'Discount For One Item',
                        suffixText: _itemDiscountPrect > 0
                            ? '${_itemDiscountPrect.toStringAsFixed(2)}%'
                            : null,
                        suffixStyle: TextStyle(
                          color: Theme.of(context).primaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      keyboardType: TextInputType.number,
                      onChanged: (value) {
                        _calculatePercentageFromDiscount(value);
                      },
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
                        // Check if onHand is available
                        final onHand =
                            double.tryParse(_onHandController.text) ?? 0;
                        if (quantity > onHand) {
                          return 'Quantity exceeds available stock';
                        }
                        return null;
                      },
                      onChanged: (value) {
                        setState(() {
                          _calculateTotals();
                        });
                      },
                    ),
                    const SizedBox(height: 10),

                    const SizedBox(height: 20),

                    // Totals display with better styling
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color.fromARGB(20, 245, 245, 245),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: const Color.fromARGB(100, 224, 224, 224),
                        ),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Total Discount:'),
                              Text('Rs.${totalDiscount.toStringAsFixed(2)}'),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Total Price:',
                                style: TextStyle(fontSize: 16),
                              ),
                              Text(
                                'Rs.${totalPrice.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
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
                    double.tryParse(_onHandController.text) ?? 0.0;
                final double quantity =
                    double.tryParse(_quantityController.text) ?? 0.0;

                if (_selectedItem == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please select an item')),
                  );
                  return;
                }

                Navigator.of(context).pop({
                  'itemName': _selectedItem!['itemName'],
                  'itemCode': _selectedItem!['itemCode'],
                  'quantity': quantity,
                  'itemRate': double.tryParse(_itemRateController.text) ?? 0.0,
                  'totalPrice': totalPrice,
                  'Discount': double.tryParse(_discountController.text) ?? 0.0,
                  'itemDiscountPrect': _itemDiscountPrect,
                  'onHand': onHand,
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
