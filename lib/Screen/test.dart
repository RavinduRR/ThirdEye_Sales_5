
// import 'dart:convert';
// import 'dart:core';

// import 'package:flutter/material.dart';
// import 'package:flutter_secure_storage/flutter_secure_storage.dart';
// import 'package:http/http.dart' as http;
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:teapp/Screen/InvoicePages/AddItem.dart';
// import 'package:teapp/Screen/InvoicePages/Invoice.dart';
// import 'package:teapp/Screen/SalesOrderPages/SavedSalesOrderPage.dart';

// class SalesOrderPage extends StatefulWidget {
//   @override
//   _SalesOrderPageState createState() => _SalesOrderPageState();
// }

// class _SalesOrderPageState extends State<SalesOrderPage> {
//   List<Map<String, dynamic>> _customers = []; // Store fetched customers
//   List<Map<String, dynamic>> _addedItems = [];
//   String _salesOrderNo = '';
//   String _name = '';
//   String _address = '';
//   String? _selectedCustomer;
  
//   TextEditingController _salesOrderNoController = TextEditingController(); // Declare the controller

//   List<Map<String, dynamic>> _savedsalesOrder = [];
//   Map<String, dynamic> _currentsalesOrder = {}; // For storing current salesOrder data
//   int? _editingIndex;
  
//   bool _isEditing = false;
  
  

//   @override
//   void initState() {
//     super.initState();
//     _loadSavedSalesOrder(); // Load saved salesOrders
//     _loadStoredCustomers(); // Load customers from SharedPreferences
//     _getInitialsalesOrderNumber(); // Fetch the initial salesOrder number
//   }

//   @override
//   void dispose() {
//     _salesOrderNoController.dispose(); // Dispose of the controller
//     super.dispose();
//   }

//   // Load saved salesOrders from shared preferences
//   Future<void> _loadSavedSalesOrder() async {
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     String? savedSalesOrders = prefs.getString('savedSalesOrders');
//     if (savedSalesOrders != null) {
//       setState(() {
//         _savedsalesOrder =
//             List<Map<String, dynamic>>.from(json.decode(savedSalesOrders));
//       });
//     }
//   }

//   // Load customers from SharedPreferences
//   Future<void> _loadStoredCustomers() async {
//     final prefs = await SharedPreferences.getInstance();
//     final storedCustomers = prefs.getString('customers');

//     if (storedCustomers != null) {
//       setState(() {
//         _customers =
//             List<Map<String, dynamic>>.from(jsonDecode(storedCustomers))
//                 .cast<Map<String, dynamic>>();
//       });
//     }
//   }



// Future<void> _saveInvoice() async {
//   SharedPreferences prefs = await SharedPreferences.getInstance();
//   Map<String, dynamic> newSalesOrder = {
//     'serial': _salesOrderNo, // Changed from invoiceNo to serial
//     'name': _name,
//     'address': _address,
//     'addedItems': _addedItems,
//     'totalPrice': calculateItemTotal(),
//     'totalDiscount': calculateDiscountTotal(),
//     'total': calculateItemTotal(),
//     // Add any other fields you need for the sales order
//   };

//   String? savedSalesOrdersString = prefs.getString('savedSalesOrders');
//   List<Map<String, dynamic>> savedSalesOrders = [];

//   if (savedSalesOrdersString != null) {
//     savedSalesOrders = List<Map<String, dynamic>>.from(json.decode(savedSalesOrdersString));
//   }

//   if (_editingIndex != null) {
//     // Update existing sales order
//     savedSalesOrders[_editingIndex!] = newSalesOrder;
//   } else {
//     // Add new sales order
//     savedSalesOrders.add(newSalesOrder);
//   }

//   // Save updated sales orders back to SharedPreferences
//   await prefs.setString('savedSalesOrders', json.encode(savedSalesOrders));

//   // Show success message
//   ScaffoldMessenger.of(context).showSnackBar(
//     SnackBar(
//       content: Text('Sales Order ${_editingIndex != null ? 'updated' : 'saved'} successfully!'),
//       duration: Duration(seconds: 3),
//     ),
//   );

//   // Reset editing state if needed
//   if (_editingIndex != null) {
//     setState(() {
//       _editingIndex = null;
//       _currentsalesOrder = {};
//     });
//   }
// }


// //..............................................show invoice no



// // Fetch the initial sales order number
// Future<void> _getInitialsalesOrderNumber() async {
//   SharedPreferences prefs = await SharedPreferences.getInstance();
//   String? savedSalesOrdersString = prefs.getString('savedSalesOrders');
//   List<Map<String, dynamic>> savedSalesOrders = [];

//   if (savedSalesOrdersString != null) {
//     savedSalesOrders = List<Map<String, dynamic>>.from(json.decode(savedSalesOrdersString));
//   }

//   String? newSerialNumber;

//   if (savedSalesOrders.isNotEmpty) {
//     // Use the last serial number from saved sales orders
//     String lastSerial = savedSalesOrders.last['serial'];
//     newSerialNumber = getNextSerialNumber(lastSerial);
//   } else {
//     // Call API to get a new serial number
//     newSerialNumber = await _getSerialNumberFromAPI({});
//   }

//   if (newSerialNumber != null) {
//     setState(() {
//       _salesOrderNo = newSerialNumber!;
//     });
//   } else {
//     // Handle the case where newSerialNumber is null
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(content: Text('Failed to retrieve a new sales order number.')),
//     );
//   }
// }

// String getNextSerialNumber(String lastSerial) {
//   final parts = lastSerial.split('/');
//   final numberPart = int.parse(parts[1]);
//   final newNumberPart = numberPart + 1; // Increment the serial number
//   return '${parts[0]}/${newNumberPart.toString().padLeft(5, '0')}'; // Ensure 5 digits
// }

// Future<String?> _getSerialNumberFromAPI(Map<String, dynamic> invoiceData) async {
//   final storage = const FlutterSecureStorage();
//   final token1 = await storage.read(key: 'token1');
//   final token2 = await storage.read(key: 'token2');

//   print('Token1: $token1');
//   print('Token2: $token2');

//   if (token1 == null || token2 == null) {
//     final errorMessage = 'Tokens not found';
//     print(errorMessage);
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(content: Text(errorMessage)),
//     );
//     return null;
//   }

//   try {
//     final response = await http.post(
//       Uri.parse('https://www.cloudaccountz.com/main_api/Api/joSerial'),
//       headers: {
//         'api-key': token2,
//         'Content-Type': 'application/json',
//       },
//       body: jsonEncode({
//         'tokenX': token1,
//       }),
//     );

//     if (response.statusCode == 200) {
//       final responseData = json.decode(response.body);
//       if (responseData['result'] == 'success') {
//         // Check if invSerial exists and is a non-empty list
//         if (responseData['joSerial'] != null &&
//             responseData['joSerial'] is List &&
//             responseData['joSerial'].isNotEmpty) {
//           return responseData['joSerial'][0]['joPrefix'];
//         } else {
//           final errorMessage = 'Invalid serial number format from API';
//           print(errorMessage);
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(content: Text(errorMessage)),
//           );
//           return null;
//         }
//       } else {
//         final errorMessage = 'Failed to get serial number: ${responseData['message'] ?? 'Unknown error'}';
//         print(errorMessage);
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text(errorMessage)),
//         );
//       }
//     } else {
//       final errorMessage = 'Error: ${response.reasonPhrase}';
//       print(errorMessage);
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(errorMessage)),
//       );
//     }
//   } catch (error) {
//     final errorMessage = 'An error occurred: $error';
//     print(errorMessage);
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(content: Text(errorMessage)),
//     );
//   }
//   return null;
// }


//   // Navigate to Saved salesOrder Page
//   Future<void> _viewSavedsalesOrder() async {
//   final result = await Navigator.push(
//     context,
//     MaterialPageRoute(builder: (context) => SavedSalesOrderPage()),
//   );

//   if (result != null && result['salesOrder'] != null) {
//     final int index = result['index'];
//     if (index >= 0 && index < _savedsalesOrder.length) {
//       setState(() {
//         _currentsalesOrder = result['invoice'];
//         _editingIndex = index;
//         _isEditing = true; // Set editing mode
//         _salesOrderNo = _currentsalesOrder['serial'] ?? '';
//         _name = _currentsalesOrder['name'] ?? 'Unknown Customer';
//         _address = _currentsalesOrder['address'] ?? 'No Address';
//         _addedItems = List<Map<String, dynamic>>.from(_currentsalesOrder['addedItems'] ?? []);
//       });
//     }
//   }
// }


//   void _addItem(Map<String, dynamic> newItem) {
//     setState(() {
//       _addedItems.add(newItem);
//     });
//   }

//   void _removeItem(int index) {
//     setState(() {
//       _addedItems.removeAt(index);
//     });
//   }

//   //Customer Search
//   void _showSearchableCustomerDialog(BuildContext context) {
//   TextEditingController searchController = TextEditingController();
//   List<Map<String, dynamic>> filteredCustomers = List.from(_customers);

//   showDialog(
//     context: context,
//     builder: (context) {
//       return StatefulBuilder(
//         builder: (context, setState) {
//           return AlertDialog(
//             title: const Text('Search Customer'),
//             content: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 TextField(
//                   controller: searchController,
//                   decoration: const InputDecoration(
//                     border: OutlineInputBorder(),
//                     labelText: 'Type customer name or code',
//                     prefixIcon: Icon(Icons.search),
//                   ),
//                   onChanged: (value) {
//                     setState(() {
//                       filteredCustomers = _customers
//                           .where((customer) => 
//                               (customer['cusname']?.toString() ?? '')
//                                   .toLowerCase()
//                                   .contains(value.toLowerCase()) ||
//                               (customer['cuscode']?.toString() ?? '')
//                                   .toLowerCase()
//                                   .contains(value.toLowerCase()))
//                           .toList();
//                     });
//                   },
//                 ),
//                 const SizedBox(height: 10),
//                 SizedBox(
//                   height: 300,
//                   width: 300,
//                   child: filteredCustomers.isEmpty
//                       ? const Center(child: Text('No customers found'))
//                       : ListView.builder(
//                           itemCount: filteredCustomers.length,
//                           itemBuilder: (context, index) {
//                             final customer = filteredCustomers[index];
//                             return ListTile(
//                               title: Text(customer['cusname'] ?? 'Unknown Customer'),
//                               subtitle: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Text('Code: ${customer['cuscode'] ?? 'N/A'}'),
//                                   Text('Address: ${customer['address'] ?? 'No Address'}'),
//                                 ],
//                               ),
//                               onTap: () {
//                                 setState(() {
//                                   _selectedCustomer = customer['cuscode'];
//                                   _name = customer['cusname'] ?? '';
//                                   _address = customer['address'] ?? '';
//                                 });
//                                 Navigator.pop(context);
//                               },
//                             );
//                           },
//                         ),
//                 ),
//               ],
//             ),
//             actions: [
//               TextButton(
//                 onPressed: () => Navigator.pop(context),
//                 child: const Text('Cancel'),
//               ),
//             ],
//           );
//         },
//       );
//     },
//   ).then((_) {
//     // This ensures the UI updates after dialog closes
//     setState(() {});
//   });
// }


  

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Sales Order'),
//         backgroundColor: Color.fromARGB(255, 178, 252, 176),
//         actions: [
//           ElevatedButton(
//             style: ElevatedButton.styleFrom(
//               primary: Color.fromARGB(255, 39, 180, 235),
//               padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 18),
//             ),
//             onPressed: _viewSavedsalesOrder,
//             child: const Text('Save Sales Orders'),
//           ),
//         ],
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: SingleChildScrollView(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.stretch,
//             children: [
//               SizedBox(height: 10),

              
//               buildDetailsField('Sales Order No ', initialValue: _salesOrderNo),

//               const SizedBox(height: 20),

//               // Customer Dropdown
//               buildCustomerField(),

//               const SizedBox(height: 20),

//               // Address Field
//               buildAddressField('Address', initialValue: _address),

//               const SizedBox(height: 20),

//               // Add Item Button with popup
//               ElevatedButton(
//                 style: ElevatedButton.styleFrom(
//                   primary: Colors.lightGreen,
//                   padding: const EdgeInsets.symmetric(vertical: 16),
//                 ),
//                 onPressed: () async {
//                   final result = await showDialog<Map<String, dynamic>>(
//                     context: context,
//                     builder: (context) => AddItemDialog(),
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
//                         buildTableHeader(['Item Name', 'Qty', 'Rate', 'Total', '']),
//                         ..._addedItems.asMap().entries.map((entry) {
//                           int index = entry.key;
//                           Map<String, dynamic> item = entry.value;
//                           return buildTableRowAdd(
//                             item['itemName'],
//                             item['quantity'].toString(),
//                             item['itemRate'].toString(),
//                             item['totalPrice'].toStringAsFixed(2),
//                             () => _removeItem(index), // Pass the delete function
//                           );
//                         }).toList(),
//                         Divider(),

//                         // Display total price
//                         Padding(
//                           padding: const EdgeInsets.only(top: 1.0),
//                           child: Text(
//                             'Total: \Rs.${calculateItemTotal().toStringAsFixed(2)}',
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


//               const SizedBox(height: 20),

              
//               SizedBox(height: 10),


//               const SizedBox(height: 10),

//               // Print and Create Buttons
//               Column(
//   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//   children: [
//     ElevatedButton(
//   style: ElevatedButton.styleFrom(
//     primary: Color.fromARGB(255, 230, 147, 147),
//     padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 40),
//   ),
//   onPressed: () async {
//     // First save the sales order
//     await _saveInvoice();
    
//     // Then navigate to invoice page with the correct data
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (context) => Invoice(
//           addedItems: _addedItems,
//           name: _name,
//           address: _address,
//           returnedItems: [], // Empty for sales order
//           freeIssue: [], // Empty for sales order
//           cash: 0.0, // Default value
//           cheque: 0.0, // Default value
//           totalPrice: calculateItemTotal(),
//           totalReturn: 0.0, // No returns in sales order
//           totalDiscount: calculateDiscountTotal(),
//           total: calculateItemTotal(), // For sales order, total is same as totalPrice
//           route: _salesOrderNo, // Pass the sales order number as route
//           chequeNo: '', // Empty for sales order
//           chequeDate: '', // Empty for sales order
//           chequeBank: '', // Empty for sales order
//           chequeBranch: '', // Empty for sales order
//           balance: 0.0, // Default value
//         ),
//       ),
//     );
//   },
//   child: const Text('Save & Print'),
// ),
//     const SizedBox(height: 10),
//   ],
// ),
// ],
//           ),
//         ),
//       ),
//     );
//   }


// // Details Field (Invoice Number)
// Widget buildDetailsField(String label, {String? initialValue}) {
//   return Column(
//     crossAxisAlignment: CrossAxisAlignment.start,
//     children: [
//       Text(
//         label,
//         style: const TextStyle(fontWeight: FontWeight.bold),
//       ),
//       const SizedBox(height: 5),
//       Container(
//         padding: const EdgeInsets.all(12),
//         decoration: BoxDecoration(
//           border: Border.all(color: Colors.grey),
//           borderRadius: BorderRadius.circular(8),
//         ),
//         child: TextField(
//           maxLines: 1,
//           decoration: InputDecoration.collapsed(hintText: ''),
//           controller: TextEditingController(text: _salesOrderNo), // Set the initial value
//           readOnly: true, // Always make it read-only
//         ),
//       ),
//     ],
//   );
// }

// // Customer Field
// Widget buildCustomerField() {
//   return Column(
//     crossAxisAlignment: CrossAxisAlignment.start,
//     children: [
//       const Text(
//         'Customer',
//         style: TextStyle(
//           fontWeight: FontWeight.bold,
//           fontSize: 16,
//         ),
//       ),
//       const SizedBox(height: 8),
//       InkWell(
//         onTap: () => _showSearchableCustomerDialog(context),
//         child: Container(
//           padding: const EdgeInsets.all(12),
//           decoration: BoxDecoration(
//             border: Border.all(color: Colors.grey),
//             borderRadius: BorderRadius.circular(8),
//           ),
//           child: Row(
//             children: [
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       _name.isNotEmpty ? _name : 'Tap to select customer',
//                       style: TextStyle(
//                         fontSize: 16,
//                         color: _name.isNotEmpty ? Colors.black : Colors.grey,
//                       ),
//                     ),
//                     if (_selectedCustomer != null) ...[
//                       const SizedBox(height: 4),
//                       Text(
//                         'Code: $_selectedCustomer',
//                         style: const TextStyle(
//                           fontSize: 12,
//                           color: Colors.grey,
//                         ),
//                       ),
//                     ],
//                   ],
//                 ),
//               ),
//               const Icon(Icons.arrow_drop_down),
//             ],
//           ),
//         ),
//       ),
//     ],
//   );
// }

// // Address Field
// Widget buildAddressField(String label, {String? initialValue}) {
//   return Column(
//     crossAxisAlignment: CrossAxisAlignment.start,
//     children: [
//       Text(
//         label,
//         style: const TextStyle(
//           fontWeight: FontWeight.bold,
//           fontSize: 16,
//         ),
//       ),
//       const SizedBox(height: 8),
//       Container(
//         padding: const EdgeInsets.all(12),
//         decoration: BoxDecoration(
//           border: Border.all(color: Colors.grey),
//           borderRadius: BorderRadius.circular(8),
//         ),
//         child: Text(
//           _address.isNotEmpty ? _address : 'No address selected',
//           style: TextStyle(
//             fontSize: 16,
//             color: _address.isNotEmpty ? Colors.black : Colors.grey,
//           ),
//         ),
//       ),
//     ],
//   );
// }

//   // Button
//   Widget buildButton(String label, Color color, {int flex = 0}) {
//     return Expanded(
//       flex: flex,
//       child: ElevatedButton(
//         style: ElevatedButton.styleFrom(
//           primary: color,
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
//           .map((col) => Expanded(
//                 child: Text(
//                   col,
//                   textAlign: TextAlign.center,
//                   style: const TextStyle(fontWeight: FontWeight.bold),
//                 ),
//               ))
//           .toList(),
//     );
//   }

//   // Build row with delete icon for added items
//   Widget buildTableRowAdd(
//     String itemName, String quantity, String itemRate,
//     String total, VoidCallback onDelete) {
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
//             icon: Icon(Icons.delete_forever, color: Colors.red),
//             onPressed: onDelete,
//           ),
//         ],
//       ),
//       // Second row for other details
//       Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Expanded(child: Text(quantity, textAlign: TextAlign.center)),
//           Expanded(child: Text(itemRate, textAlign: TextAlign.center)),
//           Expanded(child: Text(total, textAlign: TextAlign.center)),
//           // Empty expanded to balance the space (since delete button is above)
//           Expanded(child: SizedBox()),
//         ],
//       ),
//     ],
//   );
// }


//   // Helper method to display summary rows
// Widget buildSummaryRow(String label, dynamic value) {
//   return Padding(
//     padding: const EdgeInsets.symmetric(vertical: 5.0),
//     child: Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
//         Text(value.toString()), // Convert value to string
//       ],
//     ),
//   );
// }

//   // Function to calculate total price
//   double calculateItemTotal() {
//     double total = 0;
//     for (var item in _addedItems) {
//       double totalPrice = item['totalPrice'] ?? 0;
//       total += (totalPrice);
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

//     // Final total = Total added items - Total returned items
//     return totalPrice - totalReturn;
//   }
// }

