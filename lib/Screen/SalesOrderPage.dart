// import 'dart:convert';
// import 'dart:core';

// import 'package:flutter/material.dart';
// import 'package:flutter_secure_storage/flutter_secure_storage.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:http/http.dart' as http;
// import 'package:sales/Screen/SalesOrderPages/SalesOrder.dart';
// import 'package:sales/Screen/SalesOrderPages/SalesOrderItem.dart';
// import 'package:sales/Screen/SalesOrderPages/SavedSalesOrderPage.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// class SalesOrderPage extends StatefulWidget {
//   const SalesOrderPage({super.key});

//   @override
//   _SalesOrderPageState createState() => _SalesOrderPageState();
// }

// class _SalesOrderPageState extends State<SalesOrderPage> {
//   List<Map<String, dynamic>> _customers = [];
//   List<Map<String, dynamic>> _addedItems = [];
//   String _salesOrderNo = '';
//   String _name = '';
//   String _address = '';
//   String _savedLocation = '';
//   String? _selectedCustomer;
//   String _currentLocation = 'Location not available';
//   Position? _currentPosition;
//   bool _isLoadingLocation = false;
//   bool _locationSaved = false;

//   final TextEditingController _salesOrderNoController = TextEditingController();

//   List<Map<String, dynamic>> _savedsalesOrder = [];
//   Map<String, dynamic> _currentsalesOrder = {};
//   int? _editingIndex;
//   bool _isEditing = false;

//   @override
//   void initState() {
//     super.initState();
//     _loadStoredCustomers();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       final args =
//           ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
//       if (args != null && args['salesOrder'] != null) {
//         _handleEditMode(args);
//       } else {
//         _getInitialsalesOrderNumber();
//       }
//     });
//   }

//   void _handleEditMode(Map<String, dynamic> args) {
//     final salesOrder = args['salesOrder'] as Map<String, dynamic>;
//     final int index = args['index'];

//     setState(() {
//       _currentsalesOrder = salesOrder;
//       _editingIndex = index;
//       _isEditing = true;
//       _salesOrderNo = salesOrder['serial'] ?? '';
//       _name = salesOrder['name'] ?? 'Unknown Customer';
//       _address = salesOrder['address'] ?? 'No Address';
//       _addedItems = List<Map<String, dynamic>>.from(
//         salesOrder['addedItems'] ?? [],
//       );
//       _savedLocation = salesOrder['location'] ?? '';
//       _currentLocation = salesOrder['location'] ?? 'Location not available';
//       _locationSaved =
//           salesOrder['location'] != null &&
//           salesOrder['location'] != 'Location not available';
//     });
//   }

//   @override
//   void dispose() {
//     _salesOrderNoController.dispose();
//     super.dispose();
//   }

//   Future<void> _getCurrentLocation() async {
//     setState(() {
//       _isLoadingLocation = true;
//       _locationSaved = false;
//     });

//     try {
//       bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
//       if (!serviceEnabled) {
//         setState(() {
//           _currentLocation = 'Location services are disabled';
//           _isLoadingLocation = false;
//         });
//         return;
//       }

//       LocationPermission permission = await Geolocator.checkPermission();
//       if (permission == LocationPermission.denied) {
//         permission = await Geolocator.requestPermission();
//         if (permission == LocationPermission.denied) {
//           setState(() {
//             _currentLocation = 'Location permissions are denied';
//             _isLoadingLocation = false;
//           });
//           return;
//         }
//       }

//       if (permission == LocationPermission.deniedForever) {
//         setState(() {
//           _currentLocation = 'Location permissions are permanently denied';
//           _isLoadingLocation = false;
//         });
//         return;
//       }

//       Position position = await Geolocator.getCurrentPosition(
//         desiredAccuracy: LocationAccuracy.high,
//       );

//       setState(() {
//         _currentPosition = position;
//         _currentLocation =
//             'Lat: ${position.latitude.toStringAsFixed(6)}, Long: ${position.longitude.toStringAsFixed(6)}';
//         _savedLocation = _currentLocation; // Save the location
//         _locationSaved = true; // Mark as saved
//         _isLoadingLocation = false;
//       });

//       // Show success message
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Location saved successfully'),
//           duration: Duration(seconds: 2),
//         ),
//       );
//     } catch (e) {
//       setState(() {
//         _currentLocation = 'Error getting location: ${e.toString()}';
//         _isLoadingLocation = false;
//       });
//     }
//   }

//   Future<void> _openMap() async {
//     if (_currentPosition == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('No location available. Please check location first.'),
//         ),
//       );
//       return;
//     }

//     // Try multiple map URL schemes
//     final String googleMapsUrl =
//         "https://www.google.com/maps/search/?api=1&query=${_currentPosition!.latitude},${_currentPosition!.longitude}";

//     final String geoUrl =
//         "geo:${_currentPosition!.latitude},${_currentPosition!.longitude}";

//     try {
//       // Try Google Maps
//       if (await canLaunch(googleMapsUrl)) {
//         await launch(googleMapsUrl);
//       }
//       // Try geo: scheme (Android)
//       else if (await canLaunch(geoUrl)) {
//         await launch(geoUrl);
//       }
//       // As last resort, open in browser
//       else {
//         final String fallbackUrl =
//             "https://www.google.com/maps?q=${_currentPosition!.latitude},${_currentPosition!.longitude}";
//         if (await canLaunch(fallbackUrl)) {
//           await launch(fallbackUrl);
//         } else {
//           throw 'No maps application available';
//         }
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Failed to open maps: ${e.toString()}'),
//           duration: const Duration(seconds: 3),
//         ),
//       );
//     }
//   }

//   Future<void> _loadSavedSalesOrder() async {
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     String? savedSalesOrders = prefs.getString('savedSalesOrders');
//     setState(() {
//       _savedsalesOrder = List<Map<String, dynamic>>.from(
//         json.decode(savedSalesOrders ?? '[]'),
//       );
//     });
//   }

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

//     Map<String, dynamic> newSalesOrder = {
//       'serial': _salesOrderNo,
//       'name': _name,
//       'address': _address,
//       'addedItems': _addedItems,
//       'location': _savedLocation,
//       'totalPrice': calculateItemTotal(),
//       'totalDiscount': calculateDiscountTotal(),
//       'total': calculateItemTotal(),
//       'savedDate': formattedDate, // Add date
//       'savedTime': formattedTime, // Add time
//     };

//     String? savedSalesOrdersString = prefs.getString('savedSalesOrders');
//     List<Map<String, dynamic>> savedSalesOrders = [];

//     savedSalesOrders = List<Map<String, dynamic>>.from(
//       json.decode(savedSalesOrdersString ?? '[]'),
//     );

//     if (_editingIndex != null) {
//       savedSalesOrders[_editingIndex!] = newSalesOrder;
//     } else {
//       savedSalesOrders.add(newSalesOrder);
//     }

//     await prefs.setString('savedSalesOrders', json.encode(savedSalesOrders));

//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(
//           'Sales Order ${_editingIndex != null ? 'updated' : 'saved'} successfully!',
//         ),
//         duration: const Duration(seconds: 3),
//       ),
//     );

//     if (_editingIndex != null) {
//       setState(() {
//         _editingIndex = null;
//         _currentsalesOrder = {};
//       });
//     }
//   }

//   Future<void> _getInitialsalesOrderNumber() async {
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     String? savedSalesOrdersString = prefs.getString('savedSalesOrders');
//     List<Map<String, dynamic>> savedSalesOrders = [];

//     savedSalesOrders = List<Map<String, dynamic>>.from(
//       json.decode(savedSalesOrdersString ?? '[]'),
//     );

//     String? newSerialNumber;

//     if (savedSalesOrders.isNotEmpty) {
//       String lastSerial = savedSalesOrders.last['serial'];
//       newSerialNumber = getNextSerialNumber(lastSerial);
//     } else {
//       newSerialNumber = await _getSerialNumberFromAPI({});
//     }

//     if (newSerialNumber != null) {
//       setState(() {
//         _salesOrderNo = newSerialNumber!;
//       });
//     } else {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Failed to retrieve a new sales order number.'),
//         ),
//       );
//     }
//   }

//   String getNextSerialNumber(String lastSerial) {
//     final parts = lastSerial.split('/');
//     final numberPart = int.parse(parts[1]);
//     final newNumberPart = numberPart + 1;
//     return '${parts[0]}/${newNumberPart.toString().padLeft(5, '0')}';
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
//         Uri.parse('https://www.cloudaccountz.com/main_api/Api/joSerial'),
//         //Uri.parse('http://208.117.85.251/main_api/Api/joSerial'),
//         headers: {'api-key': token2, 'Content-Type': 'application/json'},
//         body: jsonEncode({'tokenX': token1}),
//       );

//       if (response.statusCode == 200) {
//         final responseData = json.decode(response.body);
//         if (responseData['result'] == 'success') {
//           if (responseData['joSerial'] != null &&
//               responseData['joSerial'] is List &&
//               responseData['joSerial'].isNotEmpty) {
//             return responseData['joSerial'][0]['joPrefix'];
//           }
//         }
//       }
//     } catch (error) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('An error occurred: $error')));
//     }
//     return null;
//   }

//   Future<void> _viewSavedsalesOrder() async {
//     final result = await Navigator.push(
//       context,
//       MaterialPageRoute(builder: (context) => const SavedSalesOrderPage()),
//     );

//     if (result != null && result['salesOrder'] != null) {
//       final salesOrder = result['salesOrder'] as Map<String, dynamic>;
//       final int index = result['index'];

//       setState(() {
//         _currentsalesOrder = salesOrder;
//         _editingIndex = index;
//         _isEditing = true;
//         _salesOrderNo = salesOrder['serial'] ?? '';
//         _name = salesOrder['name'] ?? 'Unknown Customer';
//         _address = salesOrder['address'] ?? 'No Address';
//         _addedItems = List<Map<String, dynamic>>.from(
//           salesOrder['addedItems'] ?? [],
//         );
//       });
//     }
//   }

//   void _addItem(Map<String, dynamic> newItem) {
//     // Convert all numeric values to double
//     final convertedItem = {
//       'itemCode': newItem['itemCode'] ?? '',
//       'itemName': newItem['itemName'],
//       'quantity': (newItem['quantity'] ?? 0).toDouble(),
//       'itemRate': (newItem['itemRate'] ?? 0).toDouble(),
//       'totalPrice': (newItem['totalPrice'] ?? 0).toDouble(),
//       'totalDiscount': (newItem['totalDiscount'] ?? 0).toDouble(),
//     };

//     setState(() {
//       _addedItems.add(convertedItem);
//     });
//   }

//   void _removeItem(int index) {
//     setState(() {
//       _addedItems.removeAt(index);
//     });
//   }

//   void _editItem(int index) async {
//     // Ensure we have the current item with all fields
//     Map<String, dynamic> currentItem = Map.from(_addedItems[index]);

//     // Add onHand if it's missing
//     if (!currentItem.containsKey('onHand')) {
//       currentItem['onHand'] = 0; // Default value if missing
//     }

//     final result = await showDialog<Map<String, dynamic>>(
//       context: context,
//       builder: (context) => SalesItemDialog(
//         initialData: {
//           'itemName': currentItem['itemName'],
//           'itemCode': currentItem['itemCode'] ?? '',
//           'quantity': currentItem['quantity'],
//           'itemRate': currentItem['itemRate'],
//           'discount': currentItem['discount'] ?? 0,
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
//           'Discount': result['discount'],
//           'totalPrice': result['totalPrice'],
//           'onHand':
//               result['onHand'] ?? currentItem['onHand'], // Preserve onHand
//         };
//       });
//     }
//   }

//   double calculateItemTotal() {
//     double total = 0.0;
//     for (var item in _addedItems) {
//       total += (item['totalPrice'] ?? 0.0).toDouble();
//     }
//     return total;
//   }

//   double calculateDiscountTotal() {
//     double total = 0.0;
//     for (var item in _addedItems) {
//       total += (item['totalDiscount'] ?? 0.0).toDouble();
//     }
//     return total;
//   }

//   double calculateRetentionTotal() {
//     double total = 0.0;
//     for (var item in _addedItems) {
//       total +=
//           (item['retention'] ?? 0.0).toDouble() *
//           (item['quantity'] ?? 0.0).toDouble();
//     }
//     return total;
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Sales Order', style: TextStyle(color: Colors.white)),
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
//                     'SO No:  ',
//                     style: TextStyle(
//                       //fontWeight: FontWeight.bold,
//                       fontSize: 16,
//                     ),
//                   ),
//                   Text(
//                     _salesOrderNo,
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

//               ElevatedButton(
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: const Color.fromARGB(255, 255, 255, 255),
//                   padding: const EdgeInsets.symmetric(
//                     vertical: 16,
//                     horizontal: 10,
//                   ),
//                 ),
//                 onPressed: _getCurrentLocation,
//                 child: _isLoadingLocation
//                     ? const CircularProgressIndicator(color: Colors.white)
//                     : const Text('Check & Save Location'),
//               ),

//               const SizedBox(height: 10),
//               Row(
//                 children: [
//                   Expanded(
//                     child: Text(
//                       _locationSaved
//                           ? 'Saved Location: $_savedLocation'
//                           : 'Current Location: $_currentLocation',
//                       style: TextStyle(
//                         fontSize: 16,
//                         color: _locationSaved ? Colors.green : Colors.grey[700],
//                       ),
//                     ),
//                   ),
//                   if (_currentPosition != null) ...[
//                     const SizedBox(width: 10),
//                     ElevatedButton(
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.green,
//                         padding: const EdgeInsets.symmetric(
//                           vertical: 8,
//                           horizontal: 12,
//                         ),
//                       ),
//                       onPressed: _openMap,
//                       child: const Text('View Map'),
//                     ),
//                   ],
//                 ],
//               ),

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
//                     builder: (context) => const SalesItemDialog(),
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
//                             () => _editItem(index),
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

//               const SizedBox(height: 20),

//               const SizedBox(height: 10),

//               const SizedBox(height: 10),

//               // Print and Create Buttons
//               Column(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   ElevatedButton(
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: _name.isEmpty
//                           ? Colors
//                                 .grey // Disabled color
//                           : const Color.fromARGB(
//                               255,
//                               230,
//                               147,
//                               147,
//                             ), // Normal color
//                       padding: const EdgeInsets.symmetric(
//                         vertical: 16,
//                         horizontal: 40,
//                       ),
//                     ),
//                     onPressed: _name.isEmpty
//                         ? () {
//                             // Show message when disabled button is clicked
//                             ScaffoldMessenger.of(context).showSnackBar(
//                               SnackBar(
//                                 content: const Text(
//                                   'Please select a customer first',
//                                 ),
//                                 duration: const Duration(seconds: 2),
//                                 behavior: SnackBarBehavior.floating,
//                                 shape: RoundedRectangleBorder(
//                                   borderRadius: BorderRadius.circular(10),
//                                 ),
//                               ),
//                             );
//                           }
//                         : () async {
//                             // First save the sales order
//                             await _saveInvoice();

//                             // Then navigate to invoice page with the correct data
//                             Navigator.push(
//                               context,
//                               MaterialPageRoute(
//                                 builder: (context) => SalesOrder(
//                                   addedItems: _addedItems,
//                                   name: _name,
//                                   address: _address,
//                                   returnedItems: const [],
//                                   freeIssue: const [],
//                                   cash: 0.0,
//                                   cheque: 0.0,
//                                   totalPrice: calculateItemTotal(),
//                                   totalReturn: 0.0,
//                                   totalDiscount: calculateDiscountTotal(),
//                                   total: calculateItemTotal(),
//                                   route: _salesOrderNo,
//                                   chequeNo: '',
//                                   chequeDate: '',
//                                   chequeBank: '',
//                                   chequeBranch: '',
//                                   balance: 0.0,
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
//             ],
//           ),
//         ),
//       ),
//     );
//   }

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
//             controller: TextEditingController(text: _salesOrderNo),
//             readOnly: true,
//           ),
//         ),
//       ],
//     );
//   }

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
//       setState(() {});
//     });
//   }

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
//               _address = value;
//             },
//             controller: TextEditingController(text: _address),
//           ),
//         ),
//       ],
//     );
//   }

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

//   Widget buildTableRowAdd(
//     String itemName,
//     String quantity,
//     String itemRate,
//     String total,
//     VoidCallback onDelete,
//     VoidCallback onEdit,
//   ) {
//     return Column(
//       children: [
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
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Expanded(child: Text(quantity, textAlign: TextAlign.center)),
//             Expanded(child: Text(itemRate, textAlign: TextAlign.center)),
//             Expanded(child: Text(total, textAlign: TextAlign.center)),
//             const Expanded(child: SizedBox()),
//           ],
//         ),
//       ],
//     );
//   }

//   Widget buildSummaryRow(String label, dynamic value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 5.0),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
//           Text(value.toString()),
//         ],
//       ),
//     );
//   }
// }

import 'dart:convert';
import 'dart:core';
import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:sales_5/Screen/SalesOrderPages/SalesOrder.dart';
import 'package:sales_5/Screen/SalesOrderPages/SalesOrderItem.dart';
import 'package:sales_5/Screen/SalesOrderPages/SavedSalesOrderPage.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SalesOrderPage extends StatefulWidget {
  const SalesOrderPage({super.key});

  @override
  _SalesOrderPageState createState() => _SalesOrderPageState();
}

class _SalesOrderPageState extends State<SalesOrderPage> {
  List<Map<String, dynamic>> _customers = [];
  List<Map<String, dynamic>> _addedItems = [];
  String _salesOrderNo = '';
  String _name = '';
  String _address = '';
  String _savedLocation = '';
  String? _selectedCustomer;
  String _currentLocation = 'Getting location...';
  Position? _currentPosition;
  bool _isLoadingLocation = true;
  bool _locationSaved = false;
  bool _locationError = false;

  final TextEditingController _salesOrderNoController = TextEditingController();

  List<Map<String, dynamic>> _savedsalesOrder = [];
  Map<String, dynamic> _currentsalesOrder = {};
  int? _editingIndex;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _loadStoredCustomers();
    _getCurrentLocation(); // Automatically get location on page load

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      if (args != null && args['salesOrder'] != null) {
        _handleEditMode(args);
      } else {
        _getInitialsalesOrderNumber();
      }
    });
  }

  void _handleEditMode(Map<String, dynamic> args) {
    final salesOrder = args['salesOrder'] as Map<String, dynamic>;
    final int index = args['index'];

    setState(() {
      _currentsalesOrder = salesOrder;
      _editingIndex = index;
      _isEditing = true;
      _salesOrderNo = salesOrder['serial'] ?? '';
      _name = salesOrder['name'] ?? 'Unknown Customer';
      _address = salesOrder['address'] ?? 'No Address';
      _addedItems = List<Map<String, dynamic>>.from(
        salesOrder['addedItems'] ?? [],
      );
      _savedLocation = salesOrder['location'] ?? '';
      _currentLocation = salesOrder['location'] ?? 'Location not available';
      _locationSaved =
          salesOrder['location'] != null &&
          salesOrder['location'] != 'Location not available';
      _isLoadingLocation = false;
    });
  }

  @override
  void dispose() {
    _salesOrderNoController.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoadingLocation = true;
      _locationError = false;
      _currentLocation = 'Getting location...';
    });

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _currentLocation = 'Location services are disabled';
          _isLoadingLocation = false;
          _locationError = true;
        });
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _currentLocation = 'Location permissions are denied';
            _isLoadingLocation = false;
            _locationError = true;
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _currentLocation = 'Location permissions are permanently denied';
          _isLoadingLocation = false;
          _locationError = true;
        });
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _currentPosition = position;
        _currentLocation =
            'Lat: ${position.latitude.toStringAsFixed(6)}, Long: ${position.longitude.toStringAsFixed(6)}';
        _savedLocation = _currentLocation;
        _locationSaved = true;
        _isLoadingLocation = false;
        _locationError = false;
      });

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Location saved successfully'),
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      setState(() {
        _currentLocation = 'Error getting location: ${e.toString()}';
        _isLoadingLocation = false;
        _locationError = true;
      });
    }
  }

  Future<void> _openMap() async {
    if (_currentPosition == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No location available. Please check location first.'),
        ),
      );
      return;
    }

    final String googleMapsUrl =
        "https://www.google.com/maps/search/?api=1&query=${_currentPosition!.latitude},${_currentPosition!.longitude}";

    final String geoUrl =
        "geo:${_currentPosition!.latitude},${_currentPosition!.longitude}";

    try {
      if (await canLaunch(googleMapsUrl)) {
        await launch(googleMapsUrl);
      } else if (await canLaunch(geoUrl)) {
        await launch(geoUrl);
      } else {
        final String fallbackUrl =
            "https://www.google.com/maps?q=${_currentPosition!.latitude},${_currentPosition!.longitude}";
        if (await canLaunch(fallbackUrl)) {
          await launch(fallbackUrl);
        } else {
          throw 'No maps application available';
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to open maps: ${e.toString()}'),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  Future<void> _loadSavedSalesOrder() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? savedSalesOrders = prefs.getString('savedSalesOrders');
    setState(() {
      _savedsalesOrder = List<Map<String, dynamic>>.from(
        json.decode(savedSalesOrders ?? '[]'),
      );
    });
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

  Future<void> _saveInvoice() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    DateTime now = DateTime.now();
    String formattedDate = "${now.day}/${now.month}/${now.year}";
    String formattedTime = "${now.hour}:${now.minute}";

    // Calculate totals
    double grossTotal = calculateGrossTotal();
    double totalDiscount = calculateDiscountTotal();
    double netTotal = calculateItemTotal();

    Map<String, dynamic> newSalesOrder = {
      'serial': _salesOrderNo,
      'name': _name,
      'address': _address,
      'addedItems': _addedItems,
      'location': _savedLocation,
      'grossTotal': grossTotal,
      'totalDiscount': totalDiscount,
      'total': netTotal,
      'savedDate': formattedDate,
      'savedTime': formattedTime,
    };

    // Print sales order data to terminal
    developer.log('=== SALES ORDER SAVED ===', name: 'SalesOrder');
    developer.log('Sales Order No: $_salesOrderNo', name: 'SalesOrder');
    developer.log('Customer: $_name', name: 'SalesOrder');
    developer.log('Address: $_address', name: 'SalesOrder');
    developer.log('Location: $_savedLocation', name: 'SalesOrder');
    developer.log(
      'Date: $formattedDate Time: $formattedTime',
      name: 'SalesOrder',
    );
    developer.log(
      'Gross Total: Rs.${grossTotal.toStringAsFixed(2)}',
      name: 'SalesOrder',
    );
    developer.log(
      'Total Discount: Rs.${totalDiscount.toStringAsFixed(2)}',
      name: 'SalesOrder',
    );
    developer.log(
      'Net Total: Rs.${netTotal.toStringAsFixed(2)}',
      name: 'SalesOrder',
    );

    // Print items details with discount information
    developer.log('--- ITEMS ---', name: 'SalesOrder');
    for (var i = 0; i < _addedItems.length; i++) {
      var item = _addedItems[i];
      double quantity = (item['quantity'] ?? 0).toDouble();
      double itemRate = (item['itemRate'] ?? 0).toDouble();
      double discountPercentage = (item['itemDiscountPrect'] ?? 0).toDouble();
      double discountAmount = (item['totalDiscount'] ?? item['Discount'] ?? 0.0)
          .toDouble();
      double totalBeforeDiscount = quantity * itemRate;
      double netPrice = (item['totalPrice'] ?? 0.0).toDouble();

      developer.log('Item ${i + 1}: ${item['itemName']}', name: 'SalesOrder');
      developer.log('  Code: ${item['itemCode']}', name: 'SalesOrder');
      developer.log(
        '  Qty: ${quantity.toStringAsFixed(2)}',
        name: 'SalesOrder',
      );
      developer.log(
        '  Rate: Rs.${itemRate.toStringAsFixed(2)}',
        name: 'SalesOrder',
      );
      developer.log(
        '  Discount Percentage: ${discountPercentage.toStringAsFixed(2)}%',
        name: 'SalesOrder',
      );
      developer.log(
        '  Discount Amount: Rs.${discountAmount.toStringAsFixed(2)}',
        name: 'SalesOrder',
      );
      developer.log(
        '  Total Before Discount: Rs.${totalBeforeDiscount.toStringAsFixed(2)}',
        name: 'SalesOrder',
      );
      developer.log(
        '  Net Total: Rs.${netPrice.toStringAsFixed(2)}',
        name: 'SalesOrder',
      );
    }
    developer.log('=== END SALES ORDER ===', name: 'SalesOrder');

    String? savedSalesOrdersString = prefs.getString('savedSalesOrders');
    List<Map<String, dynamic>> savedSalesOrders = [];

    savedSalesOrders = List<Map<String, dynamic>>.from(
      json.decode(savedSalesOrdersString ?? '[]'),
    );

    if (_editingIndex != null) {
      savedSalesOrders[_editingIndex!] = newSalesOrder;
    } else {
      savedSalesOrders.add(newSalesOrder);
    }

    await prefs.setString('savedSalesOrders', json.encode(savedSalesOrders));

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Sales Order ${_editingIndex != null ? 'updated' : 'saved'} successfully!',
        ),
        duration: const Duration(seconds: 3),
      ),
    );

    if (_editingIndex != null) {
      setState(() {
        _editingIndex = null;
        _currentsalesOrder = {};
      });
    }
  }

  Future<void> _getInitialsalesOrderNumber() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? savedSalesOrdersString = prefs.getString('savedSalesOrders');
    List<Map<String, dynamic>> savedSalesOrders = [];

    savedSalesOrders = List<Map<String, dynamic>>.from(
      json.decode(savedSalesOrdersString ?? '[]'),
    );

    String? newSerialNumber;

    if (savedSalesOrders.isNotEmpty) {
      String lastSerial = savedSalesOrders.last['serial'];
      newSerialNumber = getNextSerialNumber(lastSerial);
    } else {
      newSerialNumber = await _getSerialNumberFromAPI({});
    }

    if (newSerialNumber != null) {
      setState(() {
        _salesOrderNo = newSerialNumber!;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to retrieve a new sales order number.'),
        ),
      );
    }
  }

  String getNextSerialNumber(String lastSerial) {
    final parts = lastSerial.split('/');
    final numberPart = int.parse(parts[1]);
    final newNumberPart = numberPart + 1;
    return '${parts[0]}/${newNumberPart.toString().padLeft(5, '0')}';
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
        Uri.parse('https://208.117.85.251/main_api/Api/joSerial'),
        headers: {'api-key': token2, 'Content-Type': 'application/json'},
        body: jsonEncode({'tokenX': token1}),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        if (responseData['result'] == 'success') {
          if (responseData['joSerial'] != null &&
              responseData['joSerial'] is List &&
              responseData['joSerial'].isNotEmpty) {
            return responseData['joSerial'][0]['joPrefix'];
          }
        }
      }
    } catch (error) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('An error occurred: $error')));
    }
    return null;
  }

  Future<void> _viewSavedsalesOrder() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SavedSalesOrderPage()),
    );

    if (result != null && result['salesOrder'] != null) {
      final salesOrder = result['salesOrder'] as Map<String, dynamic>;
      final int index = result['index'];

      setState(() {
        _currentsalesOrder = salesOrder;
        _editingIndex = index;
        _isEditing = true;
        _salesOrderNo = salesOrder['serial'] ?? '';
        _name = salesOrder['name'] ?? 'Unknown Customer';
        _address = salesOrder['address'] ?? 'No Address';
        _addedItems = List<Map<String, dynamic>>.from(
          salesOrder['addedItems'] ?? [],
        );
      });
    }
  }

  void _addItem(Map<String, dynamic> newItem) {
    double quantity = (newItem['quantity'] ?? 0).toDouble();
    double itemRate = (newItem['itemRate'] ?? 0).toDouble();
    double discountPercentage = (newItem['itemDiscountPrect'] ?? 0).toDouble();

    // Calculate discount amount and total price
    double totalBeforeDiscount = quantity * itemRate;
    double discountAmount = totalBeforeDiscount * (discountPercentage / 100);
    double totalPrice = totalBeforeDiscount - discountAmount;

    final convertedItem = {
      'itemCode': newItem['itemCode'] ?? '',
      'itemName': newItem['itemName'],
      'quantity': quantity,
      'itemRate': itemRate,
      'totalPrice': totalPrice,
      'Discount': discountAmount, // Store the calculated discount amount
      'itemDiscountPrect': discountPercentage,
      'totalDiscount': discountAmount, // Also store as totalDiscount
      'totalBeforeDiscount': totalBeforeDiscount, // Store for reference
    };

    setState(() {
      _addedItems.add(convertedItem);
    });
  }

  void _removeItem(int index) {
    setState(() {
      _addedItems.removeAt(index);
    });
  }

  void _editItem(int index) async {
    Map<String, dynamic> currentItem = Map.from(_addedItems[index]);

    if (!currentItem.containsKey('onHand')) {
      currentItem['onHand'] = 0;
    }

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => SalesItemDialog(
        initialData: {
          'itemName': currentItem['itemName'],
          'itemCode': currentItem['itemCode'] ?? '',
          'quantity': currentItem['quantity'],
          'itemRate': currentItem['itemRate'],
          'discount': currentItem['Discount'] ?? 0,
          'itemDiscountPrect': currentItem['itemDiscountPrect'] ?? 0,
          'totalPrice': currentItem['totalPrice'],
          'totalDiscount': currentItem['totalDiscount'] ?? 0,
          'onHand': currentItem['onHand'],
        },
      ),
    );

    if (result != null) {
      double quantity = (result['quantity'] ?? 0).toDouble();
      double itemRate = (result['itemRate'] ?? 0).toDouble();
      double discountPercentage = (result['itemDiscountPrect'] ?? 0).toDouble();

      // Recalculate discount amount and total price
      double totalBeforeDiscount = quantity * itemRate;
      double discountAmount = totalBeforeDiscount * (discountPercentage / 100);
      double totalPrice = totalBeforeDiscount - discountAmount;

      setState(() {
        _addedItems[index] = {
          'itemName': result['itemName'],
          'itemCode': result['itemCode'],
          'quantity': quantity,
          'itemRate': itemRate,
          'Discount': discountAmount,
          'itemDiscountPrect': discountPercentage,
          'totalPrice': totalPrice,
          'totalDiscount': discountAmount,
          'totalBeforeDiscount': totalBeforeDiscount,
          'onHand': result['onHand'] ?? currentItem['onHand'],
        };
      });
    }
  }

  double calculateItemTotal() {
    double total = 0.0;
    for (var item in _addedItems) {
      total += (item['totalPrice'] ?? 0.0).toDouble();
    }
    return total;
  }

  double calculateDiscountTotal() {
    double total = 0.0;
    for (var item in _addedItems) {
      // Sum up all discount amounts
      total += (item['totalDiscount'] ?? item['Discount'] ?? 0.0).toDouble();
    }
    return total;
  }

  double calculateGrossTotal() {
    double total = 0.0;
    for (var item in _addedItems) {
      double quantity = (item['quantity'] ?? 0).toDouble();
      double itemRate = (item['itemRate'] ?? 0).toDouble();
      total += quantity * itemRate;
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sales Order', style: TextStyle(color: Colors.white)),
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
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          // Loading spinner or location icon on the right side
          if (_isLoadingLocation)
            const Padding(
              padding: EdgeInsets.only(right: 16.0),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            )
          else if (_locationSaved)
            IconButton(
              icon: const Icon(Icons.location_on, color: Colors.green),
              onPressed: _openMap,
              tooltip: 'View on Map',
            )
          else if (_locationError)
            IconButton(
              icon: const Icon(Icons.location_off, color: Colors.orange),
              onPressed: _getCurrentLocation,
              tooltip: 'Retry Location',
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

              Row(
                children: [
                  const Text('SO No:  ', style: TextStyle(fontSize: 16)),
                  Text(
                    _salesOrderNo,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              buildCustomerField(),

              // const SizedBox(height: 20),

              // // Location status display
              // Container(
              //   padding: const EdgeInsets.all(12),
              //   decoration: BoxDecoration(
              //     color: _isLoadingLocation
              //         ? Colors.blue[50]
              //         : _locationError
              //         ? Colors.orange[50]
              //         : Colors.green[50],
              //     borderRadius: BorderRadius.circular(8),
              //     border: Border.all(
              //       color: _isLoadingLocation
              //           ? Colors.blue[200]!
              //           : _locationError
              //           ? Colors.orange[200]!
              //           : Colors.green[200]!,
              //     ),
              //   ),
              //   child: Row(
              //     children: [
              //       Icon(
              //         _isLoadingLocation
              //             ? Icons.location_searching
              //             : _locationError
              //             ? Icons.location_off
              //             : Icons.location_on,
              //         color: _isLoadingLocation
              //             ? Colors.blue
              //             : _locationError
              //             ? Colors.orange
              //             : Colors.green,
              //       ),
              //       const SizedBox(width: 10),
              //       Expanded(
              //         child: Text(
              //           _currentLocation,
              //           style: TextStyle(
              //             color: _isLoadingLocation
              //                 ? Colors.blue[800]
              //                 : _locationError
              //                 ? Colors.orange[800]
              //                 : Colors.green[800],
              //           ),
              //         ),
              //       ),
              //     ],
              //   ),
              // ),
              const SizedBox(height: 20),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.lightGreen,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: () async {
                  final result = await showDialog<Map<String, dynamic>>(
                    context: context,
                    builder: (context) => const SalesItemDialog(),
                  );

                  if (result != null) {
                    _addItem(result);
                  }
                },
                child: const Text('Add Item'),
              ),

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
                            () => _removeItem(index),
                            () => _editItem(index),
                          );
                        }),
                        const Divider(),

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

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _name.isEmpty
                      ? Colors.grey
                      : const Color.fromARGB(255, 230, 147, 147),
                  padding: const EdgeInsets.symmetric(vertical: 16),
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
                        // Save the invoice first (this will log to terminal)
                        await _saveInvoice();

                        // Calculate totals for navigation
                        double grossTotal = calculateGrossTotal();
                        double totalDiscount = calculateDiscountTotal();
                        double netTotal = calculateItemTotal();

                        // Then navigate to the print page
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SalesOrder(
                              addedItems: _addedItems,
                              name: _name,
                              address: _address,
                              returnedItems: const [],
                              freeIssue: const [],
                              cash: 0.0,
                              cheque: 0.0,
                              totalPrice:
                                  grossTotal, // Gross total before discount
                              totalReturn: 0.0,
                              totalDiscount:
                                  totalDiscount, // Total discount amount
                              total: netTotal, // Net total after discount
                              route: _salesOrderNo,
                              chequeNo: '',
                              chequeDate: '',
                              chequeBank: '',
                              chequeBranch: '',
                              balance: 0.0,
                              location: _savedLocation,
                            ),
                          ),
                        );
                      },
                child: const Text('Save & Print'),
              ),
            ],
          ),
        ),
      ),
    );
  }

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

  Widget buildTableRowAdd(
    String itemName,
    String quantity,
    String itemRate,
    String total,
    VoidCallback onDelete,
    VoidCallback onEdit,
  ) {
    return Column(
      children: [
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
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(child: Text(quantity, textAlign: TextAlign.center)),
            Expanded(child: Text(itemRate, textAlign: TextAlign.center)),
            Expanded(child: Text(total, textAlign: TextAlign.center)),
            const Expanded(child: SizedBox()),
          ],
        ),
      ],
    );
  }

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
      setState(() {});
    });
  }
}
