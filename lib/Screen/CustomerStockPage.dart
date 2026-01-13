// import 'dart:convert';

// import 'package:flutter/material.dart';
// import 'package:flutter_secure_storage/flutter_secure_storage.dart';
// import 'package:http/http.dart' as http;

// class CustomerStockPage extends StatefulWidget {
//   const CustomerStockPage({super.key});

//   @override
//   _CustomerStockPageState createState() => _CustomerStockPageState();
// }

// class _CustomerStockPageState extends State<CustomerStockPage> {
//   final _formKey = GlobalKey<FormState>();
//   final TextEditingController _marketingOfficerController =
//       TextEditingController();
//   final TextEditingController _marketingFeedbackController =
//       TextEditingController();
//   final TextEditingController _customerFeedbackController =
//       TextEditingController();
//   final TextEditingController _searchController = TextEditingController();

//   bool _isLoading = false;
//   List<dynamic> _allCustomers = [];
//   List<dynamic> _filteredCustomers = [];
//   String? _selectedCustomerName;
//   String? _selectedCustomerCode;
//   String? _username;
//   List<dynamic> _customerStockItems = [];
//   bool _isLoadingStock = false;
//   Map<String, dynamic> _updatedQuantities = {}; // To track updated quantities

//   @override
//   void initState() {
//     super.initState();
//     _loadUsername();
//   }

//   Future<void> _loadUsername() async {
//     const storage = FlutterSecureStorage();
//     final username = await storage.read(key: 'username');
//     if (username != null) {
//       setState(() {
//         _username = username;
//         _marketingOfficerController.text = username;
//       });
//     }
//   }

//   @override
//   void dispose() {
//     _marketingOfficerController.dispose();
//     _marketingFeedbackController.dispose();
//     _customerFeedbackController.dispose();
//     _searchController.dispose();
//     super.dispose();
//   }

//   Future<void> _fetchCustomers() async {
//     const storage = FlutterSecureStorage();
//     final token1 = await storage.read(key: 'token1');
//     final token2 = await storage.read(key: 'token2');

//     if (token1 == null || token2 == null) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Tokens not found')),
//         );
//       }
//       return;
//     }

//     setState(() {
//       _isLoading = true;
//       _allCustomers = [];
//       _filteredCustomers = [];
//     });

//     try {
//       final response = await http.post(
//         Uri.parse(
//             'https://www.cloudaccountz.com/main_api/Api/get_customersAll'),
//         headers: {
//           'Content-Type': 'application/json',
//           'api-key': token2,
//         },
//         body: jsonEncode({
//           "tokenX": token1,
//         }),
//       );

//       if (response.statusCode == 200) {
//         String cleanedResponse = response.body;
//         if (cleanedResponse.contains('{')) {
//           cleanedResponse =
//               cleanedResponse.substring(cleanedResponse.indexOf('{'));
//         }

//         final responseData = json.decode(cleanedResponse);

//         if (responseData['result'] == 'success') {
//           final customerList = responseData['customerlist'] ?? [];
//           setState(() {
//             _allCustomers = customerList;
//             _filteredCustomers = List.from(customerList);
//           });
//         } else {
//           if (mounted) {
//             ScaffoldMessenger.of(context).showSnackBar(
//               SnackBar(
//                   content: Text(
//                       'Failed to fetch customers: ${responseData['message'] ?? 'Unknown error'}')),
//             );
//           }
//         }
//       } else {
//         if (mounted) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(
//                 content:
//                     Text('Failed to fetch customers: ${response.statusCode}')),
//           );
//         }
//       }
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Error: ${e.toString()}')),
//         );
//       }
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//         });
//       }
//     }
//   }

//   void _filterCustomers(String query) {
//     if (query.isEmpty) {
//       setState(() {
//         _filteredCustomers = List.from(_allCustomers);
//       });
//       return;
//     }

//     final lowerCaseQuery = query.toLowerCase();
//     setState(() {
//       _filteredCustomers = _allCustomers.where((customer) {
//         final name = customer['cusname']?.toString().toLowerCase() ?? '';
//         final code = customer['cuscode']?.toString().toLowerCase() ?? '';
//         return name.contains(lowerCaseQuery) || code.contains(lowerCaseQuery);
//       }).toList();
//     });
//   }

//   Future<void> _showCustomerSelectionDialog() async {
//     _searchController.clear();
//     await _fetchCustomers();

//     if (!mounted) return;

//     await showDialog(
//       context: context,
//       builder: (context) {
//         return StatefulBuilder(
//           builder: (context, setState) {
//             return Dialog(
//               insetPadding: const EdgeInsets.all(16),
//               child: Container(
//                 padding: const EdgeInsets.all(16),
//                 constraints: BoxConstraints(
//                   maxHeight: MediaQuery.of(context).size.height * 0.8,
//                 ),
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     const Text(
//                       'Select Customer',
//                       style:
//                           TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                     ),
//                     const SizedBox(height: 16),

//                     // Improved Search Bar
//                     TextField(
//                       controller: _searchController,
//                       decoration: InputDecoration(
//                         hintText: 'Search by name or code',
//                         prefixIcon: const Icon(Icons.search),
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                         contentPadding: const EdgeInsets.symmetric(
//                             vertical: 12, horizontal: 16),
//                       ),
//                       onChanged: (value) {
//                         setState(() {
//                           _filterCustomers(value);
//                         });
//                       },
//                     ),
//                     const SizedBox(height: 16),

//                     Expanded(
//                       child: _isLoading
//                           ? const Center(child: CircularProgressIndicator())
//                           : _filteredCustomers.isEmpty
//                               ? const Center(child: Text('No customers found'))
//                               : ListView.builder(
//                                   shrinkWrap: true,
//                                   itemCount: _filteredCustomers.length,
//                                   itemBuilder: (context, index) {
//                                     final customer = _filteredCustomers[index];
//                                     return ListTile(
//                                       contentPadding:
//                                           const EdgeInsets.symmetric(
//                                               horizontal: 16, vertical: 8),
//                                       title: Text(
//                                         customer['cusname']?.toString() ??
//                                             'No Name',
//                                         style: const TextStyle(
//                                           fontSize: 16,
//                                         ),
//                                       ),
//                                       subtitle: Text(
//                                         'Code: ${customer['cuscode']?.toString() ?? 'No Code'}',
//                                         style: const TextStyle(
//                                           fontSize: 14,
//                                           color: Colors.grey,
//                                         ),
//                                       ),
//                                       onTap: () {
//                                         Navigator.pop(context);
//                                         if (mounted) {
//                                           setState(() {
//                                             _selectedCustomerName =
//                                                 customer['cusname']?.toString();
//                                             _selectedCustomerCode =
//                                                 customer['cuscode']?.toString();
//                                           });
//                                           if (_selectedCustomerName != null) {
//                                             _fetchCustomerStock(
//                                                 _selectedCustomerName!);
//                                           }
//                                         }
//                                       },
//                                     );
//                                   },
//                                 ),
//                     ),
//                     const SizedBox(height: 16),
//                     SizedBox(
//                       width: double.infinity,
//                       child: TextButton(
//                         onPressed: () => Navigator.pop(context),
//                         child: const Text('Close'),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             );
//           },
//         );
//       },
//     );
//   }

//   Future<void> _saveStock() async {
//     if (!_formKey.currentState!.validate()) return;

//     const storage = FlutterSecureStorage();
//     final token1 = await storage.read(key: 'token1');
//     final token2 = await storage.read(key: 'token2');
//     final username = await storage.read(key: 'username');

//     if (token1 == null || token2 == null || username == null) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Authentication required')),
//         );
//       }
//       return;
//     }

//     if (_selectedCustomerName == null || _selectedCustomerCode == null) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Please select a customer')),
//         );
//       }
//       return;
//     }

//     // Prepare item data
//     List<Map<String, dynamic>> itemData = [];

//     for (var item in _customerStockItems) {
//       final itemId = item['id']?.toString() ?? '';
//       if (_updatedQuantities.containsKey(itemId)) {
//         final update = _updatedQuantities[itemId];
//         itemData.add({
//           "itemCode": item['itemCode']?.toString() ?? '',
//           "itemName": item['itemName']?.toString() ?? '',
//           "oldQty": update['oldQty'].toStringAsFixed(2),
//           "newQty": update['newQty'].toStringAsFixed(2),
//           "invQty": update['difference'].abs().toStringAsFixed(2),
//         });
//       }
//     }

//     if (itemData.isEmpty) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('No stock items were updated')),
//         );
//       }
//       return;
//     }

//     final requestData = {
//       "tokenX": token1,
//       "stockdate": [
//         {
//           "cusname": _selectedCustomerName,
//           "date": DateTime.now().toString().split(' ')[0],
//           "memoRep": _marketingFeedbackController.text,
//           "memoCus": _customerFeedbackController.text,
//           "itemData": itemData,
//         }
//       ]
//     };

//     // Print request data to terminal before sending
//     debugPrint('Sending request data: ${jsonEncode(requestData)}');

//     setState(() {
//       _isLoading = true;
//     });

//     try {
//       final response = await http
//           .post(
//             Uri.parse(
//                 'https://www.cloudaccountz.com/main_api/Api/save_customerNewStock'),
//             headers: {
//               'Content-Type': 'application/json',
//               'api-key': token2,
//             },
//             body: jsonEncode(requestData),
//           )
//           .timeout(const Duration(seconds: 30));

//       if (!mounted) return;

//       // Print raw response to terminal
//       debugPrint('Raw API response: ${response.body}');

//       String cleanedResponse = response.body;
//       if (cleanedResponse.contains('{')) {
//         cleanedResponse =
//             cleanedResponse.substring(cleanedResponse.indexOf('{'));
//       }

//       final responseData = json.decode(cleanedResponse);

//       // Print parsed response to terminal
//       debugPrint('Parsed API Response: $responseData');

//       if (responseData['result'] == 'success') {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Stock data saved successfully')),
//         );
//         _clearForm();
//         setState(() {
//           _updatedQuantities = {};
//           _customerStockItems = [];
//         });
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//               content: Text(
//                   'Failed to save: ${responseData['message'] ?? 'Unknown error'}')),
//         );
//       }
//     } catch (e) {
//       debugPrint('Error during API call: $e');
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Error: ${e.toString()}')),
//         );
//       }
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//         });
//       }
//     }
//   }

// // Updated method to fetch customer stock
//   Future<void> _fetchCustomerStock(String customerName) async {
//     const storage = FlutterSecureStorage();
//     final token1 = await storage.read(key: 'token1');
//     final token2 = await storage.read(key: 'token2');

//     if (token1 == null || token2 == null) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Authentication required')),
//         );
//       }
//       return;
//     }

//     setState(() {
//       _isLoadingStock = true;
//       _customerStockItems = [];
//     });

//     try {
//       final response = await http.post(
//         Uri.parse(
//             'https://www.cloudaccountz.com/main_api/Api/customersAllStock'),
//         headers: {
//           'Content-Type': 'application/json',
//           'api-key': token2, // Add the api-key header
//         },
//         body: jsonEncode({
//           "tokenX": token1,
//           "cusName": customerName,
//         }),
//       );

//       if (response.statusCode == 200) {
//         // Clean the response if needed
//         String responseBody = response.body;
//         if (responseBody.contains('{')) {
//           responseBody = responseBody.substring(responseBody.indexOf('{'));
//         }

//         final responseData = json.decode(responseBody);

//         if (responseData['result'] == 'success') {
//           setState(() {
//             _customerStockItems = responseData['customerlist'] ?? [];
//           });
//         } else {
//           if (mounted) {
//             ScaffoldMessenger.of(context).showSnackBar(
//               SnackBar(
//                   content: Text(
//                       'Failed to fetch stock: ${responseData['message'] ?? 'Unknown error'}')),
//             );
//           }
//         }
//       } else {
//         if (mounted) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(
//                 content: Text('Failed to fetch stock: ${response.statusCode}')),
//           );
//         }
//       }
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Error: ${e.toString()}')),
//         );
//       }
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isLoadingStock = false;
//         });
//       }
//     }
//   }

//   void _clearForm() {
//     _marketingFeedbackController.clear();
//     _customerFeedbackController.clear();
//     if (mounted) {
//       setState(() {
//         _selectedCustomerName = null;
//         _selectedCustomerCode = null;
//         _marketingOfficerController.text = _username ?? '';
//       });
//     }
//   }

//   Future<bool> _showItemDetailsDialog(Map<String, dynamic> item) async {
//     final oldQuantity = double.tryParse(item['qty']?.toString() ?? '0') ?? 0;
//     final itemId = item['id']?.toString() ?? '';
//     final existingUpdate = _updatedQuantities[itemId];

//     // Initialize with empty string if no existing update, otherwise use the new quantity
//     final TextEditingController quantityController = TextEditingController(
//         text: existingUpdate != null
//             ? existingUpdate['newQty'].toStringAsFixed(4)
//             : '');

//     bool changesMade = false;

//     await showDialog(
//       context: context,
//       builder: (context) {
//         return StatefulBuilder(
//           builder: (context, setState) {
//             // Calculate new quantity (0 if empty, parsed value otherwise)
//             final newQuantity = quantityController.text.isEmpty
//                 ? 0.0
//                 : double.tryParse(quantityController.text) ?? 0.0;

//             // Calculate difference (old - new)
//             final difference = oldQuantity - newQuantity;

//             return AlertDialog(
//               title: Text(item['itemName']?.toString() ?? 'Item Details'),
//               content: SingleChildScrollView(
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     if (item['perDescription']?.toString().isNotEmpty ?? false)
//                       Text('Description: ${item['perDescription']}'),
//                     const SizedBox(height: 16),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               'Current: ${oldQuantity.toStringAsFixed(4)}',
//                               style: const TextStyle(fontSize: 12),
//                             ),
//                             if (quantityController.text.isNotEmpty)
//                               Text(
//                                 'New: ${newQuantity.toStringAsFixed(4)}',
//                                 style: const TextStyle(
//                                   fontSize: 12,
//                                   color: Colors.blue,
//                                 ),
//                               ),
//                           ],
//                         ),
//                         if (quantityController.text.isNotEmpty)
//                           Container(
//                             padding: const EdgeInsets.symmetric(
//                                 horizontal: 12, vertical: 6),
//                             decoration: BoxDecoration(
//                               color: difference > 0
//                                   ? Colors.green.withOpacity(0.1)
//                                   : difference < 0
//                                       ? Colors.red.withOpacity(0.1)
//                                       : Colors.grey.withOpacity(0.1),
//                               borderRadius: BorderRadius.circular(16),
//                             ),
//                             child: Text(
//                               '${difference >= 0 ? '+' : ''}${difference.toStringAsFixed(4)}',
//                               style: TextStyle(
//                                 color: difference > 0
//                                     ? Colors.green
//                                     : difference < 0
//                                         ? Colors.red
//                                         : Colors.grey,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                           ),
//                       ],
//                     ),
//                     const SizedBox(height: 16),
//                     TextFormField(
//                       controller: quantityController,
//                       decoration: InputDecoration(
//                         labelText: 'Quantity',
//                         border: const OutlineInputBorder(),
//                         suffixText: 'units',
//                         suffixStyle:
//                             TextStyle(color: Theme.of(context).primaryColor),
//                       ),
//                       keyboardType:
//                           const TextInputType.numberWithOptions(decimal: true),
//                       onChanged: (value) {
//                         setState(() {});
//                       },
//                     ),
//                   ],
//                 ),
//               ),
//               actions: [
//                 TextButton(
//                   onPressed: () {
//                     Navigator.pop(context);
//                   },
//                   child: const Text('Cancel'),
//                 ),
//                 ElevatedButton(
//                   onPressed: () {
//                     final newQuantity = quantityController.text.isEmpty
//                         ? oldQuantity
//                         : double.tryParse(quantityController.text) ??
//                             oldQuantity;

//                     if (newQuantity != oldQuantity) {
//                       changesMade = true;
//                       if (mounted) {
//                         setState(() {
//                           _updatedQuantities[itemId] = {
//                             'oldQty': oldQuantity,
//                             'newQty': newQuantity,
//                             'difference': oldQuantity -
//                                 newQuantity, // Correct difference calculation
//                             'itemName': item['itemName'],
//                             'description': item['perDescription'],
//                           };
//                         });
//                       }
//                       Navigator.pop(context);
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         const SnackBar(
//                           content: Text('Quantity updated'),
//                           duration: Duration(seconds: 1),
//                         ),
//                       );
//                     } else {
//                       Navigator.pop(context);
//                     }
//                   },
//                   child: const Text('Save Changes'),
//                 ),
//               ],
//             );
//           },
//         );
//       },
//     );

//     return changesMade;
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title:
//             const Text('Customer Stock', style: TextStyle(color: Colors.white)),
//         flexibleSpace: Container(
//           decoration: const BoxDecoration(
//             gradient: LinearGradient(
//               colors: [Color(0xFF2a9d8f), Color(0xFF0077b6)],
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//             ),
//           ),
//         ),
//         elevation: 5,
//       ),
//       body: SingleChildScrollView(
//         child: Padding(
//           padding: const EdgeInsets.all(20.0),
//           child: Form(
//             key: _formKey,
//             child: Column(
//               children: [
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text(
//                       'Customer',
//                       style: TextStyle(
//                         fontWeight: FontWeight.bold,
//                         fontSize: 16,
//                       ),
//                     ),
//                     const SizedBox(height: 8),
//                     InkWell(
//                       onTap: _showCustomerSelectionDialog,
//                       child: Container(
//                         padding: const EdgeInsets.all(12),
//                         decoration: BoxDecoration(
//                           border: Border.all(
//                               color: const Color.fromARGB(255, 0, 0, 0)),
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                         child: Row(
//                           children: [
//                             Expanded(
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   if (_selectedCustomerName != null)
//                                     Column(
//                                       crossAxisAlignment:
//                                           CrossAxisAlignment.start,
//                                       children: [
//                                         Text(
//                                           _selectedCustomerName!,
//                                           style: const TextStyle(
//                                             fontSize: 16,
//                                             color: Colors.black,
//                                           ),
//                                         ),
//                                         const SizedBox(height: 4),
//                                         Text(
//                                           'Code: $_selectedCustomerCode',
//                                           style: const TextStyle(
//                                             fontSize: 12,
//                                             color: Colors.grey,
//                                           ),
//                                         ),
//                                       ],
//                                     )
//                                   else
//                                     Text(
//                                       'Select customer',
//                                       style: TextStyle(
//                                         fontSize: 16,
//                                         color: Colors.grey[600],
//                                       ),
//                                     ),
//                                 ],
//                               ),
//                             ),
//                             const Icon(Icons.arrow_drop_down),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 16),
//                 TextFormField(
//                   controller: _marketingOfficerController,
//                   decoration: const InputDecoration(
//                     border: OutlineInputBorder(),
//                     labelText: 'Marketing Officer',
//                   ),
//                   readOnly: true,
//                   validator: (value) => value == null || value.isEmpty
//                       ? 'Please enter Marketing Officer'
//                       : null,
//                 ),
//                 const SizedBox(height: 16),
//                 TextFormField(
//                   controller: _marketingFeedbackController,
//                   decoration: const InputDecoration(
//                     border: OutlineInputBorder(),
//                     labelText: 'Marketing Officer Feedback',
//                   ),
//                   maxLines: 2,
//                   validator: (value) => value == null || value.isEmpty
//                       ? 'Please enter Feedback'
//                       : null,
//                 ),
//                 const SizedBox(height: 16),
//                 TextFormField(
//                   controller: _customerFeedbackController,
//                   decoration: const InputDecoration(
//                     border: OutlineInputBorder(),
//                     labelText: 'Customer Feedback',
//                   ),
//                   maxLines: 2,
//                 ),

//                 // In the build method, update the stock item display part:
//                 if (_selectedCustomerName != null) ...[
//                   const SizedBox(height: 24),
//                   const Text(
//                     'Customer Stock Items',
//                     style: TextStyle(
//                       fontWeight: FontWeight.bold,
//                       fontSize: 16,
//                     ),
//                   ),
//                   const SizedBox(height: 8),
//                   _isLoadingStock
//                       ? const Center(child: CircularProgressIndicator())
//                       : _customerStockItems.isEmpty
//                           ? const Text('No stock items found')
//                           : Column(
//                               children: _customerStockItems.map((item) {
//                                 final itemId = item['id']?.toString() ?? '';
//                                 final updatedQty = _updatedQuantities[itemId];
//                                 final oldQty = double.tryParse(
//                                         item['qty']?.toString() ?? '0') ??
//                                     0;
//                                 final displayQty = updatedQty != null
//                                     ? updatedQty['newQty']
//                                     : oldQty;
//                                 final difference = updatedQty != null
//                                     ? updatedQty['difference']
//                                     : 0;

//                                 return InkWell(
//                                   onTap: () async {
//                                     bool changesMade =
//                                         await _showItemDetailsDialog(item);
//                                     if (changesMade &&
//                                         _selectedCustomerName != null) {
//                                       // Refresh the stock data if changes were made
//                                       _fetchCustomerStock(
//                                           _selectedCustomerName!);
//                                     }
//                                   },
//                                   child: Card(
//                                     margin:
//                                         const EdgeInsets.symmetric(vertical: 4),
//                                     child: Padding(
//                                       padding: const EdgeInsets.all(12),
//                                       child: Row(
//                                         children: [
//                                           Expanded(
//                                             child: Column(
//                                               crossAxisAlignment:
//                                                   CrossAxisAlignment.start,
//                                               children: [
//                                                 Text(
//                                                   item['itemName']
//                                                           ?.toString() ??
//                                                       'No Item',
//                                                   style: const TextStyle(
//                                                     fontWeight: FontWeight.bold,
//                                                     fontSize: 14,
//                                                   ),
//                                                 ),
//                                                 const SizedBox(height: 8),
//                                                 Row(
//                                                   mainAxisAlignment:
//                                                       MainAxisAlignment
//                                                           .spaceBetween,
//                                                   children: [
//                                                     Column(
//                                                       crossAxisAlignment:
//                                                           CrossAxisAlignment
//                                                               .start,
//                                                       children: [
//                                                         Text(
//                                                           'Old Qty: ${oldQty.toStringAsFixed(4)}',
//                                                           style: TextStyle(
//                                                             fontSize: 12,
//                                                             color: Colors
//                                                                 .grey[600],
//                                                           ),
//                                                         ),
//                                                         if (updatedQty !=
//                                                             null) ...[
//                                                           const SizedBox(
//                                                               height: 4),
//                                                           Text(
//                                                             'New Qty: ${updatedQty['newQty'].toStringAsFixed(4)}',
//                                                             style:
//                                                                 const TextStyle(
//                                                               fontSize: 12,
//                                                               color:
//                                                                   Colors.blue,
//                                                               fontWeight:
//                                                                   FontWeight
//                                                                       .bold,
//                                                             ),
//                                                           ),
//                                                         ],
//                                                       ],
//                                                     ),
//                                                     if (updatedQty != null)
//                                                       Container(
//                                                         padding:
//                                                             const EdgeInsets
//                                                                 .symmetric(
//                                                                 horizontal: 8,
//                                                                 vertical: 4),
//                                                         decoration:
//                                                             BoxDecoration(
//                                                           color: difference > 0
//                                                               ? Colors.green
//                                                                   .withOpacity(
//                                                                       0.2)
//                                                               : Colors.red
//                                                                   .withOpacity(
//                                                                       0.2),
//                                                           borderRadius:
//                                                               BorderRadius
//                                                                   .circular(12),
//                                                         ),
//                                                         child: Text(
//                                                           '${difference > 0 ? '+' : ''}${difference.toStringAsFixed(4)}',
//                                                           style: TextStyle(
//                                                             color: difference >
//                                                                     0
//                                                                 ? Colors.green
//                                                                 : Colors.red,
//                                                             fontWeight:
//                                                                 FontWeight.bold,
//                                                           ),
//                                                         ),
//                                                       ),
//                                                   ],
//                                                 ),
//                                                 if (item['perDescription']
//                                                         ?.toString()
//                                                         .isNotEmpty ??
//                                                     false) ...[
//                                                   const SizedBox(height: 8),
//                                                   Text(
//                                                     item['perDescription']
//                                                             ?.toString() ??
//                                                         '',
//                                                     style: const TextStyle(
//                                                       fontSize: 12,
//                                                       color: Colors.grey,
//                                                     ),
//                                                   ),
//                                                 ],
//                                               ],
//                                             ),
//                                           ),
//                                           Icon(
//                                             Icons.check_box,
//                                             color: _updatedQuantities
//                                                     .containsKey(itemId)
//                                                 ? Colors.green
//                                                 : const Color.fromARGB(
//                                                     255, 0, 0, 0),
//                                             size: 20,
//                                           ),
//                                         ],
//                                       ),
//                                     ),
//                                   ),
//                                 );
//                               }).toList(),
//                             ),
//                 ],

//                 const SizedBox(height: 24),
//                 ElevatedButton(
//                     onPressed: _saveStock,
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: const Color.fromARGB(255, 180, 241, 111),
//                       padding: const EdgeInsets.symmetric(
//                           vertical: 16, horizontal: 32),
//                     ),
//                     child: const Text('Save stock')),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }




// // import 'dart:convert';

// // import 'package:flutter/material.dart';
// // import 'package:flutter_secure_storage/flutter_secure_storage.dart';
// // import 'package:http/http.dart' as http;

// // class CustomerStockPage extends StatefulWidget {
// //   const CustomerStockPage({super.key});

// //   @override
// //   State<CustomerStockPage> createState() => _CustomerStockPageState();
// // }

// // class _CustomerStockPageState extends State<CustomerStockPage> {
// //   final _formKey = GlobalKey<FormState>();
// //   final TextEditingController _marketingOfficerController = TextEditingController();
// //   final TextEditingController _marketingFeedbackController = TextEditingController();
// //   final TextEditingController _customerFeedbackController = TextEditingController();
// //   final TextEditingController _searchController = TextEditingController();

// //   bool _isLoading = false;
// //   List<dynamic> _allCustomers = [];
// //   List<dynamic> _filteredCustomers = [];
// //   String? _selectedCustomerName;
// //   String? _selectedCustomerCode;
// //   String? _username;
// //   List<dynamic> _customerStockItems = [];
// //   bool _isLoadingStock = false;
// //   Map<String, dynamic> _updatedQuantities = {}; // To track updated quantities

// //   @override
// //   void initState() {
// //     super.initState();
// //     _loadUsername();
// //   }

// //   Future<void> _loadUsername() async {
// //     final storage = const FlutterSecureStorage();
// //     final username = await storage.read(key: 'username');
// //     if (username != null) {
// //       setState(() {
// //         _username = username;
// //         _marketingOfficerController.text = username;
// //       });
// //     }
// //   }

// //   @override
// //   void dispose() {
// //     _marketingOfficerController.dispose();
// //     _marketingFeedbackController.dispose();
// //     _customerFeedbackController.dispose();
// //     _searchController.dispose();
// //     super.dispose();
// //   }

// //   Future<void> _fetchCustomers() async {
// //     final storage = const FlutterSecureStorage();
// //     final token1 = await storage.read(key: 'token1');
// //     final token2 = await storage.read(key: 'token2');

// //     if (token1 == null || token2 == null) {
// //       if (mounted) {
// //         ScaffoldMessenger.of(context).showSnackBar(
// //           const SnackBar(content: Text('Tokens not found')),
// //         );
// //       }
// //       return;
// //     }

// //     setState(() {
// //       _isLoading = true;
// //       _allCustomers = [];
// //       _filteredCustomers = [];
// //     });

// //     try {
// //       final response = await http.post(
// //         Uri.parse('https://www.cloudaccountz.com/main_api/Api/get_customersAll'),
// //         headers: {
// //           'Content-Type': 'application/json',
// //           'api-key': token2,
// //         },
// //         body: jsonEncode({
// //           "tokenX": token1,
// //         }),
// //       );

// //       if (response.statusCode == 200) {
// //         String cleanedResponse = response.body;
// //         if (cleanedResponse.contains('{')) {
// //           cleanedResponse = cleanedResponse.substring(cleanedResponse.indexOf('{'));
// //         }

// //         final responseData = json.decode(cleanedResponse);
        
// //         if (responseData['result'] == 'success') {
// //           final customerList = responseData['customerlist'] ?? [];
// //           setState(() {
// //             _allCustomers = customerList;
// //             _filteredCustomers = List.from(customerList);
// //           });
// //         } else {
// //           if (mounted) {
// //             ScaffoldMessenger.of(context).showSnackBar(
// //               SnackBar(content: Text('Failed to fetch customers: ${responseData['message'] ?? 'Unknown error'}')),
// //             );
// //           }
// //         }
// //       } else {
// //         if (mounted) {
// //           ScaffoldMessenger.of(context).showSnackBar(
// //             SnackBar(content: Text('Failed to fetch customers: ${response.statusCode}')),
// //           );
// //         }
// //       }
// //     } catch (e) {
// //       if (mounted) {
// //         ScaffoldMessenger.of(context).showSnackBar(
// //           SnackBar(content: Text('Error: ${e.toString()}')),
// //         );
// //       }
// //     } finally {
// //       if (mounted) {
// //         setState(() {
// //           _isLoading = false;
// //         });
// //       }
// //     }
// //   }

// //   void _filterCustomers(String query) {
// //     if (query.isEmpty) {
// //       setState(() {
// //         _filteredCustomers = List.from(_allCustomers);
// //       });
// //       return;
// //     }

// //     final lowerCaseQuery = query.toLowerCase();
// //     setState(() {
// //       _filteredCustomers = _allCustomers.where((customer) {
// //         final name = customer['cusname']?.toString().toLowerCase() ?? '';
// //         final code = customer['cuscode']?.toString().toLowerCase() ?? '';
// //         return name.contains(lowerCaseQuery) || 
// //                code.contains(lowerCaseQuery);
// //       }).toList();
// //     });
// //   }

// //   Future<void> _showCustomerSelectionDialog() async {
// //     _searchController.clear();
// //     await _fetchCustomers();

// //     if (!mounted) return;

// //     await showDialog(
// //       context: context,
// //       builder: (context) {
// //         return StatefulBuilder(
// //           builder: (context, setState) {
// //             return Dialog(
// //               insetPadding: const EdgeInsets.all(16),
// //               child: Container(
// //                 padding: const EdgeInsets.all(16),
// //                 constraints: BoxConstraints(
// //                   maxHeight: MediaQuery.of(context).size.height * 0.8,
// //                 ),
// //                 child: Column(
// //                   mainAxisSize: MainAxisSize.min,
// //                   children: [
// //                     const Text(
// //                       'Select Customer',
// //                       style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
// //                     ),
// //                     const SizedBox(height: 16),
                    
// //                     // Improved Search Bar
// //                     TextField(
// //                       controller: _searchController,
// //                       decoration: InputDecoration(
// //                         hintText: 'Search by name or code',
// //                         prefixIcon: const Icon(Icons.search),
// //                         border: OutlineInputBorder(
// //                           borderRadius: BorderRadius.circular(8),
// //                         ),
// //                         contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
// //                       ),
// //                       onChanged: (value) {
// //                         setState(() {
// //                           _filterCustomers(value);
// //                         });
// //                       },
// //                     ),
// //                     const SizedBox(height: 16),
                    
// //                     Expanded(
// //   child: _isLoading
// //       ? const Center(child: CircularProgressIndicator())
// //       : _filteredCustomers.isEmpty
// //           ? const Center(child: Text('No customers found'))
// //           : ListView.builder(
// //               shrinkWrap: true,
// //               itemCount: _filteredCustomers.length,
// //               itemBuilder: (context, index) {
// //                 final customer = _filteredCustomers[index];
// //                 return ListTile(
// //                   contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
// //                   title: Text(
// //                     customer['cusname']?.toString() ?? 'No Name',
// //                     style: const TextStyle(
// //                       fontSize: 16,
// //                     ),
// //                   ),
// //                   subtitle: Text(
// //                     'Code: ${customer['cuscode']?.toString() ?? 'No Code'}',
// //                     style: const TextStyle(
// //                       fontSize: 14,
// //                       color: Colors.grey,
// //                     ),
// //                   ),
// //                   onTap: () {
// //   Navigator.pop(context);
// //   if (mounted) {
// //     setState(() {
// //       _selectedCustomerName = customer['cusname']?.toString();
// //       _selectedCustomerCode = customer['cuscode']?.toString();
// //     });
// //     if (_selectedCustomerName != null) {
// //       _fetchCustomerStock(_selectedCustomerName!);
// //     }
// //   }
// // },
// //                 );
// //               },
// //             ),
// // ),
// //                     const SizedBox(height: 16),
// //                     SizedBox(
// //                       width: double.infinity,
// //                       child: TextButton(
// //                         onPressed: () => Navigator.pop(context),
// //                         child: const Text('Close'),
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //             );
// //           },
// //         );
// //       },
// //     );
// //   }

// //   Future<void> _saveStock() async {
// //   if (!_formKey.currentState!.validate()) return;

// //   final storage = const FlutterSecureStorage();
// //   final token1 = await storage.read(key: 'token1');
// //   final token2 = await storage.read(key: 'token2');
// //   final username = await storage.read(key: 'username');

// //   if (token1 == null || token2 == null || username == null) {
// //     if (mounted) {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         const SnackBar(content: Text('Authentication required')),
// //       );
// //     }
// //     return;
// //   }

// //   if (_selectedCustomerName == null || _selectedCustomerCode == null) {
// //     if (mounted) {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         const SnackBar(content: Text('Please select a customer')),
// //       );
// //     }
// //     return;
// //   }

// //   // Prepare item data
// //   List<Map<String, dynamic>> itemData = [];
  
// //   for (var item in _customerStockItems) {
// //     final itemId = item['id']?.toString() ?? '';
// //     if (_updatedQuantities.containsKey(itemId)) {
// //       final update = _updatedQuantities[itemId];
// //       itemData.add({
// //         "itemCode": item['itemCode']?.toString() ?? '',
// //         "itemName": item['itemName']?.toString() ?? '',
// //         "oldQty": update['oldQty'].toStringAsFixed(2),
// //         "newQty": update['newQty'].toStringAsFixed(2),
// //         "invQty": update['difference'].abs().toStringAsFixed(2),
// //       });
// //     }
// //   }

// //   if (itemData.isEmpty) {
// //     if (mounted) {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         const SnackBar(content: Text('No stock items were updated')),
// //       );
// //     }
// //     return;
// //   }

// //   final requestData = {
// //     "tokenX": token1,
// //     "stockdate": [{
// //       "cusname": _selectedCustomerName,
// //       "date": DateTime.now().toString().split(' ')[0],
// //       "memoRep": _marketingFeedbackController.text,
// //       "memoCus": _customerFeedbackController.text,
// //       "itemData": itemData,
// //     }]
// //   };

// //   // Print request data to terminal before sending
// //   debugPrint('Sending request data: ${jsonEncode(requestData)}');

// //   setState(() {
// //     _isLoading = true;
// //   });

// //   try {
// //     final response = await http.post(
// //       Uri.parse('https://www.cloudaccountz.com/main_api/Api/save_customerNewStock'),
// //       headers: {
// //         'Content-Type': 'application/json',
// //         'api-key': token2,
// //       },
// //       body: jsonEncode(requestData),
// //     ).timeout(const Duration(seconds: 30));

// //     if (!mounted) return;

// //     // Print raw response to terminal
// //     debugPrint('Raw API response: ${response.body}');

// //     String cleanedResponse = response.body;
// //     if (cleanedResponse.contains('{')) {
// //       cleanedResponse = cleanedResponse.substring(cleanedResponse.indexOf('{'));
// //     }

// //     final responseData = json.decode(cleanedResponse);
    
// //     // Print parsed response to terminal
// //     debugPrint('Parsed API Response: $responseData');
    
// //     if (responseData['result'] == 'success') {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         const SnackBar(content: Text('Stock data saved successfully')),
// //       );
// //       _clearForm();
// //       setState(() {
// //         _updatedQuantities = {};
// //         _customerStockItems = [];
// //       });
// //     } else {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         SnackBar(content: Text('Failed to save: ${responseData['message'] ?? 'Unknown error'}')),
// //       );
// //     }
// //   } catch (e) {
// //     debugPrint('Error during API call: $e');
// //     if (mounted) {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         SnackBar(content: Text('Error: ${e.toString()}')),
// //       );
// //     }
// //   } finally {
// //     if (mounted) {
// //       setState(() {
// //         _isLoading = false;
// //       });
// //     }
// //   }
// // }






// // // Updated method to fetch customer stock
// // Future<void> _fetchCustomerStock(String customerName) async {
// //   final storage = const FlutterSecureStorage();
// //   final token1 = await storage.read(key: 'token1');
// //   final token2 = await storage.read(key: 'token2');
  
// //   if (token1 == null || token2 == null) {
// //     if (mounted) {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         const SnackBar(content: Text('Authentication required')),
// //       );
// //     }
// //     return;
// //   }

// //   setState(() {
// //     _isLoadingStock = true;
// //     _customerStockItems = [];
// //   });

// //   try {
// //     final response = await http.post(
// //       Uri.parse('https://www.cloudaccountz.com/main_api/Api/customersAllStock'),
// //       headers: {
// //         'Content-Type': 'application/json',
// //         'api-key': token2, // Add the api-key header
// //       },
// //       body: jsonEncode({
// //         "tokenX": token1,
// //         "cusName": customerName,
// //       }),
// //     );

// //     if (response.statusCode == 200) {
// //       // Clean the response if needed
// //       String responseBody = response.body;
// //       if (responseBody.contains('{')) {
// //         responseBody = responseBody.substring(responseBody.indexOf('{'));
// //       }

// //       final responseData = json.decode(responseBody);
      
// //       if (responseData['result'] == 'success') {
// //         setState(() {
// //           _customerStockItems = responseData['customerlist'] ?? [];
// //         });
// //       } else {
// //         if (mounted) {
// //           ScaffoldMessenger.of(context).showSnackBar(
// //             SnackBar(content: Text('Failed to fetch stock: ${responseData['message'] ?? 'Unknown error'}')),
// //           );
// //         }
// //       }
// //     } else {
// //       if (mounted) {
// //         ScaffoldMessenger.of(context).showSnackBar(
// //           SnackBar(content: Text('Failed to fetch stock: ${response.statusCode}')),
// //         );
// //       }
// //     }
// //   } catch (e) {
// //     if (mounted) {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         SnackBar(content: Text('Error: ${e.toString()}')),
// //       );
// //     }
// //   } finally {
// //     if (mounted) {
// //       setState(() {
// //         _isLoadingStock = false;
// //       });
// //     }
// //   }
// // }



// //   void _clearForm() {
// //     _marketingFeedbackController.clear();
// //     _customerFeedbackController.clear();
// //     if (mounted) {
// //       setState(() {
// //         _selectedCustomerName = null;
// //         _selectedCustomerCode = null;
// //         _marketingOfficerController.text = _username ?? '';
// //       });
// //     }
// //   }

// //   Future<void> _showItemDetailsDialog(Map<String, dynamic> item) async {
// //   final oldQuantity = double.tryParse(item['qty']?.toString() ?? '0') ?? 0;
// //   final itemId = item['id']?.toString() ?? '';
// //   final existingUpdate = _updatedQuantities[itemId];
// //   final TextEditingController _quantityController = TextEditingController(
// //     text: existingUpdate != null ? existingUpdate['newQty'].toStringAsFixed(4) : ''
// //   );

// //   await showDialog(
// //     context: context,
// //     builder: (context) {
// //       return StatefulBuilder(
// //         builder: (context, setState) {
// //           return AlertDialog(
// //             title: Text(item['itemName']?.toString() ?? 'Item Details'),
// //             content: SingleChildScrollView(
// //               child: Column(
// //                 mainAxisSize: MainAxisSize.min,
// //                 crossAxisAlignment: CrossAxisAlignment.start,
// //                 children: [
// //                   Text('Description: ${item['perDescription'] ?? 'No description'}'),
// //                   const SizedBox(height: 10),
// //                   Text('Current Quantity: ${oldQuantity.toStringAsFixed(4)}'),
// //                   const SizedBox(height: 20),
// //                   TextFormField(
// //                     controller: _quantityController,
// //                     decoration: const InputDecoration(
// //                       labelText: 'New Quantity',
// //                       border: OutlineInputBorder(),
// //                       hintText: 'Enter new quantity',
// //                     ),
// //                     keyboardType: TextInputType.numberWithOptions(decimal: true),
// //                     onChanged: (value) {
// //                       setState(() {});
// //                     },
// //                   ),
// //                   const SizedBox(height: 10),
// //                   Builder(
// //                     builder: (context) {
// //                       final newQuantity = _quantityController.text.isEmpty
// //                           ? oldQuantity 
// //                           : double.tryParse(_quantityController.text) ?? oldQuantity;
// //                       final difference = newQuantity - oldQuantity;
// //                       return Column(
// //                         crossAxisAlignment: CrossAxisAlignment.start,
// //                         children: [
// //                           if (_quantityController.text.isNotEmpty) ...[
// //                             Text('New Quantity: ${newQuantity.toStringAsFixed(4)}'),
// //                             const SizedBox(height: 5),
// //                           ],
// //                           Text(
// //                             'Difference: ${difference >= 0 ? '+' : ''}${difference.toStringAsFixed(4)}',
// //                             style: TextStyle(
// //                               color: difference > 0 
// //                                   ? Colors.green 
// //                                   : difference < 0 
// //                                       ? Colors.red 
// //                                       : Colors.black,
// //                               fontWeight: FontWeight.bold,
// //                             ),
// //                           ),
// //                         ],
// //                       );
// //                     },
// //                   ),
// //                 ],
// //               ),
// //             ),
// //             actions: [
// //               TextButton(
// //                 onPressed: () => Navigator.pop(context),
// //                 child: const Text('Cancel'),
// //               ),
// //               ElevatedButton(
// //                 onPressed: () {
// //                   final newQuantity = _quantityController.text.isEmpty
// //                       ? oldQuantity
// //                       : double.tryParse(_quantityController.text) ?? oldQuantity;
                  
// //                   if (newQuantity != oldQuantity) {
// //                     // Update the state properly
// //                     if (mounted) {
// //                       setState(() {
// //                         _updatedQuantities[itemId] = {
// //                           'oldQty': oldQuantity,
// //                           'newQty': newQuantity,
// //                           'difference': newQuantity - oldQuantity,
// //                           'itemName': item['itemName'],
// //                           'description': item['perDescription'],
// //                         };
// //                       });
// //                     }
// //                   }
// //                   Navigator.pop(context);
// //                   // Force a refresh of the parent widget
// //                   if (mounted) {
// //                     setState(() {});
// //                   }
// //                   ScaffoldMessenger.of(context).showSnackBar(
// //                     const SnackBar(content: Text('Quantity updated')),
// //                   );
// //                 },
// //                 child: const Text('Save'),
// //               ),
// //             ],
// //           );
// //         },
// //       );
// //     },
// //   );
// // }

// //   @override
// // Widget build(BuildContext context) {
// //   return Scaffold(
// //     appBar: AppBar(
// //       title: const Text('Customer Stock', style: TextStyle(color: Colors.white)),
// //       flexibleSpace: Container(
// //         decoration: const BoxDecoration(
// //           gradient: LinearGradient(
// //             colors: [Color(0xFF2a9d8f), Color(0xFF0077b6)],
// //             begin: Alignment.topLeft,
// //             end: Alignment.bottomRight,
// //           ),
// //         ),
// //       ),
// //       elevation: 5,
// //     ),
// //     body: SingleChildScrollView(
// //       child: Padding(
// //         padding: const EdgeInsets.all(20.0),
// //         child: Form(
// //           key: _formKey,
// //           child: Column(
// //             children: [
// //               Column(
// //                 crossAxisAlignment: CrossAxisAlignment.start,
// //                 children: [
// //                   const Text(
// //                     'Customer',
// //                     style: TextStyle(
// //                       fontWeight: FontWeight.bold,
// //                       fontSize: 16,
// //                     ),
// //                   ),
// //                   const SizedBox(height: 8),
// //                   InkWell(
// //                     onTap: _showCustomerSelectionDialog,
// //                     child: Container(
// //                       padding: const EdgeInsets.all(12),
// //                       decoration: BoxDecoration(
// //                         border: Border.all(color: const Color.fromARGB(255, 0, 0, 0)),
// //                         borderRadius: BorderRadius.circular(8),
// //                       ),
// //                       child: Row(
// //                         children: [
// //                           Expanded(
// //                             child: Column(
// //                               crossAxisAlignment: CrossAxisAlignment.start,
// //                               children: [
// //                                 if (_selectedCustomerName != null)
// //                                   Column(
// //                                     crossAxisAlignment: CrossAxisAlignment.start,
// //                                     children: [
// //                                       Text(
// //                                         _selectedCustomerName!,
// //                                         style: const TextStyle(
// //                                           fontSize: 16,
// //                                           color: Colors.black,
// //                                         ),
// //                                       ),
// //                                       const SizedBox(height: 4),
// //                                       Text(
// //                                         'Code: $_selectedCustomerCode',
// //                                         style: const TextStyle(
// //                                           fontSize: 12,
// //                                           color: Colors.grey,
// //                                         ),
// //                                       ),
// //                                     ],
// //                                   )
// //                                 else
// //                                   Text(
// //                                     'Select customer',
// //                                     style: TextStyle(
// //                                       fontSize: 16,
// //                                       color: Colors.grey[600],
// //                                     ),
// //                                   ),
// //                               ],
// //                             ),
// //                           ),
// //                           const Icon(Icons.arrow_drop_down),
// //                         ],
// //                       ),
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //               const SizedBox(height: 16),
// //               TextFormField(
// //                 controller: _marketingOfficerController,
// //                 decoration: const InputDecoration(
// //                   border: OutlineInputBorder(),
// //                   labelText: 'Marketing Officer',
// //                 ),
// //                 readOnly: true,
// //                 validator: (value) => value == null || value.isEmpty
// //                     ? 'Please enter Marketing Officer'
// //                     : null,
// //               ),
// //               const SizedBox(height: 16),
// //               TextFormField(
// //                 controller: _marketingFeedbackController,
// //                 decoration: const InputDecoration(
// //                   border: OutlineInputBorder(),
// //                   labelText: 'Marketing Officer Feedback',
// //                 ),
// //                 maxLines: 2,
// //                 validator: (value) => value == null || value.isEmpty
// //                     ? 'Please enter Feedback'
// //                     : null,
// //               ),
// //               const SizedBox(height: 16),
// //               TextFormField(
// //                 controller: _customerFeedbackController,
// //                 decoration: const InputDecoration(
// //                   border: OutlineInputBorder(),
// //                   labelText: 'Customer Feedback',
// //                 ),
// //                 maxLines: 2,
// //               ),
              
// //               // Display customer stock items
// //                if (_selectedCustomerName != null) ...[
// //                   const SizedBox(height: 24),
// //                   const Text(
// //                     'Customer Stock Items',
// //                     style: TextStyle(
// //                       fontWeight: FontWeight.bold,
// //                       fontSize: 16,
// //                     ),
// //                   ),
// //                   const SizedBox(height: 8),
// //                   _isLoadingStock
// //                       ? const Center(child: CircularProgressIndicator())
// //                       : _customerStockItems.isEmpty
// //                           ? const Text('No stock items found')
// //                           : Column(
// //                               children: _customerStockItems.map((item) {
// //                                 final itemId = item['id']?.toString() ?? '';
// //                                 final updatedQty = _updatedQuantities[itemId];
// //                                 final oldQty = double.tryParse(item['qty']?.toString() ?? '0') ?? 0;
// //                                 final displayQty = updatedQty != null ? updatedQty['newQty'] : oldQty;
// //                                 final difference = updatedQty != null ? updatedQty['difference'] : 0;

// //                                 return InkWell(
// //                                   onTap: () => _showItemDetailsDialog(item),
// //                                   child: Card(
// //                                     margin: const EdgeInsets.symmetric(vertical: 4),
// //                                     child: Padding(
// //                                       padding: const EdgeInsets.all(12),
// //                                       child: Row(
// //                                         crossAxisAlignment: CrossAxisAlignment.start,
// //                                         children: [
// //                                           Column(
// //                                             crossAxisAlignment: CrossAxisAlignment.start,
// //                                             children: [
// //                                               Text(
// //                                                 item['itemName']?.toString() ?? 'No Item',
// //                                                 style: const TextStyle(
// //                                                   fontWeight: FontWeight.bold,
// //                                                   fontSize: 14,
// //                                                 ),
// //                                               ),
// //                                               const SizedBox(height: 5),
// //                                               Text(
// //                                                 'Old: ${oldQty.toStringAsFixed(4)}',
// //                                                 style: const TextStyle(
// //                                                   fontSize: 12,
// //                                                   color: Colors.grey,
// //                                                 ),
// //                                               ),
// //                                             ],
// //                                           ),
// //                                           const SizedBox(width: 15),
// //                                           Expanded(
// //   child: Column(
// //     crossAxisAlignment: CrossAxisAlignment.start,
// //     children: [
// //       Text(
// //         item['perDescription']?.toString() ?? 'No Description',
// //         style: const TextStyle(fontSize: 14),
// //       ),
// //     ],
// //   ),
// // ),           ],
// //                                       ),
// //                                     ),
// //                                   ),
// //                                 );
// //                               }).toList(),
// //                             ),
// //                 ],
              
// //               const SizedBox(height: 24),
// //               ElevatedButton(
// //                 onPressed: _saveStock,
// //                 style: ElevatedButton.styleFrom(
// //                   backgroundColor: const Color.fromARGB(255, 180, 241, 111),
// //                   padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
// //                 ),
// //                 child: const Text('Save')),
// //             ],
// //           ),
// //         ),
// //       ),
// //     ),
// //   );
// // }
// // }