// import 'dart:convert';
// import 'dart:core';

// import 'package:flutter/material.dart';
// import 'package:flutter_secure_storage/flutter_secure_storage.dart';
// import 'package:http/http.dart' as http;
// import 'package:sales/Screen/InvoicePages/AddItem.dart';
// import 'package:sales/Screen/InvoicePages/FreeIssue.dart';
// import 'package:sales/Screen/InvoicePages/Invoice.dart';
// import 'package:sales/Screen/InvoicePages/Payment.dart';
// import 'package:sales/Screen/InvoicePages/Return.dart';
// import 'package:sales/Screen/InvoicePages/SavedInvoicesPage.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// class InvoicePage extends StatefulWidget {
//   const InvoicePage({super.key});

//   @override
//   _InvoicePageState createState() => _InvoicePageState();
// }

// class _InvoicePageState extends State<InvoicePage> {
//   List<Map<String, dynamic>> _customers = []; // Store fetched customers
//   List<Map<String, dynamic>> _addedItems = [];
//   List<Map<String, dynamic>> _returnedItems = [];
//   List<Map<String, dynamic>> _freeIssue = [];
//   double _cash = 0.0;
//   double _cheque = 0.0;
//   String _chequeNo = '';
//   String _chequeDate = '';
//   String _chequeBank = '';
//   String _chequeBranch = '';
//   double _balance = 0.0;
//   String _invoiceNo = '';
//   String _name = '';
//   String _address = '';
//   String? _selectedCustomer;

//   final TextEditingController _invoiceNoController =
//       TextEditingController(); // Declare the controller

//   List<Map<String, dynamic>> _savedInvoices = [];
//   Map<String, dynamic> _currentInvoice = {}; // For storing current invoice data
//   int? _editingIndex;

//   bool _isEditing = false;

//   @override
//   void initState() {
//     super.initState();
//     _loadStoredCustomers();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       final args =
//           ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
//       if (args != null && args['invoice'] != null) {
//         _handleEditMode(args);
//       } else {
//         _getInitialInvoiceNumber();
//       }
//     });
//   }

//   void _handleEditMode(Map<String, dynamic> args) {
//     final invoice = args['invoice'] as Map<String, dynamic>;
//     final int index = args['index'];

//     setState(() {
//       _currentInvoice = invoice;
//       _editingIndex = index;
//       _isEditing = true;
//       _invoiceNo = invoice['invoiceNo'] ?? '';
//       _name = invoice['name'] ?? 'Unknown Customer';
//       _address = invoice['address'] ?? 'No Address';
//       _addedItems = List<Map<String, dynamic>>.from(
//         invoice['addedItems'] ?? [],
//       );
//       _returnedItems = List<Map<String, dynamic>>.from(
//         invoice['returnedItems'] ?? [],
//       );
//       _freeIssue = List<Map<String, dynamic>>.from(invoice['freeIssue'] ?? []);
//       _cash = invoice['cash'] ?? 0.0;
//       _cheque = invoice['cheque'] ?? 0.0;
//       _balance = invoice['balance'] ?? 0.0;
//       _chequeNo = invoice['chequeNo'] ?? '';
//       _chequeDate = invoice['chequeDate'] ?? '';
//       _chequeBank = invoice['chequeBank'] ?? '';
//       _chequeBranch = invoice['chequeBranch'] ?? '';
//     });
//   }

//   @override
//   void dispose() {
//     _invoiceNoController.dispose(); // Dispose of the controller
//     super.dispose();
//   }

//   // Load saved invoices from shared preferences
//   Future<void> _loadSavedInvoices() async {
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     String? savedInvoices = prefs.getString('savedInvoices');
//     setState(() {
//       _savedInvoices = List<Map<String, dynamic>>.from(
//         json.decode(savedInvoices ?? '[]'),
//       );
//     });
//   }

//   // Load customers from SharedPreferences
//   Future<void> _loadStoredCustomers() async {
//     final prefs = await SharedPreferences.getInstance();
//     final storedCustomers = prefs.getString('customers');

//     if (storedCustomers != null) {
//       setState(() {
//         _customers = List<Map<String, dynamic>>.from(
//           jsonDecode(storedCustomers),
//         ).cast<Map<String, dynamic>>();
//       });
//     }
//   }

//   Future<void> _saveInvoice() async {
//     SharedPreferences prefs = await SharedPreferences.getInstance();

//     // Get current date and time
//     DateTime now = DateTime.now();
//     String formattedDate = "${now.day}/${now.month}/${now.year}";
//     String formattedTime = "${now.hour}:${now.minute}";

//     Map<String, dynamic> newInvoice = {
//       'invoiceNo': _invoiceNo,
//       'serial': _invoiceNo, // Assuming serial is same as invoiceNo
//       'name': _name,
//       'address': _address,
//       'addedItems': _addedItems,
//       'returnedItems': _returnedItems,
//       'freeIssue': _freeIssue,
//       'cash': _cash,
//       'cheque': _cheque,
//       'balance': _balance,
//       'chequeNo': _chequeNo,
//       'chequeDate': _chequeDate,
//       'chequeBank': _chequeBank,
//       'chequeBranch': _chequeBranch,
//       'totalPrice': calculateItemTotal(),
//       'totalReturn': calculateReturnTotal(),
//       'totalDiscount': calculateDiscountTotal(),
//       'total': calculateTotal(),
//       'savedDate': formattedDate,
//       'savedTime': formattedTime,
//       'createdIn': 'InvoicePage',
//     };

//     String? savedInvoicesString = prefs.getString('savedInvoices');
//     List<Map<String, dynamic>> savedInvoices = [];

//     savedInvoices = List<Map<String, dynamic>>.from(
//       json.decode(savedInvoicesString ?? '[]'),
//     );

//     if (_editingIndex != null) {
//       savedInvoices[_editingIndex!] = newInvoice;
//     } else {
//       savedInvoices.add(newInvoice);
//     }

//     // Save updated invoices back to SharedPreferences
//     await prefs.setString('savedInvoices', json.encode(savedInvoices));

//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(
//           'Invoice ${_editingIndex != null ? 'updated' : 'saved'} successfully!',
//         ),
//         duration: const Duration(seconds: 3),
//       ),
//     );

//     if (_editingIndex != null) {
//       setState(() {
//         _editingIndex = null;
//         _currentInvoice = {};
//       });
//     }
//   }

//   // Future<void> _saveInvoice() async {
//   //   SharedPreferences prefs = await SharedPreferences.getInstance();
//   //   Map<String, dynamic> newInvoice = {
//   //     'invoiceNo': _invoiceNo,
//   //     'name': _name,
//   //     'address': _address,
//   //     'addedItems': _addedItems,
//   //     'returnedItems': _returnedItems,
//   //     'freeIssue': _freeIssue,
//   //     'cash': _cash,
//   //     'cheque': _cheque,
//   //     'balance': _balance,
//   //     'chequeNo': _chequeNo,
//   //     'chequeDate': _chequeDate,
//   //     'chequeBank': _chequeBank,
//   //     'chequeBranch': _chequeBranch,
//   //   };

//   //   String? savedInvoicesString = prefs.getString('savedInvoices');
//   //   List<Map<String, dynamic>> savedInvoices = [];

//   //   if (savedInvoicesString != null) {
//   //     savedInvoices = List<Map<String, dynamic>>.from(json.decode(savedInvoicesString));
//   //   }

//   //   if (_editingIndex != null) {
//   //     // Update existing invoice
//   //     newInvoice['serial'] = savedInvoices[_editingIndex!]['serial'];
//   //     savedInvoices[_editingIndex!] = newInvoice;

//   //     final snackBar = SnackBar(
//   //       content: Text('Invoice updated successfully! Serial: ${newInvoice['serial']}'),
//   //       duration: Duration(seconds: 3),
//   //       behavior: SnackBarBehavior.floating,
//   //       margin: EdgeInsets.all(20),
//   //       shape: RoundedRectangleBorder(
//   //         borderRadius: BorderRadius.circular(10),
//   //       ),
//   //       // action: SnackBarAction(
//   //       //   label: 'OK',
//   //       //   onPressed: () {
//   //       //     ScaffoldMessenger.of(context).hideCurrentSnackBar();
//   //       //   },
//   //       // ),
//   //     );

//   //     ScaffoldMessenger.of(context).showSnackBar(snackBar);
//   //   } else {
//   //     // Generate a new serial number
//   //     String? newSerialNumber;
//   //     if (savedInvoices.isNotEmpty) {
//   //       String lastSerial = savedInvoices.last['serial'];
//   //       newSerialNumber = getNextSerialNumber(lastSerial);
//   //     } else {
//   //       newSerialNumber = await _getSerialNumberFromAPI(newInvoice);
//   //     }

//   //     if (newSerialNumber != null) {
//   //       newInvoice['serial'] = newSerialNumber;
//   //       savedInvoices.add(newInvoice);

//   //       final snackBar = SnackBar(
//   //         content: Text('Invoice saved successfully! Serial: $newSerialNumber'),
//   //         duration: Duration(seconds: 3),
//   //         behavior: SnackBarBehavior.floating,
//   //         margin: EdgeInsets.all(20),
//   //         shape: RoundedRectangleBorder(
//   //           borderRadius: BorderRadius.circular(10),
//   //         ),
//   //         // action: SnackBarAction(
//   //         //   label: 'OK',
//   //         //   onPressed: () {
//   //         //     ScaffoldMessenger.of(context).hideCurrentSnackBar();
//   //         //   },
//   //         // ),
//   //       );

//   //       ScaffoldMessenger.of(context).showSnackBar(snackBar);
//   //     } else {
//   //       final snackBar = SnackBar(
//   //         content: Text('Failed to get serial number.'),
//   //         duration: Duration(seconds: 3),
//   //         backgroundColor: Colors.red,
//   //         behavior: SnackBarBehavior.floating,
//   //       );

//   //       ScaffoldMessenger.of(context).showSnackBar(snackBar);
//   //       return;
//   //     }
//   //   }

//   //   // Save updated invoices back to SharedPreferences
//   //   await prefs.setString('savedInvoices', json.encode(savedInvoices));

//   //   // Reset editing state
//   //   setState(() {
//   //     _editingIndex = null;
//   //     _currentInvoice = {};
//   //     _addedItems.clear();
//   //     _returnedItems.clear();
//   //     _freeIssue.clear();
//   //     _cash = 0.0;
//   //     _cheque = 0.0;
//   //     _balance = 0.0;
//   //   });
//   // }

//   //..............................................show invoice no

//   // Fetch the initial invoice number
//   Future<void> _getInitialInvoiceNumber() async {
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     String? savedInvoicesString = prefs.getString('savedInvoices');
//     List<Map<String, dynamic>> savedInvoices = [];

//     savedInvoices = List<Map<String, dynamic>>.from(
//       json.decode(savedInvoicesString ?? '[]'),
//     );

//     String? newSerialNumber;

//     if (savedInvoices.isNotEmpty) {
//       // Use the last serial number from saved invoices
//       String lastSerial = savedInvoices.last['serial'];
//       newSerialNumber = getNextSerialNumber(lastSerial);
//     } else {
//       // Call API to get a new serial number
//       newSerialNumber = await _getSerialNumberFromAPI({});
//     }

//     if (newSerialNumber != null) {
//       setState(() {
//         _invoiceNo =
//             newSerialNumber ??
//             ''; // Set the invoice number to the invoiceNo variable
//       });
//     } else {
//       // Handle the case where newSerialNumber is null
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Failed to retrieve a new invoice number.'),
//         ),
//       );
//     }
//   }

//   String getNextSerialNumber(String lastSerial) {
//     final parts = lastSerial.split('/');
//     final numberPart = int.parse(parts[1]);
//     final newNumberPart = numberPart + 1; // Increment the serial number
//     return '${parts[0]}/${newNumberPart.toString().padLeft(5, '0')}'; // Ensure 5 digits
//   }

//   Future<String?> _getSerialNumberFromAPI(
//     Map<String, dynamic> invoiceData,
//   ) async {
//     const storage = FlutterSecureStorage();
//     final token1 = await storage.read(key: 'token1');
//     final token2 = await storage.read(key: 'token2');

//     if (token1 == null || token2 == null) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(const SnackBar(content: Text('Tokens not found')));
//       return null;
//     }

//     try {
//       final response = await http.post(
//         Uri.parse('https://www.cloudaccountz.com/main_api/Api/invSerial2'),
//         //Uri.parse('http://208.117.85.251/main_api/Api/invSerial2'),
//         headers: {'api-key': token2, 'Content-Type': 'application/json'},
//         body: jsonEncode({'tokenX': token1, 'invoiceData': invoiceData}),
//       );

//       if (response.statusCode == 200) {
//         final responseData = json.decode(response.body);
//         if (responseData['result'] == 'success') {
//           return responseData['invSerial'][0]['prefix'];
//         } else {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(
//               content: Text(
//                 'Failed to get serial number: ${responseData['message']}',
//               ),
//             ),
//           );
//         }
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Error: ${response.reasonPhrase}')),
//         );
//       }
//     } catch (error) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('An error occurred: $error')));
//     }
//     return null;
//   }

//   // Navigate to Saved Invoices Page
//   Future<void> _viewSavedInvoices() async {
//     final result = await Navigator.push(
//       context,
//       MaterialPageRoute(builder: (context) => const SavedInvoicesPage()),
//     );

//     if (result != null && result['invoice'] != null) {
//       final int index = result['index'];
//       if (index >= 0 && index < _savedInvoices.length) {
//         setState(() {
//           _currentInvoice = result['invoice'];
//           _editingIndex = index;
//           _isEditing = true; // Set editing mode
//           _invoiceNo = _currentInvoice['serial'] ?? '';
//           _name = _currentInvoice['name'] ?? 'Unknown Customer';
//           _address = _currentInvoice['address'] ?? 'No Address';
//           _addedItems = List<Map<String, dynamic>>.from(
//             _currentInvoice['addedItems'] ?? [],
//           );
//           _returnedItems = List<Map<String, dynamic>>.from(
//             _currentInvoice['returnedItems'] ?? [],
//           );
//           _freeIssue = List<Map<String, dynamic>>.from(
//             _currentInvoice['freeIssue'] ?? [],
//           );
//           _cash = _currentInvoice['cash'] ?? 0.0;
//           _cheque = _currentInvoice['cheque'] ?? 0.0;
//           _balance = _currentInvoice['balance'] ?? 0.0;
//           _chequeNo = _currentInvoice['chequeNo'] ?? '';
//           _chequeDate = _currentInvoice['chequeDate'] ?? '';
//           _chequeBank = _currentInvoice['chequeBank'] ?? '';
//           _chequeBranch = _currentInvoice['chequeBranch'] ?? '';
//         });
//       }
//     }
//   }

//   void _addItem(Map<String, dynamic> newItem) {
//     setState(() {
//       _addedItems.add(newItem);
//     });
//   }

//   void _addReturn(Map<String, dynamic> returnItem) {
//     setState(() {
//       _returnedItems.add(returnItem);
//     });
//   }

//   void _addFree(Map<String, dynamic> freeItem) {
//     setState(() {
//       _freeIssue.add(freeItem);
//     });
//   }

//   void _removeItem(int index) {
//     setState(() {
//       _addedItems.removeAt(index);
//     });
//   }

//   void _removeReturn(int index) {
//     setState(() {
//       _returnedItems.removeAt(index);
//     });
//   }

//   void _removeFreeIssue(int index) {
//     setState(() {
//       _freeIssue.removeAt(index);
//     });
//   }

//   void _editAddedItem(int index) async {
//     // Ensure we have the current item with all fields
//     Map<String, dynamic> currentItem = Map.from(_addedItems[index]);

//     // Add onHand if it's missing
//     if (!currentItem.containsKey('onHand')) {
//       currentItem['onHand'] = 0; // Default value if missing
//     }

//     final result = await showDialog<Map<String, dynamic>>(
//       context: context,
//       builder: (context) => AddItemDialog(
//         initialData: {
//           'itemName': currentItem['itemName'],
//           'itemCode': currentItem['itemCode'] ?? '',
//           'quantity': currentItem['quantity'],
//           'itemRate': currentItem['itemRate'],
//           'Discount': currentItem['Discount'] ?? 0,
//           'totalPrice': currentItem['totalPrice'],
//           'onHand': currentItem['onHand'], // Make sure this is included
//         },
//       ),
//     );

//     if (result != null) {
//       setState(() {
//         _addedItems[index] = {
//           'itemName': result['itemName'],
//           'itemCode': result['itemCode'],
//           'quantity': result['quantity'],
//           'itemRate': result['itemRate'],
//           'Discount': result['Discount'],
//           'totalPrice': result['totalPrice'],
//           'onHand':
//               result['onHand'] ?? currentItem['onHand'], // Preserve onHand
//         };
//       });
//     }
//   }

//   void _editReturnItem(int index) async {
//     // Get the return item from the correct list (_returnedItems)
//     Map<String, dynamic> currentItem = Map.from(_returnedItems[index]);

//     final result = await showDialog<Map<String, dynamic>>(
//       context: context,
//       builder: (context) => Return(
//         initialData: {
//           'itemName': currentItem['itemName'],
//           'itemCode': currentItem['itemCode'] ?? '',
//           'quantity': currentItem['quantity'],
//           'itemRate': currentItem['itemRate'],
//           'totalReturns': currentItem['totalReturns'],
//         },
//       ),
//     );

//     if (result != null) {
//       setState(() {
//         _returnedItems[index] = {
//           'itemName': result['itemName'],
//           'itemCode': result['itemCode'],
//           'quantity': result['quantity'],
//           'itemRate': result['itemRate'],
//           'totalReturns': result['totalReturns'],
//         };
//       });
//     }
//   }

//   void _editFreeIssueItem(int index) async {
//     // Get the free issue item from the list
//     Map<String, dynamic> currentItem = Map.from(_freeIssue[index]);

//     final result = await showDialog<Map<String, dynamic>>(
//       context: context,
//       builder: (context) => FreeIssue(
//         initialData: {
//           'itemName': currentItem['itemName'],
//           'itemCode': currentItem['itemCode'] ?? '',
//           'quantity': currentItem['quantity'],
//         },
//       ),
//     );

//     if (result != null) {
//       setState(() {
//         _freeIssue[index] = {
//           'itemName': result['itemName'],
//           'itemCode': result['itemCode'],
//           'quantity': result['quantity'],
//         };
//       });
//     }
//   }

//   void _setPaymentDetails(Map<String, dynamic> paymentData) {
//     setState(() {
//       _cash = paymentData['cash'];
//       _cheque = paymentData['cheque'];
//       _balance = paymentData['balance'];
//       _chequeNo = paymentData['chequeNo'] ?? '';
//       _chequeDate = paymentData['chequeDate'] ?? '';
//       _chequeBank = paymentData['chequeBank'] ?? '';
//       _chequeBranch = paymentData['chequeBranch'] ?? '';
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Invoice', style: TextStyle(color: Colors.white)),
//         flexibleSpace: Container(
//           decoration: const BoxDecoration(
//             gradient: LinearGradient(
//               colors: [Color(0xFF2a9d8f), Color(0xFF0077b6)],
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//             ),
//           ),
//         ),
//         elevation: 5, // Remove shadow to make the rounded corners visible
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: SingleChildScrollView(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.stretch,
//             children: [
//               const SizedBox(height: 10),

//               Row(
//                 children: [
//                   const Text(
//                     'Invoice No:  ',
//                     style: TextStyle(
//                       //fontWeight: FontWeight.bold,
//                       fontSize: 16,
//                     ),
//                   ),
//                   Text(
//                     _invoiceNo,
//                     style: const TextStyle(
//                       fontWeight: FontWeight.bold,
//                       fontSize: 18,
//                       color: Color.fromARGB(
//                         255,
//                         0,
//                         0,
//                         0,
//                       ), // You can change the color as needed
//                     ),
//                   ),
//                 ],
//               ),

//               const SizedBox(height: 20),

//               // Customer Dropdown
//               buildCustomerField(),

//               const SizedBox(height: 20),

//               // Address Field
//               //buildAddressField('Address', initialValue: _address),
//               const SizedBox(height: 20),

//               // Add Item Button with popup
//               ElevatedButton(
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.lightGreen,
//                   padding: const EdgeInsets.symmetric(vertical: 16),
//                 ),
//                 onPressed: () async {
//                   final result = await showDialog<Map<String, dynamic>>(
//                     context: context,
//                     builder: (context) => const AddItemDialog(),
//                   );

//                   if (result != null) {
//                     _addItem(result); // Add the item to the list
//                   }
//                 },
//                 child: const Text('Add Item'),
//               ),

//               // Display added items in a table with delete icon
//               _addedItems.isNotEmpty
//                   ? Column(
//                       crossAxisAlignment: CrossAxisAlignment.stretch,
//                       children: [
//                         buildTableHeader(['Qty', 'Rate', 'Total', '']),
//                         ..._addedItems.asMap().entries.map((entry) {
//                           int index = entry.key;
//                           Map<String, dynamic> item = entry.value;
//                           return buildTableRowAdd(
//                             item['itemName'],
//                             item['quantity'].toStringAsFixed(2),
//                             item['itemRate'].toStringAsFixed(2),
//                             item['totalPrice'].toStringAsFixed(2),
//                             () =>
//                                 _removeItem(index), // Pass the delete function
//                             () => _editAddedItem(index),
//                           );
//                         }),
//                         const Divider(),

//                         // Display total price
//                         Padding(
//                           padding: const EdgeInsets.only(top: 1.0),
//                           child: Text(
//                             'Total: Rs.${calculateItemTotal().toStringAsFixed(2)}',
//                             style: const TextStyle(
//                               fontSize: 18,
//                               fontWeight: FontWeight.bold,
//                             ),
//                             textAlign: TextAlign.right,
//                           ),
//                         ),
//                       ],
//                     )
//                   : const Center(child: Text('No items added yet')),

//               const SizedBox(height: 20),

//               // Return Button
//               ElevatedButton(
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.lightGreen,
//                   padding: const EdgeInsets.symmetric(vertical: 16),
//                 ),
//                 onPressed: () async {
//                   final result = await showDialog<Map<String, dynamic>>(
//                     context: context,
//                     builder: (context) => const Return(),
//                   );

//                   if (result != null) {
//                     _addReturn(result); // Add the returned item to the list
//                   }
//                 },
//                 child: const Text('Add Return'),
//               ),

//               // Display return items in a table with delete icon
//               _returnedItems.isNotEmpty
//                   ? Column(
//                       crossAxisAlignment: CrossAxisAlignment.stretch,
//                       children: [
//                         buildTableHeader(['Qty', 'Rate', 'Total', '']),
//                         ..._returnedItems.asMap().entries.map((entry) {
//                           int index = entry.key;
//                           Map<String, dynamic> item = entry.value;
//                           return buildTableRowReturn(
//                             item['itemName'] ?? 'Unknown',
//                             item['quantity'].toStringAsFixed(2),
//                             item['itemRate'].toStringAsFixed(2),
//                             item['totalReturns'].toStringAsFixed(2),
//                             () => _removeReturn(index),
//                             () => _editReturnItem(index),
//                           );
//                         }),
//                         const Divider(),
//                         // Display total price
//                         Padding(
//                           padding: const EdgeInsets.only(top: 1.0),
//                           child: Text(
//                             'Total: Rs.${calculateReturnTotal().toStringAsFixed(2)}',
//                             style: const TextStyle(
//                               fontSize: 18,
//                               fontWeight: FontWeight.bold,
//                             ),
//                             textAlign: TextAlign.right,
//                           ),
//                         ),
//                       ],
//                     )
//                   : const Center(child: Text('No return items added yet')),

//               const SizedBox(height: 20),

//               // Free Issue Button
//               ElevatedButton(
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.lightGreen,
//                   padding: const EdgeInsets.symmetric(vertical: 16),
//                 ),
//                 onPressed: () async {
//                   final result = await showDialog<Map<String, dynamic>>(
//                     context: context,
//                     builder: (context) => const FreeIssue(),
//                   );

//                   if (result != null) {
//                     _addFree(result); // Add the free issue item to the list
//                   }
//                 },
//                 child: const Text('Free Issue'),
//               ),

//               // Display free issue items in a table with delete icon
//               _freeIssue.isNotEmpty
//                   ? Column(
//                       crossAxisAlignment: CrossAxisAlignment.stretch,
//                       children: [
//                         buildTableHeader(['', 'Quantity']),
//                         ..._freeIssue.asMap().entries.map((entry) {
//                           int index = entry.key;
//                           Map<String, dynamic> item = entry.value;
//                           return buildTableRowFree(
//                             item['itemName'] ?? 'Unknown',
//                             item['quantity'].toStringAsFixed(2),
//                             () => _removeFreeIssue(index),
//                             () => _editFreeIssueItem(
//                               index,
//                             ), // Pass the edit function
//                           );
//                         }),
//                       ],
//                     )
//                   : const Center(child: Text('No free issues added yet.')),

//               const SizedBox(height: 20),

//               // Payment Button
//               ElevatedButton(
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.lightGreen,
//                   padding: const EdgeInsets.symmetric(vertical: 16),
//                 ),
//                 onPressed: () async {
//                   final result = await showDialog<Map<String, dynamic>>(
//                     context: context,
//                     builder: (context) => Payment(
//                       totalPrice: calculateItemTotal(),
//                       totalReturn: calculateReturnTotal(),
//                       totalDiscount: calculateDiscountTotal(),
//                       total: calculateTotal(),
//                     ),
//                   );

//                   if (result != null) {
//                     _setPaymentDetails(result); // Store payment details
//                   }
//                 },
//                 child: const Text('Payment'),
//               ),

//               const SizedBox(height: 20),

//               Padding(
//                 padding: const EdgeInsets.only(top: 1.0),
//                 child: Text(
//                   'Final Total: Rs.${calculateTotal().toStringAsFixed(2)}',
//                   style: const TextStyle(
//                     fontSize: 18,
//                     fontWeight: FontWeight.bold,
//                   ),
//                   textAlign: TextAlign.right,
//                 ),
//               ),
//               const SizedBox(height: 10),

//               // Display Payment details (Cash, Cheque, Balance)
//               Column(
//                 crossAxisAlignment: CrossAxisAlignment.stretch,
//                 children: [
//                   buildSummaryRow('Cash:', _cash ?? 0.0), // Show 0.0 if null
//                   buildSummaryRow(
//                     'Cheque:',
//                     _cheque ?? 0.0,
//                   ), // Show 0.0 if null
//                   const Divider(),
//                   if (_cheque > 0.0) ...[
//                     buildSummaryRow('Cheque No:', _chequeNo ?? ''),
//                     buildSummaryRow('Cheque Date:', _chequeDate ?? ''),
//                     buildSummaryRow('Bank:', _chequeBank ?? ''),
//                     buildSummaryRow('Branch:', _chequeBranch ?? ''),
//                   ],
//                   const Divider(),
//                   buildSummaryRow(
//                     'Balance:',
//                     _balance ?? 0.0,
//                   ), // Show 0.0 if null
//                 ],
//               ),

//               const SizedBox(height: 10),

//               // Print and Create Buttons
//               Column(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   ElevatedButton(
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: _name.isEmpty
//                           ? Colors.grey
//                           : const Color.fromARGB(255, 230, 147, 147),
//                       padding: const EdgeInsets.symmetric(
//                         vertical: 16,
//                         horizontal: 40,
//                       ),
//                     ),
//                     onPressed: _name.isEmpty
//                         ? () {
//                             ScaffoldMessenger.of(context).showSnackBar(
//                               const SnackBar(
//                                 content: Text('Please select a customer first'),
//                                 duration: Duration(seconds: 2),
//                               ),
//                             );
//                           }
//                         : () async {
//                             await _saveInvoice();
//                             Navigator.push(
//                               context,
//                               MaterialPageRoute(
//                                 builder: (context) => Invoice(
//                                   addedItems: _addedItems,
//                                   returnedItems: _returnedItems,
//                                   freeIssue: _freeIssue,
//                                   cash: _cash,
//                                   cheque: _cheque,
//                                   balance: _balance,
//                                   totalPrice: calculateItemTotal(),
//                                   totalReturn: calculateReturnTotal(),
//                                   totalDiscount: calculateDiscountTotal(),
//                                   total: calculateTotal(),
//                                   route: _invoiceNo,
//                                   name: _name,
//                                   address: _address,
//                                   chequeNo: _chequeNo,
//                                   chequeDate: _chequeDate,
//                                   chequeBank: _chequeBank,
//                                   chequeBranch: _chequeBranch,
//                                   location: '',
//                                 ),
//                               ),
//                             );
//                           },
//                     child: const Text('Save & Print'),
//                   ),
//                   const SizedBox(height: 10),
//                 ],
//               ),

//               //       Column(
//               //       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               //       children: [
//               //       ElevatedButton(
//               //       style: ElevatedButton.styleFrom(
//               //         primary: Color.fromARGB(255, 226, 228, 108),
//               //         padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 40),
//               //       ),
//               //       onPressed: () async {
//               //         final result = await Navigator.push(
//               //           context,
//               //           MaterialPageRoute(
//               //             builder: (context) => Invoice(
//               //               addedItems: _addedItems,
//               //               returnedItems: _returnedItems,
//               //               freeIssue: _freeIssue,
//               //               cash: _cash,
//               //               cheque: _cheque,
//               //               balance: _balance,
//               //               totalPrice: calculateItemTotal(),
//               //               totalReturn: calculateReturnTotal(),
//               //               totalDiscount: calculateDiscountTotal(),
//               //               total: calculateTotal(),
//               //               route: _invoiceNo,
//               //               name: _name,
//               //               address: _address,
//               //               chequeNo: _chequeNo,
//               //               chequeDate: _chequeDate,
//               //               chequeBank: _chequeBank,
//               //               chequeBranch: _chequeBranch,
//               //             ),
//               //           ),
//               //         );

//               //         if (result != null) {
//               //           _addItem(result); // Add the item to the list
//               //         }
//               //       },
//               //       child: const Text('Print Invoice'),
//               //     ),

//               //     const SizedBox(height: 10),

//               //       // Save Button
//               //       ElevatedButton(
//               //       style: ElevatedButton.styleFrom(
//               //         primary: Color.fromARGB(255, 230, 147, 147),
//               //         padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 40),
//               //       ),
//               //       onPressed: () async {
//               //         await _saveInvoice(); // Save the invoice first
//               //         Navigator.of(context).pushAndRemoveUntil(
//               //           MaterialPageRoute(builder: (context) => HomeScreen()),
//               //           (Route<dynamic> route) => false, // This removes all previous routes
//               //         );
//               //       },
//               //       child: const Text('Save Invoice'),
//               //     ),
//               //     const SizedBox(height: 10),
//               //   ],
//               // ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   // Details Field (Invoice Number)
//   Widget buildDetailsField(String label, {String? initialValue}) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
//         const SizedBox(height: 5),
//         Container(
//           padding: const EdgeInsets.all(12),
//           decoration: BoxDecoration(
//             border: Border.all(color: Colors.grey),
//             borderRadius: BorderRadius.circular(8),
//           ),
//           child: TextField(
//             maxLines: 1,
//             decoration: const InputDecoration.collapsed(hintText: ''),
//             controller: TextEditingController(
//               text: _invoiceNo,
//             ), // Set the initial value
//             readOnly: true, // Always make it read-only
//           ),
//         ),
//       ],
//     );
//   }

//   //Search Customer
//   void _showSearchableCustomerDialog(BuildContext context) {
//     TextEditingController searchController = TextEditingController();
//     List<Map<String, dynamic>> filteredCustomers = List.from(_customers);

//     showDialog(
//       context: context,
//       builder: (context) {
//         return StatefulBuilder(
//           builder: (context, setState) {
//             return SingleChildScrollView(
//               child: AlertDialog(
//                 title: const Text('Search Customer'),
//                 content: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     TextField(
//                       controller: searchController,
//                       decoration: const InputDecoration(
//                         border: OutlineInputBorder(),
//                         labelText: 'Type customer name or code',
//                         prefixIcon: Icon(Icons.search),
//                       ),
//                       onChanged: (value) {
//                         setState(() {
//                           filteredCustomers = _customers
//                               .where(
//                                 (customer) =>
//                                     (customer['cusname']?.toString() ?? '')
//                                         .toLowerCase()
//                                         .contains(value.toLowerCase()) ||
//                                     (customer['cuscode']?.toString() ?? '')
//                                         .toLowerCase()
//                                         .contains(value.toLowerCase()),
//                               )
//                               .toList();
//                         });
//                       },
//                     ),
//                     const SizedBox(height: 10),
//                     SizedBox(
//                       height: 300,
//                       width: 300,
//                       child: filteredCustomers.isEmpty
//                           ? const Center(
//                               child: Text('First load Customer page'),
//                             )
//                           : ListView.builder(
//                               itemCount: filteredCustomers.length,
//                               itemBuilder: (context, index) {
//                                 final customer = filteredCustomers[index];
//                                 return ListTile(
//                                   title: Text(
//                                     customer['cusname'] ?? 'Unknown Customer',
//                                   ),
//                                   // subtitle: Column(
//                                   //   crossAxisAlignment: CrossAxisAlignment.start,
//                                   //   children: [
//                                   //     Text('Code: ${customer['cuscode'] ?? 'N/A'}'),
//                                   //     Text('Address: ${customer['address'] ?? 'No Address'}'),
//                                   //   ],
//                                   // ),
//                                   onTap: () {
//                                     setState(() {
//                                       _selectedCustomer = customer['cuscode'];
//                                       _name = customer['cusname'] ?? '';
//                                       _address = customer['address'] ?? '';
//                                     });
//                                     Navigator.pop(context);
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
//     ).then((_) {
//       // This ensures the UI updates after dialog closes
//       setState(() {});
//     });
//   }

//   // Customer Field
//   Widget buildCustomerField() {
//     if (_isEditing) {
//       return Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text(
//             'Customer',
//             style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
//           ),
//           const SizedBox(height: 8),
//           Container(
//             padding: const EdgeInsets.all(12),
//             decoration: BoxDecoration(
//               border: Border.all(color: Colors.grey),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   _name.isNotEmpty ? _name : 'No customer selected',
//                   style: TextStyle(
//                     fontSize: 16,
//                     color: _name.isNotEmpty ? Colors.black : Colors.grey,
//                   ),
//                 ),
//                 if (_selectedCustomer != null &&
//                     _selectedCustomer!.isNotEmpty) ...[
//                   const SizedBox(height: 4),
//                   Text(
//                     'Code: $_selectedCustomer',
//                     style: const TextStyle(fontSize: 12, color: Colors.grey),
//                   ),
//                 ],
//                 if (_address.isNotEmpty) ...[
//                   const SizedBox(height: 4),
//                   Text(
//                     _address,
//                     style: const TextStyle(fontSize: 12, color: Colors.grey),
//                   ),
//                 ],
//               ],
//             ),
//           ),
//         ],
//       );
//     } else {
//       return Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text(
//             'Customer',
//             style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
//           ),
//           const SizedBox(height: 8),
//           InkWell(
//             onTap: () => _showSearchableCustomerDialog(context),
//             child: Container(
//               padding: const EdgeInsets.all(12),
//               decoration: BoxDecoration(
//                 border: Border.all(color: Colors.grey),
//                 borderRadius: BorderRadius.circular(8),
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     children: [
//                       Expanded(
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               _name.isNotEmpty ? _name : 'Select customer',
//                               style: TextStyle(
//                                 fontSize: 16,
//                                 color: _name.isNotEmpty
//                                     ? Colors.black
//                                     : Colors.grey,
//                               ),
//                             ),
//                             if (_selectedCustomer != null &&
//                                 _selectedCustomer!.isNotEmpty) ...[
//                               const SizedBox(height: 4),
//                               Text(
//                                 'Code: $_selectedCustomer',
//                                 style: const TextStyle(
//                                   fontSize: 12,
//                                   color: Colors.grey,
//                                 ),
//                               ),
//                             ],
//                           ],
//                         ),
//                       ),
//                       const Icon(Icons.arrow_drop_down),
//                     ],
//                   ),
//                   if (_address.isNotEmpty) ...[
//                     const SizedBox(height: 8),
//                     Text(
//                       _address,
//                       style: const TextStyle(fontSize: 12, color: Colors.grey),
//                     ),
//                   ],
//                 ],
//               ),
//             ),
//           ),
//         ],
//       );
//     }
//   }

//   // Address Field
//   Widget buildAddressField(String label, {String? initialValue}) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
//         const SizedBox(height: 5),
//         Container(
//           padding: const EdgeInsets.all(12),
//           decoration: BoxDecoration(
//             border: Border.all(color: Colors.grey),
//             borderRadius: BorderRadius.circular(8),
//           ),
//           child: TextField(
//             maxLines: 3,
//             decoration: const InputDecoration.collapsed(hintText: ''),
//             onChanged: (value) {
//               _address = value; // Update the address variable as the user types
//             },
//             controller: TextEditingController(
//               text: _address,
//             ), // Set the initial value
//           ),
//         ),
//       ],
//     );
//   }

//   // Button
//   Widget buildButton(String label, Color color, {int flex = 0}) {
//     return Expanded(
//       flex: flex,
//       child: ElevatedButton(
//         style: ElevatedButton.styleFrom(
//           backgroundColor: color,
//           padding: const EdgeInsets.symmetric(vertical: 16),
//           textStyle: const TextStyle(fontSize: 16),
//         ),
//         onPressed: () {},
//         child: Text(label),
//       ),
//     );
//   }

//   // Table Header
//   Widget buildTableHeader(List<String> columns) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: columns
//           .map(
//             (col) => Expanded(
//               child: Text(
//                 col,
//                 textAlign: TextAlign.center,
//                 style: const TextStyle(fontWeight: FontWeight.bold),
//               ),
//             ),
//           )
//           .toList(),
//     );
//   }

//   // Build row with delete icon for added items
//   Widget buildTableRowAdd(
//     String itemName,
//     String quantity,
//     String itemRate,
//     String total,
//     VoidCallback onDelete,
//     VoidCallback onEdit,
//   ) {
//     itemName = itemName ?? 'Unknown Item';
//     quantity = quantity ?? '0';
//     itemRate = itemRate ?? '0.00';
//     total = total ?? '0.00';

//     return Column(
//       children: [
//         // First row for item name
//         Row(
//           children: [
//             IconButton(
//               icon: const Icon(
//                 Icons.edit_square,
//                 color: Color.fromARGB(255, 57, 54, 244),
//                 size: 20,
//               ),
//               onPressed: onEdit,
//             ),
//             Expanded(child: Text(itemName)),
//             IconButton(
//               icon: const Icon(Icons.delete_forever, color: Colors.red),
//               onPressed: onDelete,
//             ),
//           ],
//         ),
//         // Second row for other details
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Expanded(child: Text(quantity, textAlign: TextAlign.center)),
//             Expanded(child: Text(itemRate, textAlign: TextAlign.center)),
//             Expanded(child: Text(total, textAlign: TextAlign.center)),
//             // Empty expanded to balance the space (since delete button is above)
//             const Expanded(child: SizedBox()),
//           ],
//         ),
//       ],
//     );
//   }

//   // Build row with delete icon for returned items
//   Widget buildTableRowReturn(
//     String itemName,
//     String quantity,
//     String itemRate,
//     String total,
//     VoidCallback onDelete,
//     VoidCallback onEdit,
//   ) {
//     return Column(
//       children: [
//         // First row for item name
//         Row(
//           children: [
//             IconButton(
//               icon: const Icon(
//                 Icons.edit_square,
//                 color: Color.fromARGB(255, 57, 54, 244),
//                 size: 20,
//               ),
//               onPressed: onEdit,
//             ),
//             Expanded(child: Text(itemName)),
//             IconButton(
//               icon: const Icon(Icons.delete_forever, color: Colors.red),
//               onPressed: onDelete,
//             ),
//           ],
//         ),
//         // Second row for other details
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Expanded(child: Text(quantity, textAlign: TextAlign.center)),
//             Expanded(child: Text(itemRate, textAlign: TextAlign.center)),
//             Expanded(child: Text(total, textAlign: TextAlign.center)),
//             // Empty expanded to balance the space (since delete button is above)
//             const Expanded(child: SizedBox()),
//           ],
//         ), // Optional divider between items
//       ],
//     );
//   }

//   // Build row with delete icon for free issue items
//   //   Widget buildTableRowFree(
//   //     String itemName, String quantity, VoidCallback onDelete) {
//   //   return Column(
//   //     children: [
//   //       // First row for item name
//   //       Row(
//   //         children: [
//   //           Expanded(
//   //             child: Text(
//   //               itemName,
//   //             ),
//   //           ),
//   //           IconButton(
//   //             icon: Icon(Icons.delete, color: Colors.red),
//   //             onPressed: onDelete,
//   //           ),
//   //         ],
//   //       ),
//   //       // Second row for other details
//   //       Row(
//   //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//   //         children: [
//   //           Expanded(child: Text('', textAlign: TextAlign.center)),
//   //           Expanded(child: Text('', textAlign: TextAlign.center)),
//   //           Expanded(child: Text(quantity, textAlign: TextAlign.center)),
//   //           Expanded(child: SizedBox()),
//   //         ],
//   //       ), // Optional divider between items
//   //     ],
//   //   );
//   // }

//   Widget buildTableRowFree(
//     String itemName,
//     String quantity,
//     VoidCallback onDelete,
//     VoidCallback onEdit,
//   ) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         IconButton(
//           icon: const Icon(
//             Icons.edit_square,
//             color: Color.fromARGB(255, 57, 54, 244),
//             size: 20,
//           ),
//           onPressed: onEdit,
//         ),
//         Expanded(child: Text(itemName, textAlign: TextAlign.center)),
//         Expanded(child: Text(quantity, textAlign: TextAlign.center)),
//         IconButton(
//           icon: const Icon(Icons.delete_forever, color: Colors.red),
//           onPressed: onDelete,
//         ),
//       ],
//     );
//   }

//   // Helper method to display summary rows
//   Widget buildSummaryRow(String label, dynamic value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 5.0),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
//           Text(value.toString()), // Convert value to string
//         ],
//       ),
//     );
//   }

//   // Function to calculate total price
//   double calculateItemTotal() {
//     double total = 0;
//     for (var item in _addedItems) {
//       double totalPrice = item['totalPrice'] ?? 0;
//       total += (totalPrice);
//     }
//     return total;
//   }

//   // Function to calculate total return
//   double calculateReturnTotal() {
//     double total = 0;
//     for (var item in _returnedItems) {
//       double totalReturn = item['totalReturns'] ?? 0;
//       total += (totalReturn);
//     }
//     return total;
//   }

//   // Function to calculate total price
//   double calculateDiscountTotal() {
//     double total = 0;
//     for (var item in _addedItems) {
//       double totalDiscount = item['totalDiscount'] ?? 0;
//       total += (totalDiscount);
//     }
//     return total;
//   }

//   double calculateTotal() {
//     double totalPrice = 0;
//     double totalReturn = 0;

//     // Calculate total price from added items
//     for (var item in _addedItems) {
//       double itemTotalPrice = item['totalPrice'] ?? 0;
//       totalPrice += itemTotalPrice;
//     }

//     // Calculate total from returned items
//     for (var item in _returnedItems) {
//       double itemTotalReturn = item['totalReturns'] ?? 0;
//       totalReturn += itemTotalReturn;
//     }

//     // Final total = Total added items - Total returned items
//     return totalPrice - totalReturn;
//   }
// }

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

class InvoicePage extends StatefulWidget {
  const InvoicePage({super.key});

  @override
  _InvoicePageState createState() => _InvoicePageState();
}

class _InvoicePageState extends State<InvoicePage> {
  List<Map<String, dynamic>> _customers = []; // Store fetched customers
  List<Map<String, dynamic>> _addedItems = [];
  List<Map<String, dynamic>> _returnedItems = [];
  List<Map<String, dynamic>> _freeIssue = [];
  double _cash = 0.0;
  double _cheque = 0.0;
  String _chequeNo = '';
  String _chequeDate = '';
  String _chequeBank = '';
  String _chequeBranch = '';
  double _balance = 0.0;
  String _invoiceNo = '';
  String _name = '';
  String _address = '';
  String? _selectedCustomer;

  final TextEditingController _invoiceNoController =
      TextEditingController(); // Declare the controller

  List<Map<String, dynamic>> _savedInvoices = [];
  Map<String, dynamic> _currentInvoice = {}; // For storing current invoice data
  int? _editingIndex;

  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _loadStoredCustomers();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      if (args != null && args['invoice'] != null) {
        _handleEditMode(args);
      } else {
        _getInitialInvoiceNumber();
      }
    });
  }

  void _handleEditMode(Map<String, dynamic> args) {
    final invoice = args['invoice'] as Map<String, dynamic>;
    final int index = args['index'];

    setState(() {
      _currentInvoice = invoice;
      _editingIndex = index;
      _isEditing = true;
      _invoiceNo = invoice['invoiceNo'] ?? '';
      _name = invoice['name'] ?? 'Unknown Customer';
      _address = invoice['address'] ?? 'No Address';
      _addedItems = List<Map<String, dynamic>>.from(
        invoice['addedItems'] ?? [],
      );
      _returnedItems = List<Map<String, dynamic>>.from(
        invoice['returnedItems'] ?? [],
      );
      _freeIssue = List<Map<String, dynamic>>.from(invoice['freeIssue'] ?? []);
      _cash = invoice['cash'] ?? 0.0;
      _cheque = invoice['cheque'] ?? 0.0;
      _balance = invoice['balance'] ?? 0.0;
      _chequeNo = invoice['chequeNo'] ?? '';
      _chequeDate = invoice['chequeDate'] ?? '';
      _chequeBank = invoice['chequeBank'] ?? '';
      _chequeBranch = invoice['chequeBranch'] ?? '';
    });
  }

  @override
  void dispose() {
    _invoiceNoController.dispose(); // Dispose of the controller
    super.dispose();
  }

  // Load saved invoices from shared preferences
  Future<void> _loadSavedInvoices() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? savedInvoices = prefs.getString('savedInvoices');
    setState(() {
      _savedInvoices = List<Map<String, dynamic>>.from(
        json.decode(savedInvoices ?? '[]'),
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

    // Get current date and time
    DateTime now = DateTime.now();
    String formattedDate = "${now.day}/${now.month}/${now.year}";
    String formattedTime = "${now.hour}:${now.minute}";

    Map<String, dynamic> newInvoice = {
      'invoiceNo': _invoiceNo,
      'serial': _invoiceNo, // Assuming serial is same as invoiceNo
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
      'totalPrice': calculateItemTotal(),
      'totalReturn': calculateReturnTotal(),
      'totalDiscount': calculateDiscountTotal(),
      'total': calculateTotal(),
      'savedDate': formattedDate,
      'savedTime': formattedTime,
      'createdIn': 'InvoicePage',
    };

    String? savedInvoicesString = prefs.getString('savedInvoices');
    List<Map<String, dynamic>> savedInvoices = [];

    savedInvoices = List<Map<String, dynamic>>.from(
      json.decode(savedInvoicesString ?? '[]'),
    );

    if (_editingIndex != null) {
      savedInvoices[_editingIndex!] = newInvoice;
    } else {
      savedInvoices.add(newInvoice);
    }

    // Save updated invoices back to SharedPreferences
    await prefs.setString('savedInvoices', json.encode(savedInvoices));

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Invoice ${_editingIndex != null ? 'updated' : 'saved'} successfully!',
        ),
        duration: const Duration(seconds: 3),
      ),
    );

    if (_editingIndex != null) {
      setState(() {
        _editingIndex = null;
        _currentInvoice = {};
      });
    }
  }

  // Future<void> _saveInvoice() async {
  //   SharedPreferences prefs = await SharedPreferences.getInstance();
  //   Map<String, dynamic> newInvoice = {
  //     'invoiceNo': _invoiceNo,
  //     'name': _name,
  //     'address': _address,
  //     'addedItems': _addedItems,
  //     'returnedItems': _returnedItems,
  //     'freeIssue': _freeIssue,
  //     'cash': _cash,
  //     'cheque': _cheque,
  //     'balance': _balance,
  //     'chequeNo': _chequeNo,
  //     'chequeDate': _chequeDate,
  //     'chequeBank': _chequeBank,
  //     'chequeBranch': _chequeBranch,
  //   };

  //   String? savedInvoicesString = prefs.getString('savedInvoices');
  //   List<Map<String, dynamic>> savedInvoices = [];

  //   if (savedInvoicesString != null) {
  //     savedInvoices = List<Map<String, dynamic>>.from(json.decode(savedInvoicesString));
  //   }

  //   if (_editingIndex != null) {
  //     // Update existing invoice
  //     newInvoice['serial'] = savedInvoices[_editingIndex!]['serial'];
  //     savedInvoices[_editingIndex!] = newInvoice;

  //     final snackBar = SnackBar(
  //       content: Text('Invoice updated successfully! Serial: ${newInvoice['serial']}'),
  //       duration: Duration(seconds: 3),
  //       behavior: SnackBarBehavior.floating,
  //       margin: EdgeInsets.all(20),
  //       shape: RoundedRectangleBorder(
  //         borderRadius: BorderRadius.circular(10),
  //       ),
  //       // action: SnackBarAction(
  //       //   label: 'OK',
  //       //   onPressed: () {
  //       //     ScaffoldMessenger.of(context).hideCurrentSnackBar();
  //       //   },
  //       // ),
  //     );

  //     ScaffoldMessenger.of(context).showSnackBar(snackBar);
  //   } else {
  //     // Generate a new serial number
  //     String? newSerialNumber;
  //     if (savedInvoices.isNotEmpty) {
  //       String lastSerial = savedInvoices.last['serial'];
  //       newSerialNumber = getNextSerialNumber(lastSerial);
  //     } else {
  //       newSerialNumber = await _getSerialNumberFromAPI(newInvoice);
  //     }

  //     if (newSerialNumber != null) {
  //       newInvoice['serial'] = newSerialNumber;
  //       savedInvoices.add(newInvoice);

  //       final snackBar = SnackBar(
  //         content: Text('Invoice saved successfully! Serial: $newSerialNumber'),
  //         duration: Duration(seconds: 3),
  //         behavior: SnackBarBehavior.floating,
  //         margin: EdgeInsets.all(20),
  //         shape: RoundedRectangleBorder(
  //           borderRadius: BorderRadius.circular(10),
  //         ),
  //         // action: SnackBarAction(
  //         //   label: 'OK',
  //         //   onPressed: () {
  //         //     ScaffoldMessenger.of(context).hideCurrentSnackBar();
  //         //   },
  //         // ),
  //       );

  //       ScaffoldMessenger.of(context).showSnackBar(snackBar);
  //     } else {
  //       final snackBar = SnackBar(
  //         content: Text('Failed to get serial number.'),
  //         duration: Duration(seconds: 3),
  //         backgroundColor: Colors.red,
  //         behavior: SnackBarBehavior.floating,
  //       );

  //       ScaffoldMessenger.of(context).showSnackBar(snackBar);
  //       return;
  //     }
  //   }

  //   // Save updated invoices back to SharedPreferences
  //   await prefs.setString('savedInvoices', json.encode(savedInvoices));

  //   // Reset editing state
  //   setState(() {
  //     _editingIndex = null;
  //     _currentInvoice = {};
  //     _addedItems.clear();
  //     _returnedItems.clear();
  //     _freeIssue.clear();
  //     _cash = 0.0;
  //     _cheque = 0.0;
  //     _balance = 0.0;
  //   });
  // }

  //..............................................show invoice no

  // Fetch the initial invoice number
  Future<void> _getInitialInvoiceNumber() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? savedInvoicesString = prefs.getString('savedInvoices');
    List<Map<String, dynamic>> savedInvoices = [];

    savedInvoices = List<Map<String, dynamic>>.from(
      json.decode(savedInvoicesString ?? '[]'),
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
            newSerialNumber ??
            ''; // Set the invoice number to the invoiceNo variable
      });
    } else {
      // Handle the case where newSerialNumber is null
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to retrieve a new invoice number.'),
        ),
      );
    }
  }

  String getNextSerialNumber(String lastSerial) {
    final parts = lastSerial.split('/');
    final numberPart = int.parse(parts[1]);
    final newNumberPart = numberPart + 1; // Increment the serial number
    return '${parts[0]}/${newNumberPart.toString().padLeft(5, '0')}'; // Ensure 5 digits
  }

  Future<String?> _getSerialNumberFromAPI(
    Map<String, dynamic> invoiceData,
  ) async {
    const storage = FlutterSecureStorage();
    final token1 = await storage.read(key: 'token1');
    final token2 = await storage.read(key: 'token2');

    if (token1 == null || token2 == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Tokens not found')));
      return null;
    }

    try {
      final response = await http.post(
        Uri.parse('https://208.117.85.251/main_api/Api/invSerial2'),
        //Uri.parse('http://208.117.85.251/main_api/Api/invSerial2'),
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

  // Navigate to Saved Invoices Page
  Future<void> _viewSavedInvoices() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SavedInvoicesPage()),
    );

    if (result != null && result['invoice'] != null) {
      final int index = result['index'];
      if (index >= 0 && index < _savedInvoices.length) {
        setState(() {
          _currentInvoice = result['invoice'];
          _editingIndex = index;
          _isEditing = true; // Set editing mode
          _invoiceNo = _currentInvoice['serial'] ?? '';
          _name = _currentInvoice['name'] ?? 'Unknown Customer';
          _address = _currentInvoice['address'] ?? 'No Address';
          _addedItems = List<Map<String, dynamic>>.from(
            _currentInvoice['addedItems'] ?? [],
          );
          _returnedItems = List<Map<String, dynamic>>.from(
            _currentInvoice['returnedItems'] ?? [],
          );
          _freeIssue = List<Map<String, dynamic>>.from(
            _currentInvoice['freeIssue'] ?? [],
          );
          _cash = _currentInvoice['cash'] ?? 0.0;
          _cheque = _currentInvoice['cheque'] ?? 0.0;
          _balance = _currentInvoice['balance'] ?? 0.0;
          _chequeNo = _currentInvoice['chequeNo'] ?? '';
          _chequeDate = _currentInvoice['chequeDate'] ?? '';
          _chequeBank = _currentInvoice['chequeBank'] ?? '';
          _chequeBranch = _currentInvoice['chequeBranch'] ?? '';
        });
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

  void _editAddedItem(int index) async {
    // Ensure we have the current item with all fields
    Map<String, dynamic> currentItem = Map.from(_addedItems[index]);

    // Add onHand if it's missing
    if (!currentItem.containsKey('onHand')) {
      currentItem['onHand'] = 0; // Default value if missing
    }

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => AddItemDialog(
        initialData: {
          'itemName': currentItem['itemName'],
          'itemCode': currentItem['itemCode'] ?? '',
          'quantity': currentItem['quantity'],
          'itemRate': currentItem['itemRate'],
          'Discount': currentItem['Discount'] ?? 0,
          'totalPrice': currentItem['totalPrice'],
          'onHand': currentItem['onHand'], // Make sure this is included
        },
      ),
    );

    if (result != null) {
      setState(() {
        _addedItems[index] = {
          'itemName': result['itemName'],
          'itemCode': result['itemCode'],
          'quantity': result['quantity'],
          'itemRate': result['itemRate'],
          'Discount': result['Discount'],
          'totalPrice': result['totalPrice'],
          'onHand':
              result['onHand'] ?? currentItem['onHand'], // Preserve onHand
        };
      });
    }
  }

  void _editReturnItem(int index) async {
    // Get the return item from the correct list (_returnedItems)
    Map<String, dynamic> currentItem = Map.from(_returnedItems[index]);

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => Return(
        initialData: {
          'itemName': currentItem['itemName'],
          'itemCode': currentItem['itemCode'] ?? '',
          'quantity': currentItem['quantity'],
          'itemRate': currentItem['itemRate'],
          'totalReturns': currentItem['totalReturns'],
        },
      ),
    );

    if (result != null) {
      setState(() {
        _returnedItems[index] = {
          'itemName': result['itemName'],
          'itemCode': result['itemCode'],
          'quantity': result['quantity'],
          'itemRate': result['itemRate'],
          'totalReturns': result['totalReturns'],
        };
      });
    }
  }

  void _editFreeIssueItem(int index) async {
    // Get the free issue item from the list
    Map<String, dynamic> currentItem = Map.from(_freeIssue[index]);

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => FreeIssue(
        initialData: {
          'itemName': currentItem['itemName'],
          'itemCode': currentItem['itemCode'] ?? '',
          'quantity': currentItem['quantity'],
        },
      ),
    );

    if (result != null) {
      setState(() {
        _freeIssue[index] = {
          'itemName': result['itemName'],
          'itemCode': result['itemCode'],
          'quantity': result['quantity'],
        };
      });
    }
  }

  void _setPaymentDetails(Map<String, dynamic> paymentData) {
    setState(() {
      _cash = paymentData['cash'];
      _cheque = paymentData['cheque'];
      _balance = paymentData['balance'];
      _chequeNo = paymentData['chequeNo'] ?? '';
      _chequeDate = paymentData['chequeDate'] ?? '';
      _chequeBank = paymentData['chequeBank'] ?? '';
      _chequeBranch = paymentData['chequeBranch'] ?? '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Invoice', style: TextStyle(color: Colors.white)),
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
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 10),

              Row(
                children: [
                  const Text(
                    'Invoice No:  ',
                    style: TextStyle(
                      //fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    _invoiceNo,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Color.fromARGB(
                        255,
                        0,
                        0,
                        0,
                      ), // You can change the color as needed
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Customer Dropdown
              buildCustomerField(),

              const SizedBox(height: 20),

              // Address Field
              //buildAddressField('Address', initialValue: _address),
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
                        buildTableHeader(['Qty', 'Rate', 'Total', '']),
                        ..._addedItems.asMap().entries.map((entry) {
                          int index = entry.key;
                          Map<String, dynamic> item = entry.value;
                          return buildTableRowAdd(
                            item['itemName'],
                            item['quantity'].toStringAsFixed(2),
                            item['itemRate'].toStringAsFixed(2),
                            item['totalPrice'].toStringAsFixed(2),
                            () =>
                                _removeItem(index), // Pass the delete function
                            () => _editAddedItem(index),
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
                        buildTableHeader(['Qty', 'Rate', 'Total', '']),
                        ..._returnedItems.asMap().entries.map((entry) {
                          int index = entry.key;
                          Map<String, dynamic> item = entry.value;
                          return buildTableRowReturn(
                            item['itemName'] ?? 'Unknown',
                            item['quantity'].toStringAsFixed(2),
                            item['itemRate'].toStringAsFixed(2),
                            item['totalReturns'].toStringAsFixed(2),
                            () => _removeReturn(index),
                            () => _editReturnItem(index),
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
                        buildTableHeader(['', 'Quantity']),
                        ..._freeIssue.asMap().entries.map((entry) {
                          int index = entry.key;
                          Map<String, dynamic> item = entry.value;
                          return buildTableRowFree(
                            item['itemName'] ?? 'Unknown',
                            item['quantity'].toStringAsFixed(2),
                            () => _removeFreeIssue(index),
                            () => _editFreeIssueItem(
                              index,
                            ), // Pass the edit function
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
                  if (_cheque > 0.0) ...[
                    buildSummaryRow('Cheque No:', _chequeNo ?? ''),
                    buildSummaryRow('Cheque Date:', _chequeDate ?? ''),
                    buildSummaryRow('Bank:', _chequeBank ?? ''),
                    buildSummaryRow('Branch:', _chequeBranch ?? ''),
                  ],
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
                      backgroundColor: _name.isEmpty
                          ? Colors.grey
                          : const Color.fromARGB(255, 230, 147, 147),
                      padding: const EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: 40,
                      ),
                    ),
                    onPressed: _name.isEmpty
                        ? () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Please select a customer first'),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          }
                        : () async {
                            await _saveInvoice();
                            Navigator.push(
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
                          },
                    child: const Text('Save & Print'),
                  ),
                  const SizedBox(height: 10),
                ],
              ),

              //       Column(
              //       mainAxisAlignment: MainAxisAlignment.spaceBetween,
              //       children: [
              //       ElevatedButton(
              //       style: ElevatedButton.styleFrom(
              //         primary: Color.fromARGB(255, 226, 228, 108),
              //         padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 40),
              //       ),
              //       onPressed: () async {
              //         final result = await Navigator.push(
              //           context,
              //           MaterialPageRoute(
              //             builder: (context) => Invoice(
              //               addedItems: _addedItems,
              //               returnedItems: _returnedItems,
              //               freeIssue: _freeIssue,
              //               cash: _cash,
              //               cheque: _cheque,
              //               balance: _balance,
              //               totalPrice: calculateItemTotal(),
              //               totalReturn: calculateReturnTotal(),
              //               totalDiscount: calculateDiscountTotal(),
              //               total: calculateTotal(),
              //               route: _invoiceNo,
              //               name: _name,
              //               address: _address,
              //               chequeNo: _chequeNo,
              //               chequeDate: _chequeDate,
              //               chequeBank: _chequeBank,
              //               chequeBranch: _chequeBranch,
              //             ),
              //           ),
              //         );

              //         if (result != null) {
              //           _addItem(result); // Add the item to the list
              //         }
              //       },
              //       child: const Text('Print Invoice'),
              //     ),

              //     const SizedBox(height: 10),

              //       // Save Button
              //       ElevatedButton(
              //       style: ElevatedButton.styleFrom(
              //         primary: Color.fromARGB(255, 230, 147, 147),
              //         padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 40),
              //       ),
              //       onPressed: () async {
              //         await _saveInvoice(); // Save the invoice first
              //         Navigator.of(context).pushAndRemoveUntil(
              //           MaterialPageRoute(builder: (context) => HomeScreen()),
              //           (Route<dynamic> route) => false, // This removes all previous routes
              //         );
              //       },
              //       child: const Text('Save Invoice'),
              //     ),
              //     const SizedBox(height: 10),
              //   ],
              // ),
            ],
          ),
        ),
      ),
    );
  }

  // Details Field (Invoice Number)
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
            controller: TextEditingController(
              text: _invoiceNo,
            ), // Set the initial value
            readOnly: true, // Always make it read-only
          ),
        ),
      ],
    );
  }

  //Search Customer
  void _showSearchableCustomerDialog(BuildContext context) {
    TextEditingController searchController = TextEditingController();
    List<Map<String, dynamic>> filteredCustomers = List.from(_customers);

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return SingleChildScrollView(
              child: AlertDialog(
                title: const Text('Search Customer'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: searchController,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: 'Type customer name or code',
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
                          ? const Center(
                              child: Text('First load Customer page'),
                            )
                          : ListView.builder(
                              itemCount: filteredCustomers.length,
                              itemBuilder: (context, index) {
                                final customer = filteredCustomers[index];
                                return ListTile(
                                  title: Text(
                                    customer['cusname'] ?? 'Unknown Customer',
                                  ),
                                  // subtitle: Column(
                                  //   crossAxisAlignment: CrossAxisAlignment.start,
                                  //   children: [
                                  //     Text('Code: ${customer['cuscode'] ?? 'N/A'}'),
                                  //     Text('Address: ${customer['address'] ?? 'No Address'}'),
                                  //   ],
                                  // ),
                                  onTap: () {
                                    setState(() {
                                      _selectedCustomer = customer['cuscode'];
                                      _name = customer['cusname'] ?? '';
                                      _address = customer['address'] ?? '';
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
              ),
            );
          },
        );
      },
    ).then((_) {
      // This ensures the UI updates after dialog closes
      setState(() {});
    });
  }

  // Customer Field
  Widget buildCustomerField() {
    if (_isEditing) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Customer',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _name.isNotEmpty ? _name : 'No customer selected',
                  style: TextStyle(
                    fontSize: 16,
                    color: _name.isNotEmpty ? Colors.black : Colors.grey,
                  ),
                ),
                if (_selectedCustomer != null &&
                    _selectedCustomer!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Code: $_selectedCustomer',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
                if (_address.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    _address,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ],
            ),
          ),
        ],
      );
    } else {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Customer',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          InkWell(
            onTap: () => _showSearchableCustomerDialog(context),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _name.isNotEmpty ? _name : 'Select customer',
                              style: TextStyle(
                                fontSize: 16,
                                color: _name.isNotEmpty
                                    ? Colors.black
                                    : Colors.grey,
                              ),
                            ),
                            if (_selectedCustomer != null &&
                                _selectedCustomer!.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                'Code: $_selectedCustomer',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_drop_down),
                    ],
                  ),
                  if (_address.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      _address,
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      );
    }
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
    VoidCallback onEdit,
  ) {
    itemName = itemName ?? 'Unknown Item';
    quantity = quantity ?? '0';
    itemRate = itemRate ?? '0.00';
    total = total ?? '0.00';

    return Column(
      children: [
        // First row for item name
        Row(
          children: [
            IconButton(
              icon: const Icon(
                Icons.edit_square,
                color: Color.fromARGB(255, 57, 54, 244),
                size: 20,
              ),
              onPressed: onEdit,
            ),
            Expanded(child: Text(itemName)),
            IconButton(
              icon: const Icon(Icons.delete_forever, color: Colors.red),
              onPressed: onDelete,
            ),
          ],
        ),
        // Second row for other details
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(child: Text(quantity, textAlign: TextAlign.center)),
            Expanded(child: Text(itemRate, textAlign: TextAlign.center)),
            Expanded(child: Text(total, textAlign: TextAlign.center)),
            // Empty expanded to balance the space (since delete button is above)
            const Expanded(child: SizedBox()),
          ],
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
    VoidCallback onEdit,
  ) {
    return Column(
      children: [
        // First row for item name
        Row(
          children: [
            IconButton(
              icon: const Icon(
                Icons.edit_square,
                color: Color.fromARGB(255, 57, 54, 244),
                size: 20,
              ),
              onPressed: onEdit,
            ),
            Expanded(child: Text(itemName)),
            IconButton(
              icon: const Icon(Icons.delete_forever, color: Colors.red),
              onPressed: onDelete,
            ),
          ],
        ),
        // Second row for other details
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(child: Text(quantity, textAlign: TextAlign.center)),
            Expanded(child: Text(itemRate, textAlign: TextAlign.center)),
            Expanded(child: Text(total, textAlign: TextAlign.center)),
            // Empty expanded to balance the space (since delete button is above)
            const Expanded(child: SizedBox()),
          ],
        ), // Optional divider between items
      ],
    );
  }

  // Build row with delete icon for free issue items
  //   Widget buildTableRowFree(
  //     String itemName, String quantity, VoidCallback onDelete) {
  //   return Column(
  //     children: [
  //       // First row for item name
  //       Row(
  //         children: [
  //           Expanded(
  //             child: Text(
  //               itemName,
  //             ),
  //           ),
  //           IconButton(
  //             icon: Icon(Icons.delete, color: Colors.red),
  //             onPressed: onDelete,
  //           ),
  //         ],
  //       ),
  //       // Second row for other details
  //       Row(
  //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //         children: [
  //           Expanded(child: Text('', textAlign: TextAlign.center)),
  //           Expanded(child: Text('', textAlign: TextAlign.center)),
  //           Expanded(child: Text(quantity, textAlign: TextAlign.center)),
  //           Expanded(child: SizedBox()),
  //         ],
  //       ), // Optional divider between items
  //     ],
  //   );
  // }

  Widget buildTableRowFree(
    String itemName,
    String quantity,
    VoidCallback onDelete,
    VoidCallback onEdit,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          icon: const Icon(
            Icons.edit_square,
            color: Color.fromARGB(255, 57, 54, 244),
            size: 20,
          ),
          onPressed: onEdit,
        ),
        Expanded(child: Text(itemName, textAlign: TextAlign.center)),
        Expanded(child: Text(quantity, textAlign: TextAlign.center)),
        IconButton(
          icon: const Icon(Icons.delete_forever, color: Colors.red),
          onPressed: onDelete,
        ),
      ],
    );
  }

  // Helper method to display summary rows
  Widget buildSummaryRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value.toString()), // Convert value to string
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
