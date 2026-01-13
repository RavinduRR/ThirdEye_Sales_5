import 'dart:convert';
import 'dart:core';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:sales_5/Screen/InvoicePages/AddItem.dart';
import 'package:sales_5/Screen/InvoicePages/FreeIssue.dart';
import 'package:sales_5/Screen/InvoicePages/Invoice.dart';
import 'package:sales_5/Screen/InvoicePages/Payment.dart';
import 'package:sales_5/Screen/InvoicePages/Return.dart';
import 'package:sales_5/Screen/InvoicePages/SavedInvoicesPage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EditInvoice extends StatefulWidget {
  const EditInvoice({super.key});

  @override
  _InvoicePageState createState() => _InvoicePageState();
}

class _InvoicePageState extends State<EditInvoice> {
  List<Map<String, dynamic>> _customers = []; // Store fetched customers
  List<Map<String, dynamic>> _addedItems = [];
  List<Map<String, dynamic>> _returnedItems = [];
  List<Map<String, dynamic>> _freeIssue = [];
  double _cash = 0.0;
  double _cheque = 0.0;
  double _balance = 0.0;
  String _invoiceNo = '';
  String _name = '';
  String _address = '';
  String? _selectedCustomer;
  final String _chequeNo = '';
  final String _chequeDate = '';
  final String _chequeBank = '';
  final String _chequeBranch = '';

  List<Map<String, dynamic>> _savedInvoices = [];
  Map<String, dynamic> _currentInvoice = {}; // For storing current invoice data
  int? _editingIndex;

  @override
  void initState() {
    super.initState();
    _loadSavedInvoices(); // Load saved invoices
    _loadStoredCustomers(); // Load customers from SharedPreferences
    _getInitialInvoiceNumber(); // Fetch the initial invoice number
  }

  // Load saved invoices from shared preferences
  Future<void> _loadSavedInvoices() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? savedInvoices = prefs.getString('savedInvoices');
    setState(() {
      _savedInvoices = List<Map<String, dynamic>>.from(
        json.decode(savedInvoices!),
      );
    });
  }

  // Load customers from SharedPreferences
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

  Future<void> _saveInvoice() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    Map<String, dynamic> newInvoice = {
      'route': _invoiceNo,
      'name': _name,
      'address': _address,
      'addedItems': _addedItems,
      'returnedItems': _returnedItems,
      'freeIssue': _freeIssue,
      'cash': _cash,
      'cheque': _cheque,
      'balance': _balance,
      'chequeNo': _chequeNo,
      'chequeDate': _chequeDate,
      'chequeBank': _chequeBank,
      'chequeBranch': _chequeBranch,
    };

    String? savedInvoicesString = prefs.getString('savedInvoices');
    List<Map<String, dynamic>> savedInvoices = [];

    savedInvoices = List<Map<String, dynamic>>.from(
      json.decode(savedInvoicesString!),
    );

    String? newSerialNumber;

    if (savedInvoices.isNotEmpty) {
      // Use the last serial number from saved invoices
      String lastSerial = savedInvoices.last['serial'];
      newSerialNumber = getNextSerialNumber(lastSerial);
    } else {
      // Call API to get a new serial number
      newSerialNumber = await _getSerialNumberFromAPI(newInvoice);
    }

    if (newSerialNumber != null) {
      newInvoice['serial'] = newSerialNumber;

      // Save the invoice locally
      savedInvoices.add(newInvoice);
      await prefs.setString('savedInvoices', json.encode(savedInvoices));

      // Show confirmation
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Invoice saved successfully! Serial: $newSerialNumber'),
        ),
      );

      // Reset editing state
      setState(() {
        _editingIndex = null;
        _currentInvoice = {};
        _addedItems.clear();
        _returnedItems.clear();
        _freeIssue.clear();
        _cash = 0.0;
        _cheque = 0.0;
        _balance = 0.0;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to get serial number.')),
      );
    }
  }

  //..............................................show invoice no

  // Fetch the initial invoice number
  Future<void> _getInitialInvoiceNumber() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? savedInvoicesString = prefs.getString('savedInvoices');
    List<Map<String, dynamic>> savedInvoices = [];

    savedInvoices = List<Map<String, dynamic>>.from(
      json.decode(savedInvoicesString!),
    );

    String? newSerialNumber;

    if (savedInvoices.isNotEmpty) {
      // Use the last serial number from saved invoices
      String lastSerial = savedInvoices.last['serial'];
      newSerialNumber = getNextSerialNumber(lastSerial);
    } else {
      // Call API to get a new serial number
      newSerialNumber = await _getSerialNumberFromAPI({});
    }

    if (newSerialNumber != null) {
      setState(() {
        _invoiceNo =
            newSerialNumber!; // Set the invoice number to the invoiceNo variable
      });
    }
  }

  String getNextSerialNumber(String lastSerial) {
    final parts = lastSerial.split('/');
    final numberPart = int.parse(parts[1]);
    final newNumberPart = numberPart + 1;
    return '${parts[0]}/${newNumberPart.toString().padLeft(5, '0')}'; // Ensure 5 digits
  }

  Future<String?> _getSerialNumberFromAPI(
    Map<String, dynamic> invoiceData,
  ) async {
    const storage = FlutterSecureStorage();
    final token1 = await storage.read(key: 'token1');
    final token2 = await storage.read(key: 'token2');

    if (token1 == null || token2 == null) {
      throw Exception('Tokens not found');
    }

    try {
      final response = await http.post(
        Uri.parse('http://208.117.85.251/main_api/Api/invSerial'),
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
                'Failed to save invoice: ${responseData['message']}',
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

  // Navigate to Saved Invoices Page
  Future<void> _viewSavedInvoices() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SavedInvoicesPage()),
    );

    // Check if the result contains an invoice and index for editing
    if (result != null && result['invoice'] != null) {
      final int index = result['index'];
      if (index >= 0 && index < _savedInvoices.length) {
        setState(() {
          _currentInvoice = result['invoice'];
          _editingIndex = index; // Set the editing index
          _invoiceNo = _currentInvoice['Invoice No'];
          _name = _currentInvoice['name'];
          _address = _currentInvoice['address'];
          _addedItems = List<Map<String, dynamic>>.from(
            _currentInvoice['addedItems'],
          );
          _returnedItems = List<Map<String, dynamic>>.from(
            _currentInvoice['returnedItems'],
          );
          _freeIssue = List<Map<String, dynamic>>.from(
            _currentInvoice['freeIssue'],
          );
          _cash = _currentInvoice['cash'];
          _cheque = _currentInvoice['cheque'];
          _balance = _currentInvoice['balance'];
        });
      } else {
        // Handle invalid index case
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Invalid invoice index for editing.')),
        );
      }
    }
  }

  void _addItem(Map<String, dynamic> newItem) {
    setState(() {
      _addedItems.add(newItem);
    });
  }

  void _addReturn(Map<String, dynamic> returnItem) {
    setState(() {
      _returnedItems.add(returnItem);
    });
  }

  void _addFree(Map<String, dynamic> freeItem) {
    setState(() {
      _freeIssue.add(freeItem);
    });
  }

  void _removeItem(int index) {
    setState(() {
      _addedItems.removeAt(index);
    });
  }

  void _removeReturn(int index) {
    setState(() {
      _returnedItems.removeAt(index);
    });
  }

  void _removeFreeIssue(int index) {
    setState(() {
      _freeIssue.removeAt(index);
    });
  }

  void _setPaymentDetails(Map<String, dynamic> paymentData) {
    setState(() {
      _cash = paymentData['cash'];
      _cheque = paymentData['cheque'];
      _balance = paymentData['balance'];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Invoice'),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 39, 180, 235),
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 18),
            ),
            onPressed: _viewSavedInvoices,
            child: const Text('Save Invoices'),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 10),

              buildDetailsField('Invoice No ', initialValue: _invoiceNo),

              const SizedBox(height: 20),

              // Customer Dropdown
              buildCustomerDropdown(),

              const SizedBox(height: 20),

              // Address Field
              buildAddressField('Address', initialValue: _address),

              const SizedBox(height: 20),

              // Add Item Button with popup
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.lightGreen,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: () async {
                  final result = await showDialog<Map<String, dynamic>>(
                    context: context,
                    builder: (context) => const AddItemDialog(),
                  );

                  if (result != null) {
                    _addItem(result); // Add the item to the list
                  }
                },
                child: const Text('Add Item'),
              ),

              // Display added items in a table with delete icon
              _addedItems.isNotEmpty
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        buildTableHeader([
                          'Item Name',
                          'Qty',
                          'Rate',
                          'Total',
                          '',
                        ]),
                        ..._addedItems.asMap().entries.map((entry) {
                          int index = entry.key;
                          Map<String, dynamic> item = entry.value;
                          return buildTableRowAdd(
                            item['itemName'],
                            item['quantity'].toString(),
                            item['itemRate'].toString(),
                            item['totalPrice'].toStringAsFixed(2),
                            () =>
                                _removeItem(index), // Pass the delete function
                          );
                        }),
                        const Divider(),

                        // Display total price
                        Padding(
                          padding: const EdgeInsets.only(top: 1.0),
                          child: Text(
                            'Total: Rs.${calculateItemTotal().toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.right,
                          ),
                        ),
                      ],
                    )
                  : const Center(child: Text('No items added yet')),

              const SizedBox(height: 20),

              // Return Button
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.lightGreen,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: () async {
                  final result = await showDialog<Map<String, dynamic>>(
                    context: context,
                    builder: (context) => const Return(),
                  );

                  if (result != null) {
                    _addReturn(result); // Add the returned item to the list
                  }
                },
                child: const Text('Add Return'),
              ),

              // Display return items in a table with delete icon
              _returnedItems.isNotEmpty
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        buildTableHeader([
                          'Item Name',
                          'Qty',
                          'Rate',
                          'Total Returns',
                        ]),
                        ..._returnedItems.asMap().entries.map((entry) {
                          int index = entry.key;
                          Map<String, dynamic> item = entry.value;
                          return buildTableRowReturn(
                            item['itemName'] ?? 'Unknown',
                            item['quantity'].toString(),
                            item['itemRate'].toString(),
                            item['totalReturns'].toStringAsFixed(2),
                            () => _removeReturn(
                              index,
                            ), // Pass the delete function
                          );
                        }),
                        const Divider(),
                        // Display total price
                        Padding(
                          padding: const EdgeInsets.only(top: 1.0),
                          child: Text(
                            'Total: Rs.${calculateReturnTotal().toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.right,
                          ),
                        ),
                      ],
                    )
                  : const Center(child: Text('No return items added yet')),

              const SizedBox(height: 20),

              // Free Issue Button
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.lightGreen,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: () async {
                  final result = await showDialog<Map<String, dynamic>>(
                    context: context,
                    builder: (context) => const FreeIssue(),
                  );

                  if (result != null) {
                    _addFree(result); // Add the free issue item to the list
                  }
                },
                child: const Text('Free Issue'),
              ),

              // Display free issue items in a table with delete icon
              _freeIssue.isNotEmpty
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        buildTableHeader(['Item Name', 'Quantity']),
                        ..._freeIssue.asMap().entries.map((entry) {
                          int index = entry.key;
                          Map<String, dynamic> item = entry.value;
                          return buildTableRowFree(
                            item['itemName'] ?? 'Unknown',
                            item['quantity'].toString(),
                            () => _removeFreeIssue(
                              index,
                            ), // Pass the delete function
                          );
                        }),
                      ],
                    )
                  : const Center(child: Text('No free issues added yet.')),

              const SizedBox(height: 20),

              // Payment Button
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.lightGreen,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: () async {
                  final result = await showDialog<Map<String, dynamic>>(
                    context: context,
                    builder: (context) => Payment(
                      totalPrice: calculateItemTotal(),
                      totalReturn: calculateReturnTotal(),
                      totalDiscount: calculateDiscountTotal(),
                      total: calculateTotal(),
                    ),
                  );

                  if (result != null) {
                    _setPaymentDetails(result); // Store payment details
                  }
                },
                child: const Text('Payment'),
              ),

              const SizedBox(height: 20),

              Padding(
                padding: const EdgeInsets.only(top: 1.0),
                child: Text(
                  'Final Total: Rs.${calculateTotal().toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.right,
                ),
              ),
              const SizedBox(height: 10),

              // Display Payment details (Cash, Cheque, Balance)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  buildSummaryRow('Cash:', _cash ?? 0.0), // Show 0.0 if null
                  buildSummaryRow(
                    'Cheque:',
                    _cheque ?? 0.0,
                  ), // Show 0.0 if null
                  const Divider(),
                  buildSummaryRow(
                    'Balance:',
                    _balance ?? 0.0,
                  ), // Show 0.0 if null
                ],
              ),

              const SizedBox(height: 10),

              // Print and Create Buttons
              Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 226, 228, 108),
                      padding: const EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: 40,
                      ),
                    ),
                    onPressed: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => Invoice(
                            addedItems: _addedItems,
                            returnedItems: _returnedItems,
                            freeIssue: _freeIssue,
                            cash: _cash,
                            cheque: _cheque,
                            balance: _balance,
                            totalPrice: calculateItemTotal(),
                            totalReturn: calculateReturnTotal(),
                            totalDiscount: calculateDiscountTotal(),
                            total: calculateTotal(),
                            route: _invoiceNo,
                            name: _name,
                            address: _address,
                            chequeNo: _chequeNo,
                            chequeDate: _chequeDate,
                            chequeBank: _chequeBank,
                            chequeBranch: _chequeBranch,
                            location: '',
                          ),
                        ),
                      );

                      if (result != null) {
                        _addItem(result); // Add the item to the list
                      }
                    },
                    child: const Text('Invoice'),
                  ),
                  const SizedBox(height: 10),

                  // Save Button
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 230, 147, 147),
                      padding: const EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: 40,
                      ),
                    ),
                    onPressed: _saveInvoice,
                    child: const Text('Save Invoice'),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Details Field
  // Details Field
  Widget buildDetailsField(String label, {String? initialValue}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 5),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(8),
          ),
          child: TextField(
            maxLines: 1,
            decoration: const InputDecoration.collapsed(hintText: ''),
            onChanged: (value) {
              if (label == 'Invoice No ') {
                _invoiceNo =
                    value; // This will allow the user to edit the invoice number if needed
              }
            },
            controller: TextEditingController(
              text: _invoiceNo,
            ), // Set the initial value
            readOnly:
                true, // Make it read-only if you don't want the user to edit it
          ),
        ),
      ],
    );
  }

  // Dropdown for selecting customer
  Widget buildCustomerDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Customer Name',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 5),
        Container(
          padding: const EdgeInsets.all(1),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(8),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              hint: const Text(' Select Customer'),
              value: _selectedCustomer,
              onChanged: (String? newValue) {
                setState(() {
                  _selectedCustomer = newValue;
                  // Find the selected customer in the list to update the name and address variables
                  if (newValue != null) {
                    final selectedCustomer = _customers.firstWhere(
                      (customer) => customer['cuscode'] == newValue,
                    );
                    _name =
                        selectedCustomer['cusname']; // Update the name variable
                    _address =
                        selectedCustomer['address']; // Update the address variable
                  }
                });
              },
              items: _customers.map<DropdownMenuItem<String>>((
                Map<String, dynamic> customer,
              ) {
                return DropdownMenuItem<String>(
                  value: customer['cuscode'], // Use customer code as the value
                  child: Text(
                    '${customer['cuscode']} - ${customer['cusname']}',
                  ), // Display code and name
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  // Address Field
  Widget buildAddressField(String label, {String? initialValue}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 5),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(8),
          ),
          child: TextField(
            maxLines: 3,
            decoration: const InputDecoration.collapsed(hintText: ''),
            onChanged: (value) {
              _address = value; // Update the address variable as the user types
            },
            controller: TextEditingController(
              text: _address,
            ), // Set the initial value
          ),
        ),
      ],
    );
  }

  // Button
  Widget buildButton(String label, Color color, {int flex = 0}) {
    return Expanded(
      flex: flex,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          padding: const EdgeInsets.symmetric(vertical: 16),
          textStyle: const TextStyle(fontSize: 16),
        ),
        onPressed: () {},
        child: Text(label),
      ),
    );
  }

  // Table Header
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

  // Build row with delete icon for added items
  Widget buildTableRowAdd(
    String itemName,
    String quantity,
    String itemRate,
    String total,
    VoidCallback onDelete,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(child: Text(itemName, textAlign: TextAlign.center)),
        Expanded(child: Text(quantity, textAlign: TextAlign.center)),
        Expanded(child: Text(itemRate, textAlign: TextAlign.center)),
        Expanded(child: Text(total, textAlign: TextAlign.center)),
        IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: onDelete,
        ),
      ],
    );
  }

  // Build row with delete icon for returned items
  Widget buildTableRowReturn(
    String itemName,
    String quantity,
    String itemRate,
    String total,
    VoidCallback onDelete,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(child: Text(itemName, textAlign: TextAlign.center)),
        Expanded(child: Text(quantity, textAlign: TextAlign.center)),
        Expanded(child: Text(itemRate, textAlign: TextAlign.center)),
        Expanded(child: Text(total, textAlign: TextAlign.center)),
        IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: onDelete,
        ),
      ],
    );
  }

  // Build row with delete icon for free issue items
  Widget buildTableRowFree(
    String itemName,
    String quantity,
    VoidCallback onDelete,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(child: Text(itemName, textAlign: TextAlign.center)),
        Expanded(child: Text(quantity, textAlign: TextAlign.center)),
        IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: onDelete,
        ),
      ],
    );
  }

  // Helper method to display summary rows
  Widget buildSummaryRow(String label, double value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value.toStringAsFixed(2)),
        ],
      ),
    );
  }

  // Function to calculate total price
  double calculateItemTotal() {
    double total = 0;
    for (var item in _addedItems) {
      double totalPrice = item['totalPrice'] ?? 0;
      total += (totalPrice);
    }
    return total;
  }

  // Function to calculate total return
  double calculateReturnTotal() {
    double total = 0;
    for (var item in _returnedItems) {
      double totalReturn = item['totalReturns'] ?? 0;
      total += (totalReturn);
    }
    return total;
  }

  // Function to calculate total price
  double calculateDiscountTotal() {
    double total = 0;
    for (var item in _addedItems) {
      double totalDiscount = item['totalDiscount'] ?? 0;
      total += (totalDiscount);
    }
    return total;
  }

  double calculateTotal() {
    double totalPrice = 0;
    double totalReturn = 0;

    // Calculate total price from added items
    for (var item in _addedItems) {
      double itemTotalPrice = item['totalPrice'] ?? 0;
      totalPrice += itemTotalPrice;
    }

    // Calculate total from returned items
    for (var item in _returnedItems) {
      double itemTotalReturn = item['totalReturns'] ?? 0;
      totalReturn += itemTotalReturn;
    }

    // Final total = Total added items - Total returned items
    return totalPrice - totalReturn;
  }
}
