import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:sales_5/Screen/InvoicePages/Payment.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sales_5/Screen/InvoicePages/Invoice.dart';

class NewInvoicePage extends StatefulWidget {
  const NewInvoicePage({super.key});

  @override
  _NewInvoicePageState createState() => _NewInvoicePageState();
}

class _NewInvoicePageState extends State<NewInvoicePage> {
  List<Map<String, dynamic>> _addedItems = [];
  String _invoiceNo = '';
  String _name = '';
  String _address = '';
  final String _location = '';
  String? _selectedCustomer;
  List<Map<String, dynamic>> _customers = [];
  List<Map<String, dynamic>> _availableItems = [];
  List<Map<String, dynamic>> _filteredItems = [];
  bool _isLoading = true;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  final TextEditingController _searchController = TextEditingController();

  double _cash = 0.0;
  double _cheque = 0.0;
  double _balance = 0.0;
  String _chequeNo = '';
  String _chequeDate = '';
  String _chequeBank = '';
  String _chequeBranch = '';

  bool _isEditing = false;
  int _editIndex = -1;
  Map<String, dynamic> _editInvoiceData = {};

  @override
  void initState() {
    super.initState();
    _loadStoredCustomers();
    _loadAvailableItems();
    _searchController.addListener(_filterItems);

    // Check if we're editing an existing invoice
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      if (args != null && args['isEditing'] == true) {
        _isEditing = true;
        _editIndex = (args['index'] as int?) ?? -1;
        _editInvoiceData = Map<String, dynamic>.from(args['invoice'] ?? {});
        _loadEditData();
      } else {
        // Only get new serial number if NOT editing
        _getInitialInvoiceNumber();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterItems() {
    final query = _searchController.text.toLowerCase();
    if (query.isEmpty) {
      setState(() {
        _filteredItems = List.from(_availableItems);
      });
    } else {
      setState(() {
        _filteredItems = _availableItems
            .where(
              (item) =>
                  (item['itemName']?.toString() ?? '').toLowerCase().contains(
                    query,
                  ) ||
                  (item['itemCode']?.toString() ?? '').toLowerCase().contains(
                    query,
                  ),
            )
            .toList();
      });
    }
  }

  void _loadEditData() {
    if (_editInvoiceData.isNotEmpty) {
      setState(() {
        // Keep the original serial number when editing
        _invoiceNo = _editInvoiceData['serial']?.toString() ?? '';
        _name = _editInvoiceData['name']?.toString() ?? '';
        _address = _editInvoiceData['address']?.toString() ?? '';

        // Load items - handle the different data structure
        final List<dynamic> addedItems = _editInvoiceData['addedItems'] ?? [];
        _addedItems = addedItems.map((item) {
          // Convert from InvoicePage format to NewInvoicePage format
          return {
            'name':
                item['itemName']?.toString() ??
                item['name']?.toString() ??
                'Unknown Item',
            'price':
                (item['itemRate'] as num?)?.toDouble() ??
                (item['price'] as num?)?.toDouble() ??
                0.0,
            'quantity': (item['quantity'] as num?)?.toDouble() ?? 1.0,
            'total':
                (item['totalPrice'] as num?)?.toDouble() ??
                (item['total'] as num?)?.toDouble() ??
                0.0,
            'itemCode': item['itemCode']?.toString() ?? '',
          };
        }).toList();

        // Load payment details with null safety
        _cash = (_editInvoiceData['cash'] as num?)?.toDouble() ?? 0.0;
        _cheque = (_editInvoiceData['cheque'] as num?)?.toDouble() ?? 0.0;
        _balance = (_editInvoiceData['balance'] as num?)?.toDouble() ?? 0.0;
        _chequeNo = _editInvoiceData['chequeNo']?.toString() ?? '';
        _chequeDate = _editInvoiceData['chequeDate']?.toString() ?? '';
        _chequeBank = _editInvoiceData['chequeBank']?.toString() ?? '';
        _chequeBranch = _editInvoiceData['chequeBranch']?.toString() ?? '';
      });
    }
  }

  // Calculate the number of columns based on screen width
  int _getCrossAxisCount(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 1200) return 4;
    if (screenWidth > 800) return 3;
    if (screenWidth > 500) return 2;
    return 1;
  }

  // Calculate the child aspect ratio based on content
  double _getChildAspectRatio(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final crossAxisCount = _getCrossAxisCount(context);
    final itemWidth = screenWidth / crossAxisCount - 20; // Account for padding

    // Calculate height based on content (item name, price, stock)
    // We'll estimate the height needed for the content
    const textHeight = 20.0; // Approximate height per text line
    const padding = 16.0; // Vertical padding
    const spacing = 8.0; // Spacing between elements

    // 3 lines of text + padding + spacing
    final estimatedHeight = (textHeight * 3) + padding + (spacing * 2);

    return itemWidth / estimatedHeight;
  }

  Future<void> _loadStoredCustomers() async {
    final prefs = await SharedPreferences.getInstance();
    final storedCustomers = prefs.getString('customers');

    if (storedCustomers != null) {
      setState(() {
        _customers = List<Map<String, dynamic>>.from(
          jsonDecode(storedCustomers),
        ).cast<Map<String, dynamic>>();
      });
    }
  }

  Future<void> _loadAvailableItems() async {
    final token1 = await _storage.read(key: 'token1');
    final token2 = await _storage.read(key: 'token2');

    if (token1 == null || token2 == null) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Authentication tokens not found')),
      );
      return;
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
            // Show all items, not just those with stock
            _availableItems = List<Map<String, dynamic>>.from(
              decodedResponse['itemlist'],
            );
            _filteredItems = List.from(_availableItems);
            _isLoading = false;
          });
        } else {
          setState(() {
            _isLoading = false;
            _availableItems = [];
            _filteredItems = [];
          });
        }
      } else {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading products: ${response.reasonPhrase}'),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error loading products: $e')));
    }
  }

  Future<void> _getInitialInvoiceNumber() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? savedInvoicesString = prefs.getString('savedInvoices');
    List<Map<String, dynamic>> savedInvoices = [];

    // FIX: Properly handle the case where savedInvoicesString might be null
    if (savedInvoicesString != null && savedInvoicesString.isNotEmpty) {
      try {
        final decoded = json.decode(savedInvoicesString);
        if (decoded is List) {
          savedInvoices = List<Map<String, dynamic>>.from(decoded);
        }
      } catch (e) {
        print('Error decoding saved invoices: $e');
        savedInvoices = [];
      }
    }

    String? newSerialNumber;

    if (savedInvoices.isNotEmpty) {
      String lastSerial = savedInvoices.last['serial'];
      newSerialNumber = _getNextSerialNumber(lastSerial);
    } else {
      // Call API to get a new serial number
      newSerialNumber = await _getSerialNumberFromAPI({});
    }

    if (newSerialNumber != null) {
      setState(() {
        _invoiceNo = newSerialNumber ?? '[]';
      });
    }
  }

  String _getNextSerialNumber(String lastSerial) {
    final parts = lastSerial.split('/');
    final numberPart = int.parse(parts[1]);
    final newNumberPart = numberPart + 1;
    return '${parts[0]}/${newNumberPart.toString().padLeft(5, '0')}';
  }

  Future<String?> _getSerialNumberFromAPI(
    Map<String, dynamic> invoiceData,
  ) async {
    final token1 = await _storage.read(key: 'token1');
    final token2 = await _storage.read(key: 'token2');

    if (token1 == null || token2 == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Tokens not found')));
      return null;
    }

    try {
      final response = await http.post(
        Uri.parse('https://208.117.85.251/main_api/Api/invSerial2'),
        headers: {'api-key': token2, 'Content-Type': 'application/json'},
        body: jsonEncode({'tokenX': token1, 'invoiceData': invoiceData}),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        if (responseData['result'] == 'success') {
          return responseData['invSerial'][0]['prefix'];
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Failed to get serial number: ${responseData['message']}',
              ),
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${response.reasonPhrase}')),
        );
      }
    } catch (error) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('An error occurred: $error')));
    }
    return null;
  }

  void _addItem(Map<String, dynamic> item) {
    // Check if item already exists in cart
    final existingIndex = _addedItems.indexWhere(
      (i) => i['name'] == item['itemName'],
    );

    if (existingIndex >= 0) {
      // Increment quantity if item exists
      setState(() {
        _addedItems[existingIndex]['quantity'] += 1;
        _addedItems[existingIndex]['total'] =
            _addedItems[existingIndex]['quantity'] *
            _addedItems[existingIndex]['price'];
      });
    } else {
      // Add new item with quantity 1
      setState(() {
        _addedItems.add({
          'name': item['itemName'],
          'price': double.tryParse(item['itemRate']?.toString() ?? '0') ?? 0,
          'quantity': 1,
          'total': double.tryParse(item['itemRate']?.toString() ?? '0') ?? 0,
          'itemCode': item['itemCode'],
        });
      });
    }
  }

  void _removeItem(int index) {
    setState(() {
      if (_addedItems[index]['quantity'] > 1) {
        // Decrement quantity
        _addedItems[index]['quantity'] -= 1;
        _addedItems[index]['total'] =
            _addedItems[index]['quantity'] * _addedItems[index]['price'];
      } else {
        // Remove item completely
        _addedItems.removeAt(index);
      }
    });
  }

  void _clearOrder() {
    setState(() {
      _addedItems.clear();
    });
  }

  double _calculateTotal() {
    double total = 0;
    for (var item in _addedItems) {
      // Use either 'total' or calculate from price * quantity
      double itemTotal =
          (item['total'] as num?)?.toDouble() ??
          ((item['price'] as num?)?.toDouble() ?? 0.0) *
              ((item['quantity'] as num?)?.toDouble() ?? 0.0);
      total += itemTotal;
    }
    return total;
  }

  // Calculate balance (total - cash - cheque)
  double _calculateBalance() {
    return _calculateTotal() - _cash - _cheque;
  }

  void _showSearchableCustomerDialog(BuildContext context) {
    TextEditingController searchController = TextEditingController();
    List<Map<String, dynamic>> filteredCustomers = List.from(_customers);

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Select Customer'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: searchController,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: 'Search customer',
                      prefixIcon: Icon(Icons.search),
                    ),
                    onChanged: (value) {
                      setState(() {
                        filteredCustomers = _customers
                            .where(
                              (customer) =>
                                  (customer['cusname']?.toString() ?? '')
                                      .toLowerCase()
                                      .contains(value.toLowerCase()) ||
                                  (customer['cuscode']?.toString() ?? '')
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
                    child: filteredCustomers.isEmpty
                        ? const Center(child: Text('No customers found'))
                        : ListView.builder(
                            itemCount: filteredCustomers.length,
                            itemBuilder: (context, index) {
                              final customer = filteredCustomers[index];
                              return ListTile(
                                title: Text(
                                  customer['cusname'] ?? 'Unknown Customer',
                                ),
                                subtitle: Text(
                                  customer['address'] ?? 'No Address',
                                ),
                                onTap: () {
                                  // FIX: Set both name and address from customer data
                                  setState(() {
                                    _selectedCustomer = customer['cuscode'];
                                    _name = customer['cusname'] ?? '';
                                    _address =
                                        customer['address'] ??
                                        ''; // This was missing
                                  });
                                  Navigator.pop(context);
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
    ).then((_) {
      setState(() {});
    });
  }

  Future<void> _showPaymentDialog() async {
    if (_addedItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one item first')),
      );
      return;
    }

    final paymentData = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => Payment(
        totalPrice: _calculateTotal(),
        totalReturn: 0.0, // You can modify this if you have returns
        totalDiscount: 0.0, // You can modify this if you have discounts
        total: _calculateTotal(),
      ),
    );

    if (paymentData != null) {
      setState(() {
        _cash = paymentData['cash'] ?? 0.0;
        _cheque = paymentData['cheque'] ?? 0.0;
        _balance = paymentData['balance'] ?? 0.0;
        _chequeNo = paymentData['chequeNo'] ?? '';
        _chequeDate = paymentData['chequeDate'] ?? '';
        _chequeBank = paymentData['chequeBank'] ?? '';
        _chequeBranch = paymentData['chequeBranch'] ?? '';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Payment details added successfully')),
      );
    }
  }

  // Update the _saveAndPrintInvoice method to include payment details
  Future<void> _saveAndPrintInvoice() async {
    if (_name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a customer first')),
      );
      return;
    }

    if (_addedItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one item')),
      );
      return;
    }

    // Convert items to the format expected by both pages
    List<Map<String, dynamic>> formattedAddedItems = _addedItems.map((item) {
      return {
        'itemCode': item['itemCode']?.toString() ?? '',
        'itemName': item['name']?.toString() ?? 'Unknown Item',
        'itemRate': (item['price'] as num?)?.toDouble() ?? 0.0,
        'quantity': (item['quantity'] as num?)?.toDouble() ?? 0.0,
        'totalPrice': (item['total'] as num?)?.toDouble() ?? 0.0,
        'Discount': 0.0,
      };
    }).toList();

    // Calculate totals
    double totalPrice = _calculateTotal();
    double totalReturn = 0.0;
    double totalDiscount = 0.0;
    double finalTotal = totalPrice - totalReturn;

    // Save invoice to shared preferences
    SharedPreferences prefs = await SharedPreferences.getInstance();
    DateTime now = DateTime.now();
    String formattedDate = "${now.day}/${now.month}/${now.year}";
    String formattedTime = "${now.hour}:${now.minute}";

    // Create invoice with consistent format
    Map<String, dynamic> newInvoice = {
      'serial': _invoiceNo, // This keeps the original serial when editing
      'name': _name,
      'address': _address,
      'addedItems': formattedAddedItems, // Use the converted format
      'returnedItems': [],
      'freeIssue': [],
      'cash': _cash,
      'cheque': _cheque,
      'balance': _balance,
      'chequeNo': _chequeNo,
      'chequeDate': _chequeDate,
      'chequeBank': _chequeBank,
      'chequeBranch': _chequeBranch,
      'totalPrice': totalPrice,
      'totalReturn': totalReturn,
      'totalDiscount': totalDiscount,
      'total': finalTotal,
      'savedDate': formattedDate,
      'savedTime': formattedTime,
      'location': _location,
      'createdIn': 'NewInvoicePage',
    };

    // Get existing invoices
    String? savedInvoicesString = prefs.getString('savedInvoices');
    List<Map<String, dynamic>> savedInvoices = [];

    if (savedInvoicesString != null && savedInvoicesString.isNotEmpty) {
      try {
        final decoded = json.decode(savedInvoicesString);
        if (decoded is List) {
          savedInvoices = List<Map<String, dynamic>>.from(decoded);
        }
      } catch (e) {
        print('Error decoding saved invoices: $e');
        savedInvoices = [];
      }
    }

    if (_isEditing && _editIndex >= 0 && _editIndex < savedInvoices.length) {
      // Update existing invoice
      savedInvoices[_editIndex] = newInvoice;
    } else {
      // Add new invoice
      savedInvoices.add(newInvoice);
    }

    await prefs.setString('savedInvoices', json.encode(savedInvoices));

    // Navigate to print screen
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Invoice(
          addedItems: formattedAddedItems,
          returnedItems: [],
          freeIssue: [],
          cash: _cash,
          cheque: _cheque,
          balance: _balance,
          totalPrice: totalPrice,
          totalReturn: totalReturn,
          totalDiscount: totalDiscount,
          total: finalTotal,
          route: _invoiceNo,
          name: _name,
          address: _address,
          chequeNo: _chequeNo,
          chequeDate: _chequeDate,
          chequeBank: _chequeBank,
          chequeBranch: _chequeBranch,
          location: _location,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double totalAmount = _calculateTotal();
    final double balance = _calculateBalance();

    return Scaffold(
      appBar: AppBar(
        title: const Text('New Invoice', style: TextStyle(color: Colors.white)),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF2a9d8f), Color(0xFF0077b6)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        actions: [
          // Payment button
          IconButton(
            icon: const Icon(Icons.payment, color: Colors.white),
            onPressed: _showPaymentDialog,
            tooltip: 'Add Payment',
          ),
          // Print button
          IconButton(
            icon: const Icon(Icons.print, color: Colors.white),
            onPressed: _saveAndPrintInvoice,
            tooltip: 'Save and Print',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Header section with invoice number and customer
                Container(
                  padding: const EdgeInsets.all(16),
                  color: Colors.grey[100],
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Text(
                            'Invoice No: ',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            _invoiceNo,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      InkWell(
                        onTap: () => _showSearchableCustomerDialog(context),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _name.isNotEmpty
                                          ? _name
                                          : 'Select customer',
                                      style: TextStyle(
                                        color: _name.isNotEmpty
                                            ? Colors.black
                                            : Colors.grey,
                                      ),
                                    ),
                                    if (_address.isNotEmpty)
                                      Text(
                                        _address,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.arrow_drop_down),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Search bar for items
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search items by name or code...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                _filterItems();
                              },
                            )
                          : null,
                    ),
                  ),
                ),

                // Items grid
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final crossAxisCount = _getCrossAxisCount(context);
                      final childAspectRatio = _getChildAspectRatio(context);

                      return _filteredItems.isEmpty &&
                              _searchController.text.isNotEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.search_off,
                                    size: 64,
                                    color: Colors.grey,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'No items found for "${_searchController.text}"',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  TextButton(
                                    onPressed: () {
                                      _searchController.clear();
                                      _filterItems();
                                    },
                                    child: const Text('Clear search'),
                                  ),
                                ],
                              ),
                            )
                          : GridView.builder(
                              padding: const EdgeInsets.all(16),
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: crossAxisCount,
                                    crossAxisSpacing: 10,
                                    mainAxisSpacing: 10,
                                    childAspectRatio: childAspectRatio,
                                  ),
                              itemCount: _filteredItems.length,
                              itemBuilder: (context, index) {
                                final item = _filteredItems[index];
                                final onHand =
                                    double.tryParse(
                                      item['onHand']?.toString() ?? '0',
                                    ) ??
                                    0;
                                final itemRate =
                                    double.tryParse(
                                      item['itemRate']?.toString() ?? '0',
                                    ) ??
                                    0;
                                final itemName =
                                    item['itemName']?.toString() ??
                                    'Unknown Item';
                                final itemCode =
                                    item['itemCode']?.toString() ?? '';

                                return InkWell(
                                  onTap: () => _addItem(item),
                                  onDoubleTap: () {
                                    _addItem(item);
                                    _addItem(item);
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      border: Border.all(color: Colors.grey),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    padding: const EdgeInsets.all(8),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            itemName,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                            textAlign: TextAlign.center,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Rs. ${itemRate.toStringAsFixed(2)}',
                                          style: const TextStyle(
                                            color: Colors.green,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Stock: ${onHand.toStringAsFixed(0)}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: onHand > 0
                                                ? Colors.grey
                                                : Colors.red,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            );
                    },
                  ),
                ),

                // Order summary with payment info
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  margin: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Order Summary',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            'Items: ${_addedItems.length}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (_addedItems.isNotEmpty)
                        Column(
                          children: [
                            ConstrainedBox(
                              constraints: BoxConstraints(
                                maxHeight: _addedItems.length > 3
                                    ? 150
                                    : double.infinity,
                              ),
                              child: ListView(
                                shrinkWrap: true,
                                children: [
                                  ..._addedItems.asMap().entries.map((entry) {
                                    final index = entry.key;
                                    final item = entry.value;
                                    final itemName =
                                        item['name']?.toString() ??
                                        'Unknown Item';
                                    final quantity =
                                        (item['quantity'] as num?)
                                            ?.toDouble() ??
                                        0.0;
                                    final price =
                                        (item['price'] as num?)?.toDouble() ??
                                        0.0;
                                    final total =
                                        (item['total'] as num?)?.toDouble() ??
                                        0.0;

                                    return Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 4,
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            flex: 2,
                                            child: Text(
                                              itemName,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          Expanded(
                                            child: Text(
                                              'x ${quantity.toStringAsFixed(0)}',
                                            ),
                                          ),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.end,
                                              children: [
                                                Text(
                                                  'Rs. ${price.toStringAsFixed(2)}',
                                                ),
                                                Text(
                                                  'Rs. ${total.toStringAsFixed(2)}',
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          IconButton(
                                            icon: const Icon(
                                              Icons.remove,
                                              color: Colors.red,
                                              size: 16,
                                            ),
                                            onPressed: () => _removeItem(index),
                                          ),
                                        ],
                                      ),
                                    );
                                  }),
                                ],
                              ),
                            ),

                            // Show "X more items" message if there are more than 3 items
                            if (_addedItems.length > 3)
                              Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: Text(
                                  '+ ${_addedItems.length - 3} more items',
                                  style: TextStyle(
                                    fontStyle: FontStyle.italic,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ),

                            const Divider(),

                            // Display payment information if available
                            if (_cash > 0 || _cheque > 0)
                              Column(
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text(
                                        'Cash:',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text('Rs. ${_cash.toStringAsFixed(2)}'),
                                    ],
                                  ),
                                  if (_cheque > 0) ...[
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text(
                                          'Cheque:',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          'Rs. ${_cheque.toStringAsFixed(2)}',
                                        ),
                                      ],
                                    ),
                                    if (_chequeNo.isNotEmpty)
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          const Text(
                                            'Cheque No:',
                                            style: TextStyle(fontSize: 12),
                                          ),
                                          Text(
                                            _chequeNo,
                                            style: const TextStyle(
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                  ],
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text(
                                        'Balance:',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        'Rs. ${_balance.toStringAsFixed(2)}',
                                      ),
                                    ],
                                  ),
                                  const Divider(),
                                ],
                              ),
                          ],
                        ),
                    ],
                  ),
                ),

                // ALWAYS SHOW BALANCE AT THE BOTTOM
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: const Color.fromARGB(151, 76, 252, 32),
                    border: Border(
                      top: BorderSide(
                        color: const Color.fromARGB(255, 173, 173, 173)!,
                      ),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        'Rs. ${totalAmount.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),

                // // Show balance amount at the very bottom
                // Container(
                //   padding: const EdgeInsets.symmetric(
                //     horizontal: 16,
                //     vertical: 12,
                //   ),
                //   decoration: BoxDecoration(
                //     color: _calculateBalance() > 0
                //         ? Colors.orange[100]
                //         : Colors.green[100],
                //     border: Border(top: BorderSide(color: Colors.grey[300]!)),
                //   ),
                //   child: Row(
                //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
                //     children: [
                //       Text(
                //         'Balance:',
                //         style: TextStyle(
                //           fontWeight: FontWeight.bold,
                //           fontSize: 16,
                //           color: _calculateBalance() > 0
                //               ? Colors.orange[800]
                //               : Colors.green[800],
                //         ),
                //       ),
                //       Text(
                //         'Rs. ${_calculateBalance().toStringAsFixed(2)}',
                //         style: TextStyle(
                //           fontWeight: FontWeight.bold,
                //           fontSize: 16,
                //           color: _calculateBalance() > 0
                //               ? Colors.orange[800]
                //               : Colors.green[800],
                //         ),
                //       ),
                //     ],
                //   ),
                // ),
              ],
            ),
    );
  }
}
