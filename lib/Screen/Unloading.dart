import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class Unloading extends StatefulWidget {
  const Unloading({super.key});

  @override
  State<Unloading> createState() => _UnloadingState();
}

class _UnloadingState extends State<Unloading> {
  List<String> siteList = [];
  String? toSite;
  String? fromSite;
  bool _isLoading = true;
  bool _productsLoading = true;
  final List<Map<String, dynamic>> _transferItems = [];
  final TextEditingController _memoController = TextEditingController();
  List<dynamic> _products = [];
  List<dynamic> _filteredProducts = [];
  final Map<String, TextEditingController> _quantityControllers = {};
  final Map<String, String> _quantityErrors = {}; // Track validation errors
  final TextEditingController _searchController = TextEditingController();
  bool _showSearch = false;
  final Map<String, bool> _hasQuantityEntered =
      {}; // Track which products have quantity entered
  final Map<String, bool> _exceedsOnHand =
      {}; // Track which products exceed on-hand quantity

  @override
  void initState() {
    super.initState();
    _fetchDefaultSite().then((defaultSite) {});
    _fetchSites();
    _fetchProducts();
  }

  @override
  void dispose() {
    for (var controller in _quantityControllers.values) {
      controller.dispose();
    }
    _memoController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  // Fetch products from the API
  // Fetch products from the API and set fromSite
  Future<void> _fetchProducts() async {
    const storage = FlutterSecureStorage();
    final token1 = await storage.read(key: 'token1');
    final token2 = await storage.read(key: 'token2');

    if (token1 == null || token2 == null) {
      print('Error: Tokens not found');
      setState(() => _productsLoading = false);
      return;
    }

    try {
      final response = await http.post(
        Uri.parse('https://208.117.85.251/main_api/Api/get_itemList'),
        headers: {'api-key': token2, 'Content-Type': 'application/json'},
        body: jsonEncode({'tokenX': token1}),
      );

      print("Products API Response: ${response.body}");

      if (response.statusCode == 200) {
        final decodedResponse = jsonDecode(response.body);
        if (decodedResponse['itemlist'] != null) {
          setState(() {
            _products = decodedResponse['itemlist'] ?? [];
            _filteredProducts = List.from(_products);
            _productsLoading = false;

            // Set fromSite from the first product's site field
            if (_products.isNotEmpty) {
              fromSite = _products[0]['site']?.toString();
              print("From Site set to: $fromSite");
            }

            for (var product in _products) {
              final itemCode = product['itemCode']?.toString() ?? '';
              if (itemCode.isNotEmpty) {
                _quantityControllers[itemCode] = TextEditingController();
                _quantityErrors[itemCode] = '';
                _hasQuantityEntered[itemCode] = false;
                _exceedsOnHand[itemCode] = false;
              }
            }
          });
        } else {
          print("Error: itemlist not found in products response");
          setState(() => _productsLoading = false);
        }
      } else {
        print("Failed to fetch products: ${response.statusCode}");
        setState(() => _productsLoading = false);
      }
    } catch (e) {
      print("Error fetching products: $e");
      setState(() => _productsLoading = false);
    }
  }

  // Filter products based on search query
  void _filterProducts(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredProducts = List.from(_products);
      } else {
        _filteredProducts = _products.where((product) {
          final name = product['itemName']?.toString().toLowerCase() ?? '';
          final code = product['itemCode']?.toString().toLowerCase() ?? '';
          final onHand = product['onHand']?.toString().toLowerCase() ?? '';
          return name.contains(query.toLowerCase()) ||
              code.contains(query.toLowerCase()) ||
              onHand.contains(query.toLowerCase());
        }).toList();
      }
    });
  }

  // Fetch the default site name from the API
  Future<String?> _fetchDefaultSite() async {
    const storage = FlutterSecureStorage();
    final token1 = await storage.read(key: 'token1');
    final token2 = await storage.read(key: 'token2');
    final username = await storage.read(key: 'username');
    final password = await storage.read(key: 'password');

    if (token1 == null || token2 == null) {
      print('Error: Tokens not found');
      return null;
    }

    try {
      final response = await http.post(
        Uri.parse('https://208.117.85.251/main_api/Api/users/login'),
        headers: {'api-key': token2, 'Content-Type': 'application/json'},
        body: jsonEncode({
          'tokenX': token1,
          'username': username,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final decodedResponse = jsonDecode(response.body);
        if (decodedResponse['userSite'] != null) {
          return decodedResponse['userSite'].toString();
        }
      } else {
        print("Failed to fetch default site: ${response.statusCode}");
      }
    } catch (e) {
      print("Error fetching default site: $e");
    }
    return null;
  }

  // Fetch the list of sites from the API
  Future<void> _fetchSites() async {
    const storage = FlutterSecureStorage();
    final token1 = await storage.read(key: 'token1');
    final token2 = await storage.read(key: 'token2');

    if (token1 == null || token2 == null) {
      print('Error: Tokens not found');
      return;
    }

    try {
      final response = await http.post(
        Uri.parse('https://208.117.85.251/main_api/Api/invSerial'),
        headers: {'api-key': token2, 'Content-Type': 'application/json'},
        body: jsonEncode({'tokenX': token1}),
      );

      if (response.statusCode == 200) {
        final decodedResponse = jsonDecode(response.body);
        if (decodedResponse['invSerial'] != null &&
            decodedResponse['invSerial'][0]['siteList'] != null) {
          setState(() {
            siteList = List<String>.from(
              decodedResponse['invSerial'][0]['siteList'].map(
                (site) => site['siteName'].toString(),
              ),
            );
            _isLoading = false;
          });
        } else {
          print("Error: siteList not found");
          setState(() => _isLoading = false);
        }
      } else {
        print("Failed to fetch sites: ${response.statusCode}");
        setState(() => _isLoading = false);
      }
    } catch (e) {
      print("Error fetching sites: $e");
      setState(() => _isLoading = false);
    }
  }

  // Validate quantity input for a product
  String? _validateQuantity(String value, String itemCode, String onHand) {
    if (value.isEmpty) {
      setState(() {
        _hasQuantityEntered[itemCode] = false;
        _exceedsOnHand[itemCode] = false;
      });
      return null;
    }

    final quantity = double.tryParse(value);

    if (quantity == null) {
      setState(() {
        _hasQuantityEntered[itemCode] = true;
        _exceedsOnHand[itemCode] = false;
      });
      return 'Enter a valid number';
    }

    if (quantity <= 0) {
      setState(() {
        _hasQuantityEntered[itemCode] = true;
        _exceedsOnHand[itemCode] = false;
      });
      return 'Quantity must be greater than 0';
    }

    final available = double.tryParse(onHand) ?? 0.0;

    if (quantity > available) {
      setState(() {
        _hasQuantityEntered[itemCode] = true;
        _exceedsOnHand[itemCode] = true;
      });
      return null; // No error, just highlight
    }

    setState(() {
      _hasQuantityEntered[itemCode] = true;
      _exceedsOnHand[itemCode] = false;
    });
    return null; // No error
  }

  // Add transfer items based on entered quantities
  bool _prepareTransferItems() {
    _transferItems.clear();
    bool hasErrors = false;

    for (var product in _products) {
      final itemCode = product['itemCode']?.toString() ?? '';
      final onHand = product['onHand']?.toString() ?? '0';
      final quantityController = _quantityControllers[itemCode];

      if (quantityController != null && quantityController.text.isNotEmpty) {
        // Validate the quantity (but don't check for exceeding on-hand)
        final quantity = double.tryParse(quantityController.text);

        if (quantity == null) {
          setState(() {
            _quantityErrors[itemCode] = 'Enter a valid number';
          });
          hasErrors = true;
          continue;
        }

        if (quantity <= 0) {
          setState(() {
            _quantityErrors[itemCode] = 'Quantity must be greater than 0';
          });
          hasErrors = true;
          continue;
        }

        // Clear any previous errors
        setState(() {
          _quantityErrors[itemCode] = '';
        });

        if (quantity > 0) {
          _transferItems.add({
            'itemCode': itemCode,
            'itemName': product['itemName'] ?? 'Unknown',
            'quantity': quantity,
            'onHand': product['onHand'] ?? 0.0,
          });
        }
      }
    }

    return !hasErrors;
  }

  // Save transfer note to the database
  Future<void> _saveTransferNote() async {
    if (toSite == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select to site.')));
      return;
    }

    // Validate all inputs before proceeding
    bool allValid = _prepareTransferItems();

    if (!allValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please correct the errors before saving.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_transferItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter quantities for at least one item.'),
        ),
      );
      return;
    }

    const storage = FlutterSecureStorage();
    final token1 = await storage.read(key: 'token1');
    final token2 = await storage.read(key: 'token2');
    final username = await storage.read(key: 'username');

    if (token1 == null || token2 == null) {
      print('Error: Tokens not found');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Authentication error. Please log in again.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Get current date in YYYY-MM-DD format
    final now = DateTime.now();
    final formattedDate =
        "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
    final formattedDateTime = now.toIso8601String();

    // Prepare the payload - include both fromsite and tosite
    final payload = {
      "tokenX": token1,
      "date": formattedDate,
      "username": username ?? "user1",
      "datetime": formattedDateTime,
      "memo": _memoController.text,
      "formsite": fromSite,
      "tosite": toSite,
      "itemdata": _transferItems
          .map(
            (item) => {
              "itemCode": item['itemCode'],
              "itemName": item['itemName'],
              "itemQty": item['quantity'].toString(),
            },
          )
          .toList(),
    };

    print("Sending payload: ${jsonEncode(payload)}");

    try {
      final response = await http
          .post(
            Uri.parse('https://208.117.85.251/main_api/Api/save_transferNote'),
            headers: {
              'Content-Type': 'application/json',
              'api-key': token2,
              'Accept': 'application/json',
            },
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 30));

      print("Response status: ${response.statusCode}");
      print("Response body: ${response.body}");

      if (response.statusCode == 200) {
        final responseBody = response.body;
        final decodedResponse = jsonDecode(responseBody);

        if (decodedResponse['result'] == 'success') {
          // Clear only on successful save
          for (var controller in _quantityControllers.values) {
            controller.clear();
          }
          _memoController.clear();
          _transferItems.clear();

          // Clear error states
          setState(() {
            _quantityErrors.clear();
            _hasQuantityEntered.clear();
            _exceedsOnHand.clear();
            for (var key in _quantityControllers.keys) {
              _quantityErrors[key] = '';
              _hasQuantityEntered[key] = false;
              _exceedsOnHand[key] = false;
            }
          });

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Transfer note saved successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Failed to save transfer note: ${decodedResponse['message'] ?? 'Unknown error'}',
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
      } else if (response.statusCode == 500) {
        // Server error - provide more details
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Server error (500). Please contact support. Details: ${response.body}',
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Failed to save transfer note. Status code: ${response.statusCode}',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } on http.ClientException catch (e) {
      print("Client exception: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Network error: ${e.message}'),
          backgroundColor: Colors.red,
        ),
      );
    } on TimeoutException catch (e) {
      print("Timeout exception: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Request timed out. Please try again.'),
          backgroundColor: Colors.red,
        ),
      );
    } catch (e) {
      print("Unexpected error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('An unexpected error occurred: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Search by name, code, or on hand...',
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 12),
              ),
              onChanged: _filterProducts,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () {
              setState(() {
                _showSearch = false;
                _searchController.clear();
                _filteredProducts = List.from(_products);
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildProductList() {
    if (_productsLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_filteredProducts.isEmpty) {
      return Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Products',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: const Icon(Icons.search),
                onPressed: () {
                  setState(() {
                    _showSearch = !_showSearch;
                    if (!_showSearch) {
                      _searchController.clear();
                      _filteredProducts = List.from(_products);
                    }
                  });
                },
              ),
            ],
          ),
          if (_showSearch) _buildSearchBar(),
          const SizedBox(height: 20),
          Center(
            child: Column(
              children: [
                const Icon(Icons.search_off, size: 20, color: Colors.grey),
                const SizedBox(height: 10),
                Text(
                  'No products matching "${_searchController.text}"',
                  style: const TextStyle(fontSize: 16, color: Colors.grey),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Products',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            IconButton(
              icon: const Icon(Icons.search),
              onPressed: () {
                setState(() {
                  _showSearch = !_showSearch;
                  if (!_showSearch) {
                    _searchController.clear();
                    _filteredProducts = List.from(_products);
                  }
                });
              },
            ),
          ],
        ),

        if (_showSearch) _buildSearchBar(),

        const SizedBox(height: 10),

        ..._filteredProducts.map((product) {
          final itemCode = product['itemCode']?.toString() ?? '';
          final onHand = product['onHand']?.toString() ?? '0';
          final hasError = _quantityErrors[itemCode]?.isNotEmpty ?? false;
          final hasQuantity = _hasQuantityEntered[itemCode] ?? false;
          final exceedsOnHand = _exceedsOnHand[itemCode] ?? false;

          return Card(
            margin: const EdgeInsets.symmetric(vertical: 5),
            color: hasError
                ? Colors.red.shade50
                : exceedsOnHand
                ? Colors
                      .orange
                      .shade50 // Highlight products exceeding on-hand
                : hasQuantity
                ? Colors
                      .green
                      .shade50 // Highlight products with quantity entered
                : null,
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Left side: Product info
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product['itemName'] ?? 'Unknown',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Code: ${product['itemCode'] ?? 'N/A'}',
                          style: const TextStyle(fontSize: 14),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'On Hand: $onHand',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[700],
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        if (hasError) ...[
                          const SizedBox(height: 4),
                          Text(
                            _quantityErrors[itemCode]!,
                            style: const TextStyle(
                              color: Colors.red,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  // Right side: Quantity input
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _quantityControllers[itemCode],
                      decoration: InputDecoration(
                        border: const OutlineInputBorder(),
                        labelText: 'Quantity',
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        errorText: hasError ? _quantityErrors[itemCode] : null,
                        errorStyle: const TextStyle(fontSize: 12),
                      ),
                      keyboardType: TextInputType.number,
                      onChanged: (value) {
                        // Validate on change and update error state
                        final error = _validateQuantity(
                          value,
                          itemCode,
                          onHand,
                        );
                        setState(() {
                          _quantityErrors[itemCode] = error ?? '';
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Unloading Form',
          style: TextStyle(color: Colors.white),
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF2a9d8f), Color(0xFF0077b6)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        elevation: 5,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 15),

              // const Text(
              //   'From Site',
              //   style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              // ),
              // const SizedBox(height: 5),
              // Container(
              //   padding: const EdgeInsets.symmetric(
              //     horizontal: 12,
              //     vertical: 16,
              //   ),
              //   decoration: BoxDecoration(
              //     border: Border.all(color: Colors.grey),
              //     borderRadius: BorderRadius.circular(4),
              //   ),
              //   child: Text(
              //     fromSite ?? 'Loading...',
              //     style: TextStyle(
              //       fontSize: 16,
              //       color: fromSite != null ? Colors.black : Colors.grey,
              //     ),
              //   ),
              // ),

              // To Site
              const Text(
                'To Site',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 5),
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : DropdownButtonFormField<String>(
                      initialValue: toSite,
                      items: siteList.map((site) {
                        return DropdownMenuItem(value: site, child: Text(site));
                      }).toList(),
                      onChanged: (value) => setState(() => toSite = value),
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 12),
                      ),
                      validator: (value) {
                        if (value == null) {
                          return 'Please select a destination site';
                        }
                        return null;
                      },
                    ),
              const SizedBox(height: 15),

              // Memo
              const Text(
                'Memo',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 5),
              TextFormField(
                controller: _memoController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Enter memo (optional)',
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                ),
                maxLines: 2,
              ),

              const SizedBox(height: 20),

              // Products List
              _buildProductList(),

              const SizedBox(height: 20),

              // Save Button
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.yellow,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  minimumSize: const Size(double.infinity, 50),
                  foregroundColor: Colors.black,
                ),
                onPressed: _saveTransferNote,
                child: const Text('Save Transfer Note'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
