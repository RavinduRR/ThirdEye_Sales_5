// import 'dart:convert';

// import 'package:flutter/material.dart';
// import 'package:flutter_secure_storage/flutter_secure_storage.dart';
// import 'package:http/http.dart' as http;
// import 'package:intl/intl.dart';

// class DeliveryScreen extends StatefulWidget {
//   @override
//   _DeliveryScreenState createState() => _DeliveryScreenState();
// }

// class _DeliveryScreenState extends State<DeliveryScreen> {
//   List<dynamic> loadingSheets = [];
//   List<dynamic> filteredLoadingSheets = [];
//   bool isLoading = true;
//   String? errorMessage;
//   late DateTime selectedDate;
//   TextEditingController dateController = TextEditingController();
//   TextEditingController searchController = TextEditingController();
//   final DateFormat apiDateFormat = DateFormat('yyyy-MM-dd');
//   final FlutterSecureStorage secureStorage = const FlutterSecureStorage();

//   // Invoice confirmation state
//   Map<String, Map<int, bool>> _invoiceConfirmed = {};
//   Map<String, Map<int, Map<String, dynamic>>> _invoiceDetails = {};
//   bool _isSubmitting = false;

//   // Track which dropdown is currently open (loadingSheetSerialNo -> invoiceIndex)
//   Map<String, int?> _openDropdowns = {};

//   // Track selected items for return (loadingSheetSerialNo -> invoiceIndex -> List<itemIndex>)
//   Map<String, Map<int, List<int>>> _selectedReturnItems = {};

//   @override
//   void initState() {
//     super.initState();
//     selectedDate = DateTime.now();
//     dateController.text = apiDateFormat.format(selectedDate);
//     searchController.addListener(_filterLoadingSheets);
//     _fetchLoadingSheets();
//   }

//   @override
//   void dispose() {
//     searchController.dispose();
//     super.dispose();
//   }

//   void _filterLoadingSheets() {
//     String query = searchController.text.toLowerCase();
//     setState(() {
//       filteredLoadingSheets = loadingSheets.where((sheet) {
//         String serialNo = sheet['serialNo']?.toString().toLowerCase() ?? '';
//         String cusName = sheet['cusName']?.toString().toLowerCase() ?? '';
//         return serialNo.contains(query) || cusName.contains(query);
//       }).toList();
//     });
//   }

//   Future<void> _fetchLoadingSheets() async {
//     try {
//       final token1 = await secureStorage.read(key: 'token1');
//       final token2 = await secureStorage.read(key: 'token2');

//       if (token1 == null || token2 == null) {
//         setState(() {
//           isLoading = false;
//           errorMessage = 'Authentication tokens not found';
//         });
//         return;
//       }

//       setState(() {
//         isLoading = true;
//         errorMessage = null;
//       });

//       final response = await http.post(
//         Uri.parse('https://thirdeyeerp.com/main_api/Api/viewLoadingSheets'),
//         headers: {
//           'api-key': token2,
//           'Content-Type': 'application/json',
//           'Authorization': 'Bearer $token1',
//         },
//         body: jsonEncode({'tokenX': token1}),
//       );

//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         if (data['result'] == 'success') {
//           setState(() {
//             loadingSheets = data['LoadingSheets'] ?? [];
//             filteredLoadingSheets = loadingSheets;
//             isLoading = false;
//           });
//         } else {
//           setState(() {
//             isLoading = false;
//             errorMessage = data['message'] ?? 'Failed to load loading sheets';
//           });
//         }
//       } else {
//         setState(() {
//           isLoading = false;
//           errorMessage = 'No Delivery loading sheets found';
//         });
//       }
//     } catch (e) {
//       setState(() {
//         isLoading = false;
//         errorMessage = 'Error: ${e.toString()}';
//       });
//     }
//   }

//   void _toggleDropdown(String loadingSheetSerialNo, int invoiceIndex) {
//     setState(() {
//       final currentOpenIndex = _openDropdowns[loadingSheetSerialNo];

//       if (currentOpenIndex == invoiceIndex) {
//         // Close the currently open dropdown
//         _openDropdowns[loadingSheetSerialNo] = null;
//       } else {
//         // Close any open dropdown and open the new one
//         _openDropdowns[loadingSheetSerialNo] = invoiceIndex;
//       }
//     });
//   }

//   bool _isDropdownOpen(String loadingSheetSerialNo, int invoiceIndex) {
//     return _openDropdowns[loadingSheetSerialNo] == invoiceIndex;
//   }

//   void _closeAllDropdowns(String loadingSheetSerialNo) {
//     setState(() {
//       _openDropdowns[loadingSheetSerialNo] = null;
//     });
//   }

//   void _toggleItemSelection(
//     String loadingSheetSerialNo,
//     int invoiceIndex,
//     int itemIndex,
//   ) {
//     setState(() {
//       if (!_selectedReturnItems.containsKey(loadingSheetSerialNo)) {
//         _selectedReturnItems[loadingSheetSerialNo] = {};
//       }
//       if (!_selectedReturnItems[loadingSheetSerialNo]!.containsKey(
//         invoiceIndex,
//       )) {
//         _selectedReturnItems[loadingSheetSerialNo]![invoiceIndex] = [];
//       }

//       final selectedItems =
//           _selectedReturnItems[loadingSheetSerialNo]![invoiceIndex]!;

//       if (selectedItems.contains(itemIndex)) {
//         selectedItems.remove(itemIndex);
//       } else {
//         selectedItems.add(itemIndex);
//       }
//     });
//   }

//   bool _isItemSelected(
//     String loadingSheetSerialNo,
//     int invoiceIndex,
//     int itemIndex,
//   ) {
//     return _selectedReturnItems[loadingSheetSerialNo]?[invoiceIndex]?.contains(
//           itemIndex,
//         ) ??
//         false;
//   }

//   double _calculateReturnAmount(
//     String loadingSheetSerialNo,
//     int invoiceIndex,
//     List<dynamic> items,
//   ) {
//     double total = 0.0;
//     final selectedIndices =
//         _selectedReturnItems[loadingSheetSerialNo]?[invoiceIndex] ?? [];

//     for (int index in selectedIndices) {
//       if (index < items.length) {
//         final item = items[index];
//         final value =
//             double.tryParse(item['itemValue']?.replaceAll(',', '') ?? '0') ??
//             0.0;
//         total += value;
//       }
//     }

//     return total;
//   }

//   void _clearSelectedItems(String loadingSheetSerialNo, int invoiceIndex) {
//     setState(() {
//       if (_selectedReturnItems.containsKey(loadingSheetSerialNo) &&
//           _selectedReturnItems[loadingSheetSerialNo]!.containsKey(
//             invoiceIndex,
//           )) {
//         _selectedReturnItems[loadingSheetSerialNo]![invoiceIndex]!.clear();
//       }
//     });
//   }

//   void _showConfirmationDialog(
//     String loadingSheetSerialNo,
//     int index,
//     Map<String, dynamic> invoice,
//     List<dynamic> items,
//   ) {
//     final currentDetails =
//         _invoiceDetails[loadingSheetSerialNo]?[index] ??
//         {'deliveryDate': DateTime.now(), 'status': 'Delivered', 'message': ''};

//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         DateTime selectedDate = currentDetails['deliveryDate'];
//         String selectedStatus = currentDetails['status'];
//         String message = currentDetails['message'];
//         final returnAmount = _calculateReturnAmount(
//           loadingSheetSerialNo,
//           index,
//           items,
//         );
//         final selectedItemsCount =
//             _selectedReturnItems[loadingSheetSerialNo]?[index]?.length ?? 0;

//         return StatefulBuilder(
//           builder: (context, setDialogState) {
//             return AlertDialog(
//               title: const Text(
//                 'Confirm Invoice Delivery',
//                 style: TextStyle(fontWeight: FontWeight.bold),
//               ),
//               content: SingleChildScrollView(
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       'Invoice: ${invoice['invSerial'] ?? 'N/A'}',
//                       style: const TextStyle(
//                         fontWeight: FontWeight.bold,
//                         fontSize: 16,
//                       ),
//                     ),
//                     const SizedBox(height: 16),

//                     // Selected Items Summary
//                     if (selectedStatus != 'Delivered' && selectedItemsCount > 0)
//                       Container(
//                         padding: const EdgeInsets.all(12),
//                         decoration: BoxDecoration(
//                           color: Colors.orange[50],
//                           borderRadius: BorderRadius.circular(8),
//                           border: Border.all(color: Colors.orange),
//                         ),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             const Text(
//                               'Return Items Summary:',
//                               style: TextStyle(
//                                 fontWeight: FontWeight.bold,
//                                 color: Colors.orange,
//                               ),
//                             ),
//                             const SizedBox(height: 4),
//                             Text(
//                               'Selected Items: $selectedItemsCount',
//                               style: const TextStyle(fontSize: 14),
//                             ),
//                             Text(
//                               'Return Amount: ${returnAmount.toStringAsFixed(2)}',
//                               style: const TextStyle(
//                                 fontSize: 14,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     if (selectedStatus != 'Delivered' && selectedItemsCount > 0)
//                       const SizedBox(height: 16),

//                     // Delivery Date
//                     const Text(
//                       'Delivery Date:',
//                       style: TextStyle(
//                         fontWeight: FontWeight.bold,
//                         fontSize: 14,
//                       ),
//                     ),
//                     const SizedBox(height: 8),
//                     GestureDetector(
//                       onTap: () async {
//                         final DateTime? picked = await showDatePicker(
//                           context: context,
//                           initialDate: selectedDate,
//                           firstDate: DateTime(2000),
//                           lastDate: DateTime.now(),
//                         );
//                         if (picked != null && picked != selectedDate) {
//                           setDialogState(() {
//                             selectedDate = picked;
//                           });
//                         }
//                       },
//                       child: Container(
//                         padding: const EdgeInsets.all(12),
//                         decoration: BoxDecoration(
//                           border: Border.all(color: Colors.grey),
//                           borderRadius: BorderRadius.circular(4),
//                         ),
//                         child: Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                           children: [
//                             Text(
//                               DateFormat('yyyy-MM-dd').format(selectedDate),
//                               style: const TextStyle(fontSize: 16),
//                             ),
//                             const Icon(Icons.calendar_today, size: 20),
//                           ],
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 16),

//                     // Status Dropdown
//                     const Text(
//                       'Delivery Status:',
//                       style: TextStyle(
//                         fontWeight: FontWeight.bold,
//                         fontSize: 14,
//                       ),
//                     ),
//                     const SizedBox(height: 8),
//                     Container(
//                       width: double.infinity,
//                       padding: const EdgeInsets.symmetric(horizontal: 12),
//                       decoration: BoxDecoration(
//                         border: Border.all(color: Colors.grey),
//                         borderRadius: BorderRadius.circular(4),
//                       ),
//                       child: DropdownButton<String>(
//                         value: selectedStatus,
//                         isExpanded: true,
//                         underline: const SizedBox(),
//                         items: const [
//                           DropdownMenuItem(
//                             value: 'Delivered',
//                             child: Text('Delivered'),
//                           ),
//                           DropdownMenuItem(
//                             value: 'Half Return',
//                             child: Text('Half Return'),
//                           ),
//                           DropdownMenuItem(
//                             value: 'Full Return',
//                             child: Text('Full Return'),
//                           ),
//                         ],
//                         onChanged: (String? newValue) {
//                           setDialogState(() {
//                             selectedStatus = newValue!;
//                           });
//                         },
//                       ),
//                     ),
//                     const SizedBox(height: 16),

//                     // Message Text Field
//                     const Text(
//                       'Message (Optional):',
//                       style: TextStyle(
//                         fontWeight: FontWeight.bold,
//                         fontSize: 14,
//                       ),
//                     ),
//                     const SizedBox(height: 8),
//                     TextField(
//                       maxLines: 3,
//                       decoration: InputDecoration(
//                         hintText: 'Enter any additional notes...',
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(4),
//                         ),
//                         contentPadding: const EdgeInsets.all(12),
//                       ),
//                       onChanged: (value) {
//                         message = value;
//                       },
//                     ),
//                   ],
//                 ),
//               ),
//               actions: [
//                 TextButton(
//                   onPressed: () {
//                     Navigator.of(context).pop();
//                   },
//                   child: const Text('Cancel'),
//                 ),
//                 ElevatedButton(
//                   onPressed: () async {
//                     Navigator.of(context).pop();
//                     await _saveInvoiceDetailsAndConfirm(
//                       loadingSheetSerialNo,
//                       index,
//                       invoice,
//                       selectedDate,
//                       selectedStatus,
//                       message,
//                       items,
//                     );
//                   },
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.green,
//                     foregroundColor: Colors.white,
//                   ),
//                   child: const Text('Confirm'),
//                 ),
//               ],
//             );
//           },
//         );
//       },
//     );
//   }

//   Future<void> _saveInvoiceDetailsAndConfirm(
//     String loadingSheetSerialNo,
//     int index,
//     Map<String, dynamic> invoice,
//     DateTime date,
//     String status,
//     String message,
//     List<dynamic> items,
//   ) async {
//     setState(() {
//       _isSubmitting = true;
//     });

//     try {
//       // Prepare return items data
//       final List<Map<String, dynamic>> returnItems = [];
//       double returnAmount = 0.0;

//       final selectedIndices =
//           _selectedReturnItems[loadingSheetSerialNo]?[index] ?? [];

//       for (int itemIndex in selectedIndices) {
//         if (itemIndex < items.length) {
//           final item = items[itemIndex];
//           returnItems.add({
//             "itemCode": item['item'] ?? '',
//             "itemDes": item['itemDes'] ?? '',
//             "unit_txt": item['unit_txt'] ?? '0',
//             "case_txt": item['case_txt'] ?? '0',
//             "itemQty": item['itemQty'] ?? '0',
//             "rate": item['rate'] ?? '0',
//             "itemValue": item['itemValue'] ?? '0',
//             "batchList": item['batchList'] ?? '',
//           });

//           final value =
//               double.tryParse(item['itemValue']?.replaceAll(',', '') ?? '0') ??
//               0.0;
//           returnAmount += value;
//         }
//       }

//       // Format return amount without commas for API
//       final formattedReturnAmount = returnAmount.toStringAsFixed(2);

//       // Prepare the invoice data based on status
//       final Map<String, dynamic> invoiceData = {
//         "invoiceNo": invoice['invSerial'] ?? '',
//         "customer": invoice['cusName'] ?? '',
//         "loadingStatus": status,
//         "currentDate": DateFormat('yyyy-MM-dd').format(DateTime.now()),
//         "returnReason": message,
//       };

//       if (status == 'Delivered') {
//         invoiceData["returnAmount"] = "0.00";
//         invoiceData["returnDate"] = "";
//         invoiceData["returnItems"] = [];
//       } else {
//         invoiceData["returnAmount"] = formattedReturnAmount;
//         invoiceData["returnDate"] = DateFormat('yyyy-MM-dd').format(date);
//         invoiceData["returnItems"] = returnItems;
//       }

//       final apiData = {
//         "tokenX": await secureStorage.read(key: 'token1') ?? '',
//         "deliveredInvoices": [invoiceData],
//       };

//       print('=== SENDING API DATA ===');
//       print(jsonEncode(apiData));
//       print('========================');

//       // Call API to save data
//       final bool apiSuccess = await _saveToDatabase(apiData);

//       if (apiSuccess) {
//         // Save details locally only after successful API call
//         setState(() {
//           if (!_invoiceDetails.containsKey(loadingSheetSerialNo)) {
//             _invoiceDetails[loadingSheetSerialNo] = {};
//           }
//           if (!_invoiceConfirmed.containsKey(loadingSheetSerialNo)) {
//             _invoiceConfirmed[loadingSheetSerialNo] = {};
//           }

//           _invoiceDetails[loadingSheetSerialNo]![index] = {
//             'deliveryDate': date,
//             'status': status,
//             'message': message,
//             'returnAmount': returnAmount,
//             'returnItemsCount': returnItems.length,
//           };
//           _invoiceConfirmed[loadingSheetSerialNo]![index] = true;
//         });

//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('Delivery confirmed successfully!'),
//             backgroundColor: Colors.green,
//             duration: Duration(seconds: 3),
//           ),
//         );

//         // Clear selected items and close the dropdown after confirmation
//         _clearSelectedItems(loadingSheetSerialNo, index);
//         _closeAllDropdowns(loadingSheetSerialNo);
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('Failed to save delivery. Please try again.'),
//             backgroundColor: Colors.red,
//             duration: Duration(seconds: 3),
//           ),
//         );
//       }
//     } catch (e) {
//       print('=== ERROR IN _saveInvoiceDetailsAndConfirm ===');
//       print(e.toString());
//       print('=============================================');

//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Error: ${e.toString()}'),
//           backgroundColor: Colors.red,
//           duration: const Duration(seconds: 3),
//         ),
//       );
//     } finally {
//       setState(() {
//         _isSubmitting = false;
//       });
//     }
//   }

//   Future<bool> _saveToDatabase(Map<String, dynamic> data) async {
//     try {
//       final token2 = await secureStorage.read(key: 'token2');

//       if (token2 == null) {
//         print('=== API ERROR: token2 is null ===');
//         return false;
//       }

//       final response = await http.post(
//         Uri.parse('https://thirdeyeerp.com/main_api/Api/saveLoadingSheet'),
//         headers: {'api-key': token2, 'Content-Type': 'application/json'},
//         body: jsonEncode(data),
//       );

//       print('=== API RESPONSE ===');
//       print('Status Code: ${response.statusCode}');
//       print('Response Body: "${response.body}"');
//       print('Response Body Length: ${response.body.length}');
//       print('Is Body Empty: ${response.body.isEmpty}');
//       print('====================');

//       // Handle the response
//       if (response.statusCode == 200) {
//         // Check if response body is completely empty
//         if (response.body.isEmpty || response.body.trim().isEmpty) {
//           print('=== SUCCESS: Empty response with 200 status ===');
//           return true; // Empty 200 response means success
//         }

//         // Try to parse as JSON if there's content
//         try {
//           final responseData = jsonDecode(response.body);
//           print('=== PARSED RESPONSE DATA ===');
//           print(responseData);
//           print('============================');

//           // Check for success indicators
//           if (responseData['result'] == 'success') {
//             return true;
//           } else if (responseData['status'] == 'success') {
//             return true;
//           } else if (responseData['message'] != null) {
//             // If there's a message but no clear success, check if it contains success
//             final message = responseData['message'].toString().toLowerCase();
//             if (message.contains('success') ||
//                 message.contains('saved') ||
//                 message.contains('updated')) {
//               return true;
//             }
//           }

//           // If we have response data but no clear success indicator
//           print('=== UNCLEAR RESPONSE - Assuming failure ===');
//           return false;
//         } catch (e) {
//           print('=== JSON PARSE FAILED BUT STATUS 200 ===');
//           print('Error: $e');
//           print('Assuming success due to 200 status code');
//           return true; // 200 status but invalid JSON - assume success
//         }
//       } else {
//         // Non-200 status codes are failures
//         print('=== FAILURE: Status Code ${response.statusCode} ===');
//         return false;
//       }
//     } catch (e) {
//       print('=== NETWORK EXCEPTION ===');
//       print(e.toString());
//       print('=========================');
//       return false;
//     }
//   }

//   void _viewInvoiceDetails(
//     String loadingSheetSerialNo,
//     int index,
//     Map<String, dynamic> invoice,
//   ) {
//     final details = _invoiceDetails[loadingSheetSerialNo]?[index];

//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           title: const Text(
//             'Invoice Details',
//             style: TextStyle(fontWeight: FontWeight.bold),
//           ),
//           content: SingleChildScrollView(
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   'Invoice: ${invoice['invSerial'] ?? 'N/A'}',
//                   style: const TextStyle(
//                     fontWeight: FontWeight.bold,
//                     fontSize: 16,
//                   ),
//                 ),
//                 const SizedBox(height: 12),
//                 if (details != null) ...[
//                   _buildDetailRow(
//                     'Delivery Date:',
//                     DateFormat('yyyy-MM-dd').format(details['deliveryDate']),
//                   ),
//                   _buildDetailRow('Status:', details['status']),
//                   if (details['returnAmount'] != null &&
//                       details['returnAmount'] > 0)
//                     _buildDetailRow(
//                       'Return Amount:',
//                       details['returnAmount'].toStringAsFixed(2),
//                     ),
//                   if (details['returnItemsCount'] != null &&
//                       details['returnItemsCount'] > 0)
//                     _buildDetailRow(
//                       'Return Items:',
//                       details['returnItemsCount'].toString(),
//                     ),
//                   if (details['message'] != null &&
//                       details['message'].isNotEmpty)
//                     _buildDetailRow('Message:', details['message']),
//                 ],
//               ],
//             ),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () {
//                 Navigator.of(context).pop();
//               },
//               child: const Text('Close'),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   Widget _buildDetailRow(String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 4.0),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
//           const SizedBox(width: 8),
//           Expanded(child: Text(value)),
//         ],
//       ),
//     );
//   }

//   int _calculateTotalInvoices(Map<String, dynamic> loadingSheet) {
//     return loadingSheet['invoices'] != null && loadingSheet['invoices'] is List
//         ? loadingSheet['invoices'].length
//         : 0;
//   }

//   int _calculateConfirmedInvoices(String serialNo) {
//     final confirmed = _invoiceConfirmed[serialNo];
//     if (confirmed == null) return 0;
//     return confirmed.values.where((confirmed) => confirmed).length;
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text(
//           'Delivery Loading Sheets',
//           style: TextStyle(color: Colors.white),
//         ),
//         flexibleSpace: Container(
//           decoration: const BoxDecoration(
//             gradient: LinearGradient(
//               colors: [Color(0xFF2a9d8f), Color(0xFF0077b6)],
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//             ),
//           ),
//         ),
//       ),
//       body: Stack(
//         children: [
//           Column(
//             children: [
//               Padding(
//                 padding: const EdgeInsets.all(8.0),
//                 child: TextField(
//                   controller: searchController,
//                   decoration: InputDecoration(
//                     hintText: 'Search by serial no...',
//                     prefixIcon: const Icon(Icons.search),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(8.0),
//                     ),
//                   ),
//                 ),
//               ),
//               Expanded(
//                 child: isLoading
//                     ? const Center(child: CircularProgressIndicator())
//                     : errorMessage != null
//                     ? Center(child: Text(errorMessage!))
//                     : filteredLoadingSheets.isEmpty
//                     ? Center(
//                         child: Column(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             const Icon(
//                               Icons.local_shipping,
//                               size: 50,
//                               color: Colors.grey,
//                             ),
//                             const SizedBox(height: 16),
//                             Text(
//                               searchController.text.isEmpty
//                                   ? 'No loading sheets found'
//                                   : 'No loading sheets matching "${searchController.text}"',
//                               style: const TextStyle(
//                                 fontSize: 16,
//                                 color: Colors.grey,
//                               ),
//                               textAlign: TextAlign.center,
//                             ),
//                           ],
//                         ),
//                       )
//                     : RefreshIndicator(
//                         onRefresh: _fetchLoadingSheets,
//                         child: ListView.builder(
//                           itemCount: filteredLoadingSheets.length,
//                           itemBuilder: (context, index) {
//                             final loadingSheet = filteredLoadingSheets[index];
//                             final serialNo = loadingSheet['serialNo'] ?? 'N/A';
//                             final id = loadingSheet['id'] ?? 'N/A';
//                             final bags = loadingSheet['bags'] ?? '0';
//                             final boxes = loadingSheet['boxes'] ?? '0';
//                             final totalInvoices = _calculateTotalInvoices(
//                               loadingSheet,
//                             );
//                             final confirmedInvoices =
//                                 _calculateConfirmedInvoices(serialNo);
//                             final invoices = loadingSheet['invoices'] ?? [];

//                             return Card(
//                               margin: const EdgeInsets.all(8),
//                               elevation: 2,
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   // Loading Sheet Header
//                                   Container(
//                                     padding: const EdgeInsets.all(16),
//                                     decoration: BoxDecoration(
//                                       color: Colors.blue[50],
//                                       borderRadius: const BorderRadius.only(
//                                         topLeft: Radius.circular(4),
//                                         topRight: Radius.circular(4),
//                                       ),
//                                     ),
//                                     child: Row(
//                                       children: [
//                                         const Icon(
//                                           Icons.local_shipping,
//                                           color: Color.fromARGB(
//                                             255,
//                                             13,
//                                             57,
//                                             94,
//                                           ),
//                                           size: 40,
//                                         ),
//                                         const SizedBox(width: 12),
//                                         Expanded(
//                                           child: Column(
//                                             crossAxisAlignment:
//                                                 CrossAxisAlignment.start,
//                                             children: [
//                                               Text(
//                                                 'Serial No: $serialNo',
//                                                 style: const TextStyle(
//                                                   fontWeight: FontWeight.bold,
//                                                   fontSize: 16,
//                                                   color: Colors.blue,
//                                                 ),
//                                               ),
//                                               const SizedBox(height: 4),
//                                               Text(
//                                                 'ID: $id',
//                                                 style: const TextStyle(
//                                                   fontWeight: FontWeight.bold,
//                                                 ),
//                                               ),
//                                               const SizedBox(height: 4),
//                                               Text(
//                                                 'Bags: $bags, Boxes: $boxes',
//                                                 style: const TextStyle(
//                                                   color: Colors.grey,
//                                                 ),
//                                               ),
//                                               const SizedBox(height: 4),
//                                               Row(
//                                                 mainAxisAlignment:
//                                                     MainAxisAlignment
//                                                         .spaceBetween,
//                                                 children: [
//                                                   Text(
//                                                     'Total Invoices: $totalInvoices',
//                                                     style: const TextStyle(
//                                                       fontWeight:
//                                                           FontWeight.bold,
//                                                       color: Colors.green,
//                                                     ),
//                                                   ),
//                                                   if (confirmedInvoices > 0)
//                                                     Text(
//                                                       'Confirmed: $confirmedInvoices/$totalInvoices',
//                                                       style: const TextStyle(
//                                                         fontWeight:
//                                                             FontWeight.bold,
//                                                         color: Colors.green,
//                                                       ),
//                                                     ),
//                                                 ],
//                                               ),
//                                             ],
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ),

//                                   // Invoices List
//                                   Padding(
//                                     padding: const EdgeInsets.all(16.0),
//                                     child: Column(
//                                       crossAxisAlignment:
//                                           CrossAxisAlignment.start,
//                                       children: [
//                                         const Text(
//                                           'Invoices:',
//                                           style: TextStyle(
//                                             fontWeight: FontWeight.bold,
//                                             fontSize: 16,
//                                             color: Colors.blue,
//                                           ),
//                                         ),
//                                         const SizedBox(height: 12),

//                                         ...invoices.asMap().entries.map((
//                                           entry,
//                                         ) {
//                                           final invoiceIndex = entry.key;
//                                           final invoice = entry.value;
//                                           final items = invoice['items'] ?? [];
//                                           final isConfirmed =
//                                               _invoiceConfirmed[serialNo]?[invoiceIndex] ==
//                                               true;
//                                           final details =
//                                               _invoiceDetails[serialNo]?[invoiceIndex];
//                                           final isDropdownOpen =
//                                               _isDropdownOpen(
//                                                 serialNo,
//                                                 invoiceIndex,
//                                               );
//                                           final selectedItemsCount =
//                                               _selectedReturnItems[serialNo]?[invoiceIndex]
//                                                   ?.length ??
//                                               0;
//                                           final returnAmount =
//                                               _calculateReturnAmount(
//                                                 serialNo,
//                                                 invoiceIndex,
//                                                 items,
//                                               );

//                                           return Card(
//                                             margin: const EdgeInsets.only(
//                                               bottom: 12,
//                                             ),
//                                             elevation: 1,
//                                             child: Column(
//                                               crossAxisAlignment:
//                                                   CrossAxisAlignment.start,
//                                               children: [
//                                                 // Invoice Header - Make entire header clickable
//                                                 GestureDetector(
//                                                   onTap: !isConfirmed
//                                                       ? () {
//                                                           _toggleDropdown(
//                                                             serialNo,
//                                                             invoiceIndex,
//                                                           );
//                                                         }
//                                                       : null,
//                                                   child: Container(
//                                                     padding:
//                                                         const EdgeInsets.all(
//                                                           12,
//                                                         ),
//                                                     decoration: BoxDecoration(
//                                                       color: isConfirmed
//                                                           ? Colors.green[50]
//                                                           : Colors.grey[50],
//                                                       border: Border(
//                                                         bottom: BorderSide(
//                                                           color:
//                                                               Colors.grey[300]!,
//                                                         ),
//                                                       ),
//                                                     ),
//                                                     child: Row(
//                                                       children: [
//                                                         Icon(
//                                                           Icons.receipt,
//                                                           color: isConfirmed
//                                                               ? Colors.green
//                                                               : Colors.blue,
//                                                         ),
//                                                         const SizedBox(
//                                                           width: 12,
//                                                         ),
//                                                         Expanded(
//                                                           child: Column(
//                                                             crossAxisAlignment:
//                                                                 CrossAxisAlignment
//                                                                     .start,
//                                                             children: [
//                                                               Text(
//                                                                 'Invoice: ${invoice['invSerial'] ?? 'N/A'}',
//                                                                 style: TextStyle(
//                                                                   fontWeight:
//                                                                       FontWeight
//                                                                           .bold,
//                                                                   color:
//                                                                       isConfirmed
//                                                                       ? Colors
//                                                                             .green
//                                                                       : Colors
//                                                                             .black,
//                                                                   fontSize: 16,
//                                                                 ),
//                                                               ),
//                                                               const SizedBox(
//                                                                 height: 4,
//                                                               ),
//                                                               Text(
//                                                                 'Customer: ${invoice['cusName'] ?? 'N/A'}',
//                                                                 style: const TextStyle(
//                                                                   fontWeight:
//                                                                       FontWeight
//                                                                           .w500,
//                                                                 ),
//                                                               ),
//                                                               const SizedBox(
//                                                                 height: 4,
//                                                               ),
//                                                               Text(
//                                                                 'Rep: ${invoice['marketing_office'] ?? 'N/A'}',
//                                                                 style: const TextStyle(
//                                                                   fontWeight:
//                                                                       FontWeight
//                                                                           .w500,
//                                                                 ),
//                                                               ),
//                                                               const SizedBox(
//                                                                 height: 2,
//                                                               ),
//                                                               Text(
//                                                                 'Date: ${invoice['invDate'] ?? 'N/A'} | Amount: ${invoice['invAmount'] ?? '0'}',
//                                                                 style: const TextStyle(
//                                                                   fontSize: 12,
//                                                                   color: Colors
//                                                                       .grey,
//                                                                 ),
//                                                               ),
//                                                               if (isConfirmed &&
//                                                                   details !=
//                                                                       null)
//                                                                 Column(
//                                                                   crossAxisAlignment:
//                                                                       CrossAxisAlignment
//                                                                           .start,
//                                                                   children: [
//                                                                     const SizedBox(
//                                                                       height: 4,
//                                                                     ),
//                                                                     Text(
//                                                                       'Status: ${details['status']}',
//                                                                       style: const TextStyle(
//                                                                         fontWeight:
//                                                                             FontWeight.bold,
//                                                                         color: Colors
//                                                                             .blue,
//                                                                       ),
//                                                                     ),
//                                                                     if (details['returnItemsCount'] !=
//                                                                             null &&
//                                                                         details['returnItemsCount'] >
//                                                                             0)
//                                                                       Text(
//                                                                         'Return Items: ${details['returnItemsCount']} | Amount: ${details['returnAmount']?.toStringAsFixed(2) ?? '0'}',
//                                                                         style: const TextStyle(
//                                                                           fontSize:
//                                                                               12,
//                                                                           color:
//                                                                               Colors.orange,
//                                                                         ),
//                                                                       ),
//                                                                   ],
//                                                                 ),
//                                                             ],
//                                                           ),
//                                                         ),
//                                                         if (isConfirmed)
//                                                           IconButton(
//                                                             icon: const Icon(
//                                                               Icons.info,
//                                                               size: 20,
//                                                             ),
//                                                             onPressed: () =>
//                                                                 _viewInvoiceDetails(
//                                                                   serialNo,
//                                                                   invoiceIndex,
//                                                                   invoice,
//                                                                 ),
//                                                             color: Colors.blue,
//                                                           ),
//                                                         if (isConfirmed)
//                                                           const Icon(
//                                                             Icons.check_circle,
//                                                             color: Colors.green,
//                                                           ),

//                                                         // Dropdown toggle button - still show for visual indication
//                                                         if (!isConfirmed)
//                                                           Icon(
//                                                             isDropdownOpen
//                                                                 ? Icons
//                                                                       .expand_less
//                                                                 : Icons
//                                                                       .expand_more,
//                                                             color: Colors.blue,
//                                                           ),
//                                                       ],
//                                                     ),
//                                                   ),
//                                                 ),

//                                                 // Items Dropdown Section (only show if not confirmed and dropdown is open)
//                                                 if (!isConfirmed &&
//                                                     isDropdownOpen)
//                                                   Column(
//                                                     children: [
//                                                       // Selected Items Summary
//                                                       if (selectedItemsCount >
//                                                           0)
//                                                         Container(
//                                                           padding:
//                                                               const EdgeInsets.all(
//                                                                 12,
//                                                               ),
//                                                           decoration: BoxDecoration(
//                                                             color: Colors
//                                                                 .orange[50],
//                                                             border: Border(
//                                                               bottom: BorderSide(
//                                                                 color: Colors
//                                                                     .orange[300]!,
//                                                               ),
//                                                             ),
//                                                           ),
//                                                           child: Row(
//                                                             mainAxisAlignment:
//                                                                 MainAxisAlignment
//                                                                     .spaceBetween,
//                                                             children: [
//                                                               Text(
//                                                                 'Selected for return: \n$selectedItemsCount items',
//                                                                 style: const TextStyle(
//                                                                   fontWeight:
//                                                                       FontWeight
//                                                                           .bold,
//                                                                   color: Colors
//                                                                       .orange,
//                                                                 ),
//                                                               ),
//                                                               Text(
//                                                                 'Amount: \n${returnAmount.toStringAsFixed(2)}',
//                                                                 style: const TextStyle(
//                                                                   fontWeight:
//                                                                       FontWeight
//                                                                           .bold,
//                                                                   color: Colors
//                                                                       .orange,
//                                                                 ),
//                                                               ),
//                                                             ],
//                                                           ),
//                                                         ),

//                                                       // Items List
//                                                       Padding(
//                                                         padding:
//                                                             const EdgeInsets.all(
//                                                               12.0,
//                                                             ),
//                                                         child: Column(
//                                                           crossAxisAlignment:
//                                                               CrossAxisAlignment
//                                                                   .start,
//                                                           children: [
//                                                             const Text(
//                                                               'Items (Tap to select for return):',
//                                                               style: TextStyle(
//                                                                 fontWeight:
//                                                                     FontWeight
//                                                                         .bold,
//                                                                 fontSize: 14,
//                                                               ),
//                                                             ),
//                                                             const SizedBox(
//                                                               height: 8,
//                                                             ),

//                                                             ...items.asMap().entries.map((
//                                                               itemEntry,
//                                                             ) {
//                                                               final itemIndex =
//                                                                   itemEntry.key;
//                                                               final item =
//                                                                   itemEntry
//                                                                       .value;
//                                                               final isSelected =
//                                                                   _isItemSelected(
//                                                                     serialNo,
//                                                                     invoiceIndex,
//                                                                     itemIndex,
//                                                                   );

//                                                               return GestureDetector(
//                                                                 onTap: () {
//                                                                   _toggleItemSelection(
//                                                                     serialNo,
//                                                                     invoiceIndex,
//                                                                     itemIndex,
//                                                                   );
//                                                                 },
//                                                                 child: Card(
//                                                                   margin:
//                                                                       const EdgeInsets.symmetric(
//                                                                         vertical:
//                                                                             4,
//                                                                       ),
//                                                                   color:
//                                                                       isSelected
//                                                                       ? Colors
//                                                                             .orange[50]
//                                                                       : Colors
//                                                                             .white,
//                                                                   elevation:
//                                                                       isSelected
//                                                                       ? 2
//                                                                       : 0,
//                                                                   child: ListTile(
//                                                                     dense: true,
//                                                                     leading:
//                                                                         isSelected
//                                                                         ? const Icon(
//                                                                             Icons.check_circle,
//                                                                             color:
//                                                                                 Colors.orange,
//                                                                           )
//                                                                         : const Icon(
//                                                                             Icons.radio_button_unchecked,
//                                                                             color:
//                                                                                 Colors.grey,
//                                                                           ),
//                                                                     title: Text(
//                                                                       item['itemDes'] ??
//                                                                           'N/A',
//                                                                       style: TextStyle(
//                                                                         fontSize:
//                                                                             14,
//                                                                         fontWeight:
//                                                                             FontWeight.w600,
//                                                                         color:
//                                                                             isSelected
//                                                                             ? Colors.orange
//                                                                             : Colors.black,
//                                                                       ),
//                                                                     ),
//                                                                     subtitle: Column(
//                                                                       crossAxisAlignment:
//                                                                           CrossAxisAlignment
//                                                                               .start,
//                                                                       children: [
//                                                                         Text(
//                                                                           'Code: ${item['item'] ?? 'N/A'}',
//                                                                           style: const TextStyle(
//                                                                             fontSize:
//                                                                                 12,
//                                                                           ),
//                                                                         ),
//                                                                         Text(
//                                                                           'Qty: ${item['itemQty'] ?? '0'} | Rate: ${item['rate'] ?? '0'}',
//                                                                           style: const TextStyle(
//                                                                             fontSize:
//                                                                                 12,
//                                                                           ),
//                                                                         ),
//                                                                       ],
//                                                                     ),
//                                                                     trailing: Column(
//                                                                       mainAxisSize:
//                                                                           MainAxisSize
//                                                                               .min,
//                                                                       crossAxisAlignment:
//                                                                           CrossAxisAlignment
//                                                                               .end,
//                                                                       children: [
//                                                                         Text(
//                                                                           '${item['case_txt'] != '0' ? 'Cases: ${item['case_txt']}' : 'Units: ${item['unit_txt']}'}',
//                                                                           style: const TextStyle(
//                                                                             fontWeight:
//                                                                                 FontWeight.bold,
//                                                                             fontSize:
//                                                                                 12,
//                                                                           ),
//                                                                         ),
//                                                                         Text(
//                                                                           '${item['itemValue'] ?? '0'}',
//                                                                           style: TextStyle(
//                                                                             fontSize:
//                                                                                 12,
//                                                                             color:
//                                                                                 isSelected
//                                                                                 ? Colors.orange
//                                                                                 : Colors.green,
//                                                                           ),
//                                                                         ),
//                                                                       ],
//                                                                     ),
//                                                                   ),
//                                                                 ),
//                                                               );
//                                                             }),
//                                                           ],
//                                                         ),
//                                                       ),

//                                                       // Confirm Button at the bottom of dropdown
//                                                       Container(
//                                                         padding:
//                                                             const EdgeInsets.all(
//                                                               12.0,
//                                                             ),
//                                                         decoration: BoxDecoration(
//                                                           color:
//                                                               Colors.grey[100],
//                                                           border: Border(
//                                                             top: BorderSide(
//                                                               color: Colors
//                                                                   .grey[300]!,
//                                                             ),
//                                                           ),
//                                                         ),
//                                                         child: SizedBox(
//                                                           width:
//                                                               double.infinity,
//                                                           child: ElevatedButton.icon(
//                                                             onPressed:
//                                                                 _isSubmitting
//                                                                 ? null
//                                                                 : () => _showConfirmationDialog(
//                                                                     serialNo,
//                                                                     invoiceIndex,
//                                                                     invoice,
//                                                                     items,
//                                                                   ),
//                                                             style: ElevatedButton.styleFrom(
//                                                               backgroundColor:
//                                                                   Colors.green,
//                                                               foregroundColor:
//                                                                   Colors.white,
//                                                               padding:
//                                                                   const EdgeInsets.symmetric(
//                                                                     vertical:
//                                                                         12,
//                                                                   ),
//                                                               shape: RoundedRectangleBorder(
//                                                                 borderRadius:
//                                                                     BorderRadius.circular(
//                                                                       8,
//                                                                     ),
//                                                               ),
//                                                             ),
//                                                             icon: const Icon(
//                                                               Icons
//                                                                   .check_circle,
//                                                             ),
//                                                             label: _isSubmitting
//                                                                 ? const SizedBox(
//                                                                     width: 20,
//                                                                     height: 20,
//                                                                     child: CircularProgressIndicator(
//                                                                       strokeWidth:
//                                                                           2,
//                                                                       valueColor:
//                                                                           AlwaysStoppedAnimation<
//                                                                             Color
//                                                                           >(
//                                                                             Colors.white,
//                                                                           ),
//                                                                     ),
//                                                                   )
//                                                                 : const Text(
//                                                                     'Confirm Invoice Delivery',
//                                                                     style: TextStyle(
//                                                                       fontSize:
//                                                                           16,
//                                                                       fontWeight:
//                                                                           FontWeight
//                                                                               .bold,
//                                                                     ),
//                                                                   ),
//                                                           ),
//                                                         ),
//                                                       ),
//                                                     ],
//                                                   ),
//                                               ],
//                                             ),
//                                           );
//                                         }),
//                                       ],
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             );
//                           },
//                         ),
//                       ),
//               ),
//             ],
//           ),

//           // Loading Overlay
//           if (_isSubmitting)
//             Container(
//               color: Colors.black54,
//               child: const Center(child: CircularProgressIndicator()),
//             ),
//         ],
//       ),
//     );
//   }
// }

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class DeliveryScreen extends StatefulWidget {
  @override
  _DeliveryScreenState createState() => _DeliveryScreenState();
}

class _DeliveryScreenState extends State<DeliveryScreen> {
  List<dynamic> loadingSheets = [];
  List<dynamic> filteredLoadingSheets = [];
  bool isLoading = true;
  String? errorMessage;
  late DateTime selectedDate;
  TextEditingController dateController = TextEditingController();
  TextEditingController searchController = TextEditingController();
  final DateFormat apiDateFormat = DateFormat('yyyy-MM-dd');
  final FlutterSecureStorage secureStorage = const FlutterSecureStorage();

  // Invoice confirmation state
  Map<String, Map<int, bool>> _invoiceConfirmed = {};
  Map<String, Map<int, Map<String, dynamic>>> _invoiceDetails = {};
  bool _isSubmitting = false;

  // Track which dropdown is currently open (loadingSheetSerialNo -> invoiceIndex)
  Map<String, int?> _openDropdowns = {};

  // Track selected items for return (loadingSheetSerialNo -> invoiceIndex -> List<itemIndex>)
  Map<String, Map<int, List<int>>> _selectedReturnItems = {};

  // Track modified quantities for return items (loadingSheetSerialNo -> invoiceIndex -> itemIndex -> modifiedQty)
  Map<String, Map<int, Map<int, Map<String, dynamic>>>> _modifiedReturnItems =
      {};

  // Helper method to format quantity display (remove .0 for whole numbers)
  String _formatQuantity(String quantity) {
    final numValue = double.tryParse(quantity) ?? 0.0;
    if (numValue % 1 == 0) {
      return numValue.toInt().toString();
    } else {
      return numValue.toString();
    }
  }

  @override
  void initState() {
    super.initState();
    selectedDate = DateTime.now();
    dateController.text = apiDateFormat.format(selectedDate);
    searchController.addListener(_filterLoadingSheets);
    _fetchLoadingSheets();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void _filterLoadingSheets() {
    String query = searchController.text.toLowerCase();
    setState(() {
      filteredLoadingSheets = loadingSheets.where((sheet) {
        String serialNo = sheet['serialNo']?.toString().toLowerCase() ?? '';
        String cusName = sheet['cusName']?.toString().toLowerCase() ?? '';
        return serialNo.contains(query) || cusName.contains(query);
      }).toList();
    });
  }

  Future<void> _fetchLoadingSheets() async {
    try {
      final token1 = await secureStorage.read(key: 'token1');
      final token2 = await secureStorage.read(key: 'token2');

      if (token1 == null || token2 == null) {
        setState(() {
          isLoading = false;
          errorMessage = 'Authentication tokens not found';
        });
        return;
      }

      setState(() {
        isLoading = true;
        errorMessage = null;
      });

      final response = await http.post(
        Uri.parse('https://208.117.85.251/main_api/Api/viewLoadingSheets'),
        headers: {
          'api-key': token2,
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token1',
        },
        body: jsonEncode({'tokenX': token1}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['result'] == 'success') {
          setState(() {
            loadingSheets = data['LoadingSheets'] ?? [];
            filteredLoadingSheets = loadingSheets;
            isLoading = false;
          });
        } else {
          setState(() {
            isLoading = false;
            errorMessage = data['message'] ?? 'Failed to load loading sheets';
          });
        }
      } else {
        setState(() {
          isLoading = false;
          errorMessage = 'No Delivery loading sheets found';
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
        errorMessage = 'Error: ${e.toString()}';
      });
    }
  }

  void _toggleDropdown(String loadingSheetSerialNo, int invoiceIndex) {
    setState(() {
      final currentOpenIndex = _openDropdowns[loadingSheetSerialNo];

      if (currentOpenIndex == invoiceIndex) {
        // Close the currently open dropdown
        _openDropdowns[loadingSheetSerialNo] = null;
      } else {
        // Close any open dropdown and open the new one
        _openDropdowns[loadingSheetSerialNo] = invoiceIndex;
      }
    });
  }

  bool _isDropdownOpen(String loadingSheetSerialNo, int invoiceIndex) {
    return _openDropdowns[loadingSheetSerialNo] == invoiceIndex;
  }

  void _closeAllDropdowns(String loadingSheetSerialNo) {
    setState(() {
      _openDropdowns[loadingSheetSerialNo] = null;
    });
  }

  void _toggleItemSelection(
    String loadingSheetSerialNo,
    int invoiceIndex,
    int itemIndex,
  ) {
    setState(() {
      if (!_selectedReturnItems.containsKey(loadingSheetSerialNo)) {
        _selectedReturnItems[loadingSheetSerialNo] = {};
      }
      if (!_selectedReturnItems[loadingSheetSerialNo]!.containsKey(
        invoiceIndex,
      )) {
        _selectedReturnItems[loadingSheetSerialNo]![invoiceIndex] = [];
      }

      final selectedItems =
          _selectedReturnItems[loadingSheetSerialNo]![invoiceIndex]!;

      if (selectedItems.contains(itemIndex)) {
        selectedItems.remove(itemIndex);
        // Also clear modifications when unselecting
        _clearItemModifications(loadingSheetSerialNo, invoiceIndex, itemIndex);
      } else {
        selectedItems.add(itemIndex);
      }
    });
  }

  bool _isItemSelected(
    String loadingSheetSerialNo,
    int invoiceIndex,
    int itemIndex,
  ) {
    return _selectedReturnItems[loadingSheetSerialNo]?[invoiceIndex]?.contains(
          itemIndex,
        ) ??
        false;
  }

  void _modifyItemQuantity(
    String loadingSheetSerialNo,
    int invoiceIndex,
    int itemIndex,
    Map<String, dynamic> item,
    String newValue,
  ) {
    setState(() {
      if (!_modifiedReturnItems.containsKey(loadingSheetSerialNo)) {
        _modifiedReturnItems[loadingSheetSerialNo] = {};
      }
      if (!_modifiedReturnItems[loadingSheetSerialNo]!.containsKey(
        invoiceIndex,
      )) {
        _modifiedReturnItems[loadingSheetSerialNo]![invoiceIndex] = {};
      }
      if (!_modifiedReturnItems[loadingSheetSerialNo]![invoiceIndex]!
          .containsKey(itemIndex)) {
        // Initialize with original values
        _modifiedReturnItems[loadingSheetSerialNo]![invoiceIndex]![itemIndex] =
            {
              'originalItem': Map<String, dynamic>.from(item),
              'modifiedItemQty': item['itemQty'] ?? '0',
              'modifiedItemValue': item['itemValue'] ?? '0',
            };
      }

      // Update the quantity - only if it's a valid number
      if (newValue.isEmpty) {
        newValue = '0';
      } else {
        // Parse the input to handle decimal numbers properly
        final parsedValue = double.tryParse(newValue) ?? 0.0;
        newValue = parsedValue.toString();
      }

      _modifiedReturnItems[loadingSheetSerialNo]![invoiceIndex]![itemIndex]!['modifiedItemQty'] =
          newValue;

      // Recalculate item value
      _recalculateItemValue(loadingSheetSerialNo, invoiceIndex, itemIndex);
    });
  }

  void _recalculateItemValue(
    String loadingSheetSerialNo,
    int invoiceIndex,
    int itemIndex,
  ) {
    final modifiedItem =
        _modifiedReturnItems[loadingSheetSerialNo]?[invoiceIndex]?[itemIndex];
    if (modifiedItem != null) {
      final originalItem = modifiedItem['originalItem'];
      final rate =
          double.tryParse(originalItem['rate']?.replaceAll(',', '') ?? '0') ??
          0.0;
      final qty =
          double.tryParse(modifiedItem['modifiedItemQty'] ?? '0') ?? 0.0;

      // Calculate new value
      final newValue = qty * rate;

      modifiedItem['modifiedItemValue'] = newValue.toStringAsFixed(2);
    }
  }

  Map<String, dynamic>? _getModifiedItem(
    String loadingSheetSerialNo,
    int invoiceIndex,
    int itemIndex,
  ) {
    return _modifiedReturnItems[loadingSheetSerialNo]?[invoiceIndex]?[itemIndex];
  }

  bool _isItemModified(
    String loadingSheetSerialNo,
    int invoiceIndex,
    int itemIndex,
  ) {
    return _modifiedReturnItems.containsKey(loadingSheetSerialNo) &&
        _modifiedReturnItems[loadingSheetSerialNo]!.containsKey(invoiceIndex) &&
        _modifiedReturnItems[loadingSheetSerialNo]![invoiceIndex]!.containsKey(
          itemIndex,
        );
  }

  void _resetItemQuantity(
    String loadingSheetSerialNo,
    int invoiceIndex,
    int itemIndex,
  ) {
    setState(() {
      if (_modifiedReturnItems.containsKey(loadingSheetSerialNo) &&
          _modifiedReturnItems[loadingSheetSerialNo]!.containsKey(
            invoiceIndex,
          ) &&
          _modifiedReturnItems[loadingSheetSerialNo]![invoiceIndex]!
              .containsKey(itemIndex)) {
        _modifiedReturnItems[loadingSheetSerialNo]![invoiceIndex]!.remove(
          itemIndex,
        );
      }
    });
  }

  void _clearItemModifications(
    String loadingSheetSerialNo,
    int invoiceIndex,
    int itemIndex,
  ) {
    setState(() {
      if (_modifiedReturnItems.containsKey(loadingSheetSerialNo) &&
          _modifiedReturnItems[loadingSheetSerialNo]!.containsKey(
            invoiceIndex,
          ) &&
          _modifiedReturnItems[loadingSheetSerialNo]![invoiceIndex]!
              .containsKey(itemIndex)) {
        _modifiedReturnItems[loadingSheetSerialNo]![invoiceIndex]!.remove(
          itemIndex,
        );
      }
    });
  }

  double _calculateReturnAmount(
    String loadingSheetSerialNo,
    int invoiceIndex,
    List<dynamic> items,
  ) {
    double total = 0.0;
    final selectedIndices =
        _selectedReturnItems[loadingSheetSerialNo]?[invoiceIndex] ?? [];

    for (int index in selectedIndices) {
      if (index < items.length) {
        final item = items[index];
        final isModified = _isItemModified(
          loadingSheetSerialNo,
          invoiceIndex,
          index,
        );

        if (isModified) {
          final modifiedItem = _getModifiedItem(
            loadingSheetSerialNo,
            invoiceIndex,
            index,
          );
          final value =
              double.tryParse(
                modifiedItem!['modifiedItemValue']?.replaceAll(',', '') ?? '0',
              ) ??
              0.0;
          total += value;
        } else {
          final value =
              double.tryParse(item['itemValue']?.replaceAll(',', '') ?? '0') ??
              0.0;
          total += value;
        }
      }
    }

    return total;
  }

  void _clearSelectedItems(String loadingSheetSerialNo, int invoiceIndex) {
    setState(() {
      if (_selectedReturnItems.containsKey(loadingSheetSerialNo) &&
          _selectedReturnItems[loadingSheetSerialNo]!.containsKey(
            invoiceIndex,
          )) {
        _selectedReturnItems[loadingSheetSerialNo]![invoiceIndex]!.clear();
      }

      // Also clear modified quantities
      if (_modifiedReturnItems.containsKey(loadingSheetSerialNo) &&
          _modifiedReturnItems[loadingSheetSerialNo]!.containsKey(
            invoiceIndex,
          )) {
        _modifiedReturnItems[loadingSheetSerialNo]![invoiceIndex]!.clear();
      }
    });
  }

  // Validate if entered quantity is not higher than available quantity
  bool _isQuantityValid(String enteredQty, String availableQty) {
    final entered = double.tryParse(enteredQty) ?? 0.0;
    final available = double.tryParse(availableQty) ?? 0.0;
    return entered <= available;
  }

  void _showConfirmationDialog(
    String loadingSheetSerialNo,
    int index,
    Map<String, dynamic> invoice,
    List<dynamic> items,
  ) {
    final currentDetails =
        _invoiceDetails[loadingSheetSerialNo]?[index] ??
        {'deliveryDate': DateTime.now(), 'status': 'Delivered', 'message': ''};

    showDialog(
      context: context,
      builder: (BuildContext context) {
        DateTime selectedDate = currentDetails['deliveryDate'];
        String selectedStatus = currentDetails['status'];
        String message = currentDetails['message'];
        final returnAmount = _calculateReturnAmount(
          loadingSheetSerialNo,
          index,
          items,
        );
        final selectedItemsCount =
            _selectedReturnItems[loadingSheetSerialNo]?[index]?.length ?? 0;

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text(
                'Confirm Invoice Delivery',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Invoice: ${invoice['invSerial'] ?? 'N/A'}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Selected Items Summary
                    if (selectedStatus != 'Delivered' && selectedItemsCount > 0)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.orange[50],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.orange),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Return Items Summary:',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.orange,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Selected Items: $selectedItemsCount',
                              style: const TextStyle(fontSize: 14),
                            ),
                            Text(
                              'Return Amount: ${returnAmount.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (selectedStatus != 'Delivered' && selectedItemsCount > 0)
                      const SizedBox(height: 16),

                    // Delivery Date
                    const Text(
                      'Delivery Date:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () async {
                        final DateTime? picked = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime(2000),
                          lastDate: DateTime.now(),
                        );
                        if (picked != null && picked != selectedDate) {
                          setDialogState(() {
                            selectedDate = picked;
                          });
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              DateFormat('yyyy-MM-dd').format(selectedDate),
                              style: const TextStyle(fontSize: 16),
                            ),
                            const Icon(Icons.calendar_today, size: 20),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Status Dropdown
                    const Text(
                      'Delivery Status:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: DropdownButton<String>(
                        value: selectedStatus,
                        isExpanded: true,
                        underline: const SizedBox(),
                        items: const [
                          DropdownMenuItem(
                            value: 'Delivered',
                            child: Text('Delivered'),
                          ),
                          DropdownMenuItem(
                            value: 'Half Return',
                            child: Text('Half Return'),
                          ),
                          DropdownMenuItem(
                            value: 'Full Return',
                            child: Text('Full Return'),
                          ),
                        ],
                        onChanged: (String? newValue) {
                          setDialogState(() {
                            selectedStatus = newValue!;
                          });
                        },
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Message Text Field
                    const Text(
                      'Message (Optional):',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: 'Enter any additional notes...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                        contentPadding: const EdgeInsets.all(12),
                      ),
                      onChanged: (value) {
                        message = value;
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    Navigator.of(context).pop();
                    await _saveInvoiceDetailsAndConfirm(
                      loadingSheetSerialNo,
                      index,
                      invoice,
                      selectedDate,
                      selectedStatus,
                      message,
                      items,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Confirm'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _saveInvoiceDetailsAndConfirm(
    String loadingSheetSerialNo,
    int index,
    Map<String, dynamic> invoice,
    DateTime date,
    String status,
    String message,
    List<dynamic> items,
  ) async {
    setState(() {
      _isSubmitting = true;
    });

    try {
      // Prepare return items data - USING MODIFIED QUANTITIES
      final List<Map<String, dynamic>> returnItems = [];
      double returnAmount = 0.0;

      final selectedIndices =
          _selectedReturnItems[loadingSheetSerialNo]?[index] ?? [];

      for (int itemIndex in selectedIndices) {
        if (itemIndex < items.length) {
          final item = items[itemIndex];
          final isModified = _isItemModified(
            loadingSheetSerialNo,
            index,
            itemIndex,
          );
          final modifiedItem = _getModifiedItem(
            loadingSheetSerialNo,
            index,
            itemIndex,
          );

          // Use modified values if available, otherwise use original
          final itemQty = isModified
              ? modifiedItem!['modifiedItemQty']
              : item['itemQty'] ?? '0';
          final itemValue = isModified
              ? modifiedItem!['modifiedItemValue']
              : item['itemValue'] ?? '0';

          returnItems.add({
            "itemCode": item['item'] ?? '',
            "itemDes": item['itemDes'] ?? '',
            "unit_txt": "0", // Set to 0 since we're using only quantity
            "case_txt": "0", // Set to 0 since we're using only quantity
            "itemQty": itemQty,
            "rate": item['rate'] ?? '0',
            "itemValue": itemValue,
            "batchList": item['batchList'] ?? '',
          });

          final value =
              double.tryParse(itemValue.replaceAll(',', '') ?? '0') ?? 0.0;
          returnAmount += value;
        }
      }

      // Format return amount without commas for API
      final formattedReturnAmount = returnAmount.toStringAsFixed(2);

      // Prepare the invoice data based on status - FIXED STRUCTURE
      final Map<String, dynamic> invoiceData = {
        "invoiceNo": invoice['invSerial'] ?? '',
        "customer": invoice['cusName'] ?? '',
        "loadingStatus": status,
        "currentDate": DateFormat('yyyy-MM-dd').format(DateTime.now()),
        "returnReason": message,
      };

      // Add return-specific fields only for return statuses
      if (status != 'Delivered') {
        invoiceData["returnAmount"] = formattedReturnAmount;
        invoiceData["returnDate"] = DateFormat('yyyy-MM-dd').format(date);
        invoiceData["returnItems"] = returnItems;
      } else {
        // For delivered status, ensure these fields are present but empty
        invoiceData["returnAmount"] = "0.00";
        invoiceData["returnDate"] = "";
        invoiceData["returnItems"] = [];
      }

      // Prepare the final API data with tokenX at root level
      final token1 = await secureStorage.read(key: 'token1') ?? '';
      final apiData = {
        "tokenX": token1,
        "deliveredInvoices": [
          invoiceData,
        ], // Keep as array even for single invoice
      };

      print('=== SENDING API DATA ===');
      print(jsonEncode(apiData));
      print('========================');

      // Call API to save data
      final bool apiSuccess = await _saveToDatabase(apiData);

      if (apiSuccess) {
        // Save details locally only after successful API call
        setState(() {
          if (!_invoiceDetails.containsKey(loadingSheetSerialNo)) {
            _invoiceDetails[loadingSheetSerialNo] = {};
          }
          if (!_invoiceConfirmed.containsKey(loadingSheetSerialNo)) {
            _invoiceConfirmed[loadingSheetSerialNo] = {};
          }

          _invoiceDetails[loadingSheetSerialNo]![index] = {
            'deliveryDate': date,
            'status': status,
            'message': message,
            'returnAmount': returnAmount,
            'returnItemsCount': returnItems.length,
          };
          _invoiceConfirmed[loadingSheetSerialNo]![index] = true;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Delivery confirmed successfully!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );

        // Clear selected items and close the dropdown after confirmation
        _clearSelectedItems(loadingSheetSerialNo, index);
        _closeAllDropdowns(loadingSheetSerialNo);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to save delivery. Please try again.'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      print('=== ERROR IN _saveInvoiceDetailsAndConfirm ===');
      print(e.toString());
      print('=============================================');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    } finally {
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  Future<bool> _saveToDatabase(Map<String, dynamic> data) async {
    try {
      final token2 = await secureStorage.read(key: 'token2');

      if (token2 == null) {
        print('=== API ERROR: token2 is null ===');
        return false;
      }

      // Add timeout to the request
      final client = http.Client();
      final response = await client
          .post(
            Uri.parse('https://208.117.85.251/main_api/Api/saveLoadingSheet'),
            headers: {
              'api-key': token2,
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(data),
          )
          .timeout(const Duration(seconds: 30));

      print('=== API RESPONSE ===');
      print('Status Code: ${response.statusCode}');
      print('Response Body: "${response.body}"');
      print('Response Body Length: ${response.body.length}');
      print('Response Body Trimmed Length: ${response.body.trim().length}');
      print('Is Body Empty: ${response.body.isEmpty}');
      print('====================');

      // Handle the response
      if (response.statusCode == 200) {
        final trimmedBody = response.body.trim();

        // Check if response body is empty or just whitespace
        if (trimmedBody.isEmpty) {
          print('=== SUCCESS: Empty response with 200 status ===');
          return true;
        }

        // Try to parse as JSON if there's content
        try {
          final responseData = jsonDecode(trimmedBody);
          print('=== PARSED RESPONSE DATA ===');
          print(responseData);
          print('============================');

          // Check for various success indicators
          if (responseData['result'] == 'success' ||
              responseData['status'] == 'success' ||
              responseData['success'] == true) {
            return true;
          } else if (responseData['message'] != null) {
            final message = responseData['message'].toString().toLowerCase();
            if (message.contains('success') ||
                message.contains('saved') ||
                message.contains('updated') ||
                message.contains('delivered')) {
              return true;
            }
          }

          print('=== API RESPONSE INDICATES FAILURE ===');
          print('Response: $responseData');
          return false;
        } catch (e) {
          print('=== JSON PARSE ERROR BUT STATUS 200 ===');
          print('Error: $e');
          print('Assuming success due to 200 status code');
          return true;
        }
      } else {
        print('=== API ERROR: Status Code ${response.statusCode} ===');
        print('Response: ${response.body}');
        return false;
      }
    } catch (e) {
      print('=== NETWORK EXCEPTION ===');
      print(e.toString());
      print('=========================');
      return false;
    }
  }

  void _viewInvoiceDetails(
    String loadingSheetSerialNo,
    int index,
    Map<String, dynamic> invoice,
  ) {
    final details = _invoiceDetails[loadingSheetSerialNo]?[index];

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            'Invoice Details',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Invoice: ${invoice['invSerial'] ?? 'N/A'}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 12),
                if (details != null) ...[
                  _buildDetailRow(
                    'Delivery Date:',
                    DateFormat('yyyy-MM-dd').format(details['deliveryDate']),
                  ),
                  _buildDetailRow('Status:', details['status']),
                  if (details['returnAmount'] != null &&
                      details['returnAmount'] > 0)
                    _buildDetailRow(
                      'Return Amount:',
                      details['returnAmount'].toStringAsFixed(2),
                    ),
                  if (details['returnItemsCount'] != null &&
                      details['returnItemsCount'] > 0)
                    _buildDetailRow(
                      'Return Items:',
                      details['returnItemsCount'].toString(),
                    ),
                  if (details['message'] != null &&
                      details['message'].isNotEmpty)
                    _buildDetailRow('Message:', details['message']),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(width: 8),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  int _calculateTotalInvoices(Map<String, dynamic> loadingSheet) {
    return loadingSheet['invoices'] != null && loadingSheet['invoices'] is List
        ? loadingSheet['invoices'].length
        : 0;
  }

  int _calculateConfirmedInvoices(String serialNo) {
    final confirmed = _invoiceConfirmed[serialNo];
    if (confirmed == null) return 0;
    return confirmed.values.where((confirmed) => confirmed).length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Delivery Loading Sheets',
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
      ),
      body: Stack(
        children: [
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextField(
                  controller: searchController,
                  decoration: InputDecoration(
                    hintText: 'Search by serial no...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : errorMessage != null
                    ? Center(child: Text(errorMessage!))
                    : filteredLoadingSheets.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.local_shipping,
                              size: 50,
                              color: Colors.grey,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              searchController.text.isEmpty
                                  ? 'No loading sheets found'
                                  : 'No loading sheets matching "${searchController.text}"',
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _fetchLoadingSheets,
                        child: ListView.builder(
                          itemCount: filteredLoadingSheets.length,
                          itemBuilder: (context, index) {
                            final loadingSheet = filteredLoadingSheets[index];
                            final serialNo = loadingSheet['serialNo'] ?? 'N/A';
                            final id = loadingSheet['id'] ?? 'N/A';
                            final bags = loadingSheet['bags'] ?? '0';
                            final boxes = loadingSheet['boxes'] ?? '0';
                            final totalInvoices = _calculateTotalInvoices(
                              loadingSheet,
                            );
                            final confirmedInvoices =
                                _calculateConfirmedInvoices(serialNo);
                            final invoices = loadingSheet['invoices'] ?? [];

                            return Card(
                              margin: const EdgeInsets.all(8),
                              elevation: 2,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Loading Sheet Header
                                  Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: Colors.blue[50],
                                      borderRadius: const BorderRadius.only(
                                        topLeft: Radius.circular(4),
                                        topRight: Radius.circular(4),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.local_shipping,
                                          color: Color.fromARGB(
                                            255,
                                            13,
                                            57,
                                            94,
                                          ),
                                          size: 40,
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'Serial No: $serialNo',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 16,
                                                  color: Colors.blue,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                'ID: $id',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                'Bags: $bags, Boxes: $boxes',
                                                style: const TextStyle(
                                                  color: Colors.grey,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Text(
                                                    'Total Invoices: $totalInvoices',
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Colors.green,
                                                    ),
                                                  ),
                                                  if (confirmedInvoices > 0)
                                                    Text(
                                                      'Confirmed: $confirmedInvoices/$totalInvoices',
                                                      style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color: Colors.green,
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

                                  // Invoices List
                                  Padding(
                                    padding: const EdgeInsets.all(16.0),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Invoices:',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                            color: Colors.blue,
                                          ),
                                        ),
                                        const SizedBox(height: 12),

                                        ...invoices.asMap().entries.map((
                                          entry,
                                        ) {
                                          final invoiceIndex = entry.key;
                                          final invoice = entry.value;
                                          final items = invoice['items'] ?? [];
                                          final isConfirmed =
                                              _invoiceConfirmed[serialNo]?[invoiceIndex] ==
                                              true;
                                          final details =
                                              _invoiceDetails[serialNo]?[invoiceIndex];
                                          final isDropdownOpen =
                                              _isDropdownOpen(
                                                serialNo,
                                                invoiceIndex,
                                              );
                                          final selectedItemsCount =
                                              _selectedReturnItems[serialNo]?[invoiceIndex]
                                                  ?.length ??
                                              0;
                                          final returnAmount =
                                              _calculateReturnAmount(
                                                serialNo,
                                                invoiceIndex,
                                                items,
                                              );

                                          return Card(
                                            margin: const EdgeInsets.only(
                                              bottom: 12,
                                            ),
                                            elevation: 1,
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                // Invoice Header - Make entire header clickable
                                                GestureDetector(
                                                  onTap: !isConfirmed
                                                      ? () {
                                                          _toggleDropdown(
                                                            serialNo,
                                                            invoiceIndex,
                                                          );
                                                        }
                                                      : null,
                                                  child: Container(
                                                    padding:
                                                        const EdgeInsets.all(
                                                          12,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: isConfirmed
                                                          ? Colors.green[50]
                                                          : Colors.grey[50],
                                                      border: Border(
                                                        bottom: BorderSide(
                                                          color:
                                                              Colors.grey[300]!,
                                                        ),
                                                      ),
                                                    ),
                                                    child: Row(
                                                      children: [
                                                        Icon(
                                                          Icons.receipt,
                                                          color: isConfirmed
                                                              ? Colors.green
                                                              : Colors.blue,
                                                        ),
                                                        const SizedBox(
                                                          width: 12,
                                                        ),
                                                        Expanded(
                                                          child: Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: [
                                                              Text(
                                                                'Invoice: ${invoice['invSerial'] ?? 'N/A'}',
                                                                style: TextStyle(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                  color:
                                                                      isConfirmed
                                                                      ? Colors
                                                                            .green
                                                                      : Colors
                                                                            .black,
                                                                  fontSize: 16,
                                                                ),
                                                              ),
                                                              const SizedBox(
                                                                height: 4,
                                                              ),
                                                              Text(
                                                                'Customer: ${invoice['cusName'] ?? 'N/A'}',
                                                                style: const TextStyle(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w500,
                                                                ),
                                                              ),
                                                              const SizedBox(
                                                                height: 4,
                                                              ),
                                                              Text(
                                                                'Rep: ${invoice['marketing_office'] ?? 'N/A'}',
                                                                style: const TextStyle(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w500,
                                                                ),
                                                              ),
                                                              const SizedBox(
                                                                height: 2,
                                                              ),
                                                              Text(
                                                                'Date: ${invoice['invDate'] ?? 'N/A'} | Amount: ${invoice['invAmount'] ?? '0'}',
                                                                style: const TextStyle(
                                                                  fontSize: 12,
                                                                  color: Colors
                                                                      .grey,
                                                                ),
                                                              ),
                                                              if (isConfirmed &&
                                                                  details !=
                                                                      null)
                                                                Column(
                                                                  crossAxisAlignment:
                                                                      CrossAxisAlignment
                                                                          .start,
                                                                  children: [
                                                                    const SizedBox(
                                                                      height: 4,
                                                                    ),
                                                                    Text(
                                                                      'Status: ${details['status']}',
                                                                      style: const TextStyle(
                                                                        fontWeight:
                                                                            FontWeight.bold,
                                                                        color: Colors
                                                                            .blue,
                                                                      ),
                                                                    ),
                                                                    if (details['returnItemsCount'] !=
                                                                            null &&
                                                                        details['returnItemsCount'] >
                                                                            0)
                                                                      Text(
                                                                        'Return Items: ${details['returnItemsCount']} | Amount: ${details['returnAmount']?.toStringAsFixed(2) ?? '0'}',
                                                                        style: const TextStyle(
                                                                          fontSize:
                                                                              12,
                                                                          color:
                                                                              Colors.orange,
                                                                        ),
                                                                      ),
                                                                  ],
                                                                ),
                                                            ],
                                                          ),
                                                        ),
                                                        if (isConfirmed)
                                                          IconButton(
                                                            icon: const Icon(
                                                              Icons.info,
                                                              size: 20,
                                                            ),
                                                            onPressed: () =>
                                                                _viewInvoiceDetails(
                                                                  serialNo,
                                                                  invoiceIndex,
                                                                  invoice,
                                                                ),
                                                            color: Colors.blue,
                                                          ),
                                                        if (isConfirmed)
                                                          const Icon(
                                                            Icons.check_circle,
                                                            color: Colors.green,
                                                          ),
                                                        // Dropdown toggle button - still show for visual indication
                                                        if (!isConfirmed)
                                                          Icon(
                                                            isDropdownOpen
                                                                ? Icons
                                                                      .expand_less
                                                                : Icons
                                                                      .expand_more,
                                                            color: Colors.blue,
                                                          ),
                                                      ],
                                                    ),
                                                  ),
                                                ),

                                                // Items Dropdown Section (only show if not confirmed and dropdown is open)
                                                if (!isConfirmed &&
                                                    isDropdownOpen)
                                                  Column(
                                                    children: [
                                                      // Selected Items Summary
                                                      if (selectedItemsCount >
                                                          0)
                                                        Container(
                                                          padding:
                                                              const EdgeInsets.all(
                                                                12,
                                                              ),
                                                          decoration: BoxDecoration(
                                                            color: Colors
                                                                .orange[50],
                                                            border: Border(
                                                              bottom: BorderSide(
                                                                color: Colors
                                                                    .orange[300]!,
                                                              ),
                                                            ),
                                                          ),
                                                          child: Row(
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .spaceBetween,
                                                            children: [
                                                              Text(
                                                                'Selected for return: \n$selectedItemsCount items',
                                                                style: const TextStyle(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                  color: Colors
                                                                      .orange,
                                                                ),
                                                              ),
                                                              Text(
                                                                'Amount: \n${returnAmount.toStringAsFixed(2)}',
                                                                style: const TextStyle(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                  color: Colors
                                                                      .orange,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),

                                                      // Items List
                                                      Padding(
                                                        padding:
                                                            const EdgeInsets.all(
                                                              12.0,
                                                            ),
                                                        child: Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            const Text(
                                                              'Items (Tap to select for return):',
                                                              style: TextStyle(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                                fontSize: 14,
                                                              ),
                                                            ),
                                                            const SizedBox(
                                                              height: 8,
                                                            ),

                                                            ...items.asMap().entries.map((
                                                              itemEntry,
                                                            ) {
                                                              final itemIndex =
                                                                  itemEntry.key;
                                                              final item =
                                                                  itemEntry
                                                                      .value;
                                                              final isSelected =
                                                                  _isItemSelected(
                                                                    serialNo,
                                                                    invoiceIndex,
                                                                    itemIndex,
                                                                  );
                                                              final isModified =
                                                                  _isItemModified(
                                                                    serialNo,
                                                                    invoiceIndex,
                                                                    itemIndex,
                                                                  );
                                                              final modifiedItem =
                                                                  _getModifiedItem(
                                                                    serialNo,
                                                                    invoiceIndex,
                                                                    itemIndex,
                                                                  );

                                                              // Use modified values if available, otherwise use original - FORMAT QUANTITIES
                                                              final displayQty =
                                                                  _formatQuantity(
                                                                    isModified
                                                                        ? modifiedItem!['modifiedItemQty']
                                                                        : item['itemQty'] ??
                                                                              '0',
                                                                  );
                                                              final displayValue =
                                                                  isModified
                                                                  ? modifiedItem!['modifiedItemValue']
                                                                  : item['itemValue'] ??
                                                                        '0';
                                                              final originalQty =
                                                                  _formatQuantity(
                                                                    item['itemQty'] ??
                                                                        '0',
                                                                  );
                                                              final isQtyValid =
                                                                  _isQuantityValid(
                                                                    displayQty,
                                                                    originalQty,
                                                                  );

                                                              return Card(
                                                                margin:
                                                                    const EdgeInsets.symmetric(
                                                                      vertical:
                                                                          4,
                                                                    ),
                                                                color:
                                                                    isSelected
                                                                    ? Colors
                                                                          .orange[50]
                                                                    : Colors
                                                                          .white,
                                                                elevation:
                                                                    isSelected
                                                                    ? 2
                                                                    : 0,
                                                                child: Column(
                                                                  children: [
                                                                    // Item header (selectable)
                                                                    GestureDetector(
                                                                      onTap: () {
                                                                        _toggleItemSelection(
                                                                          serialNo,
                                                                          invoiceIndex,
                                                                          itemIndex,
                                                                        );
                                                                      },
                                                                      child: ListTile(
                                                                        dense:
                                                                            true,
                                                                        leading:
                                                                            isSelected
                                                                            ? const Icon(
                                                                                Icons.check_circle,
                                                                                color: Colors.orange,
                                                                              )
                                                                            : const Icon(
                                                                                Icons.radio_button_unchecked,
                                                                                color: Colors.grey,
                                                                              ),
                                                                        title: Text(
                                                                          item['itemDes'] ??
                                                                              'N/A',
                                                                          style: TextStyle(
                                                                            fontSize:
                                                                                14,
                                                                            fontWeight:
                                                                                FontWeight.w600,
                                                                            color:
                                                                                isSelected
                                                                                ? Colors.orange
                                                                                : Colors.black,
                                                                          ),
                                                                        ),
                                                                        subtitle: Column(
                                                                          crossAxisAlignment:
                                                                              CrossAxisAlignment.start,
                                                                          children: [
                                                                            Text(
                                                                              'Code: ${item['item'] ?? 'N/A'}',
                                                                              style: const TextStyle(
                                                                                fontSize: 12,
                                                                              ),
                                                                            ),
                                                                            Text(
                                                                              'Available Qty: $originalQty | Rate: ${item['rate'] ?? '0'}',
                                                                              style: const TextStyle(
                                                                                fontSize: 12,
                                                                              ),
                                                                            ),
                                                                          ],
                                                                        ),
                                                                        trailing: Column(
                                                                          mainAxisSize:
                                                                              MainAxisSize.min,
                                                                          crossAxisAlignment:
                                                                              CrossAxisAlignment.end,
                                                                          children: [
                                                                            Text(
                                                                              'Qty: $displayQty',
                                                                              style: TextStyle(
                                                                                fontWeight: FontWeight.bold,
                                                                                fontSize: 12,
                                                                                color: isQtyValid
                                                                                    ? Colors.black
                                                                                    : Colors.red,
                                                                              ),
                                                                            ),
                                                                            Text(
                                                                              '$displayValue',
                                                                              style: TextStyle(
                                                                                fontSize: 12,
                                                                                color: isSelected
                                                                                    ? Colors.orange
                                                                                    : Colors.green,
                                                                              ),
                                                                            ),
                                                                            if (isModified)
                                                                              const Text(
                                                                                'Modified',
                                                                                style: TextStyle(
                                                                                  fontSize: 10,
                                                                                  color: Colors.blue,
                                                                                  fontWeight: FontWeight.bold,
                                                                                ),
                                                                              ),
                                                                          ],
                                                                        ),
                                                                      ),
                                                                    ),

                                                                    // Quantity modification section (only show if selected)
                                                                    if (isSelected)
                                                                      Container(
                                                                        padding: const EdgeInsets.symmetric(
                                                                          horizontal:
                                                                              16,
                                                                          vertical:
                                                                              8,
                                                                        ),
                                                                        decoration: BoxDecoration(
                                                                          color:
                                                                              Colors.grey[50],
                                                                          border: Border(
                                                                            top: BorderSide(
                                                                              color: Colors.grey[300]!,
                                                                            ),
                                                                          ),
                                                                        ),
                                                                        child: Column(
                                                                          crossAxisAlignment:
                                                                              CrossAxisAlignment.start,
                                                                          children: [
                                                                            const Text(
                                                                              'Modify Return Quantity:',
                                                                              style: TextStyle(
                                                                                fontSize: 12,
                                                                                fontWeight: FontWeight.bold,
                                                                                color: Colors.blue,
                                                                              ),
                                                                            ),
                                                                            const SizedBox(
                                                                              height: 8,
                                                                            ),
                                                                            Row(
                                                                              children: [
                                                                                // Quantity input
                                                                                Expanded(
                                                                                  child: Column(
                                                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                                                    children: [
                                                                                      const Text(
                                                                                        'Quantity:',
                                                                                        style: TextStyle(
                                                                                          fontSize: 12,
                                                                                        ),
                                                                                      ),
                                                                                      const SizedBox(
                                                                                        height: 4,
                                                                                      ),
                                                                                      TextFormField(
                                                                                        controller: TextEditingController(
                                                                                          text: displayQty,
                                                                                        ),
                                                                                        keyboardType: TextInputType.numberWithOptions(
                                                                                          decimal: true,
                                                                                        ),
                                                                                        decoration: InputDecoration(
                                                                                          isDense: true,
                                                                                          contentPadding: const EdgeInsets.symmetric(
                                                                                            horizontal: 8,
                                                                                            vertical: 4,
                                                                                          ),
                                                                                          border: OutlineInputBorder(
                                                                                            borderRadius: BorderRadius.circular(
                                                                                              4,
                                                                                            ),
                                                                                          ),
                                                                                          errorText: !isQtyValid
                                                                                              ? 'Cannot exceed available quantity ($originalQty)'
                                                                                              : null,
                                                                                          errorStyle: const TextStyle(
                                                                                            fontSize: 10,
                                                                                          ),
                                                                                        ),
                                                                                        onChanged:
                                                                                            (
                                                                                              value,
                                                                                            ) {
                                                                                              _modifyItemQuantity(
                                                                                                serialNo,
                                                                                                invoiceIndex,
                                                                                                itemIndex,
                                                                                                item,
                                                                                                value,
                                                                                              );
                                                                                            },
                                                                                      ),
                                                                                    ],
                                                                                  ),
                                                                                ),
                                                                                const SizedBox(
                                                                                  width: 16,
                                                                                ),
                                                                                // Value display
                                                                                Expanded(
                                                                                  child: Column(
                                                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                                                    children: [
                                                                                      const Text(
                                                                                        'Value:',
                                                                                        style: TextStyle(
                                                                                          fontSize: 12,
                                                                                        ),
                                                                                      ),
                                                                                      const SizedBox(
                                                                                        height: 4,
                                                                                      ),
                                                                                      Container(
                                                                                        padding: const EdgeInsets.symmetric(
                                                                                          horizontal: 8,
                                                                                          vertical: 4,
                                                                                        ),
                                                                                        decoration: BoxDecoration(
                                                                                          border: Border.all(
                                                                                            color: Colors.grey,
                                                                                          ),
                                                                                          borderRadius: BorderRadius.circular(
                                                                                            4,
                                                                                          ),
                                                                                        ),
                                                                                        child: Text(
                                                                                          displayValue,
                                                                                          style: TextStyle(
                                                                                            fontSize: 12,
                                                                                            fontWeight: FontWeight.bold,
                                                                                            color: isQtyValid
                                                                                                ? Colors.green
                                                                                                : Colors.red,
                                                                                          ),
                                                                                        ),
                                                                                      ),
                                                                                    ],
                                                                                  ),
                                                                                ),
                                                                              ],
                                                                            ),
                                                                            const SizedBox(
                                                                              height: 8,
                                                                            ),
                                                                            Row(
                                                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                              children: [
                                                                                Text(
                                                                                  'Available: $originalQty',
                                                                                  style: const TextStyle(
                                                                                    fontSize: 12,
                                                                                    color: Colors.grey,
                                                                                  ),
                                                                                ),
                                                                                if (isModified)
                                                                                  ElevatedButton(
                                                                                    onPressed: () {
                                                                                      _resetItemQuantity(
                                                                                        serialNo,
                                                                                        invoiceIndex,
                                                                                        itemIndex,
                                                                                      );
                                                                                    },
                                                                                    style: ElevatedButton.styleFrom(
                                                                                      backgroundColor: Colors.grey,
                                                                                      foregroundColor: Colors.white,
                                                                                      padding: const EdgeInsets.symmetric(
                                                                                        horizontal: 8,
                                                                                        vertical: 2,
                                                                                      ),
                                                                                      minimumSize: const Size(
                                                                                        0,
                                                                                        0,
                                                                                      ),
                                                                                    ),
                                                                                    child: const Text(
                                                                                      'Reset to Original',
                                                                                      style: TextStyle(
                                                                                        fontSize: 12,
                                                                                      ),
                                                                                    ),
                                                                                  ),
                                                                              ],
                                                                            ),
                                                                          ],
                                                                        ),
                                                                      ),
                                                                  ],
                                                                ),
                                                              );
                                                            }),
                                                          ],
                                                        ),
                                                      ),

                                                      // Confirm Button at the bottom of dropdown
                                                      Container(
                                                        padding:
                                                            const EdgeInsets.all(
                                                              12.0,
                                                            ),
                                                        decoration: BoxDecoration(
                                                          color:
                                                              Colors.grey[100],
                                                          border: Border(
                                                            top: BorderSide(
                                                              color: Colors
                                                                  .grey[300]!,
                                                            ),
                                                          ),
                                                        ),
                                                        child: SizedBox(
                                                          width:
                                                              double.infinity,
                                                          child: ElevatedButton.icon(
                                                            onPressed:
                                                                _isSubmitting
                                                                ? null
                                                                : () {
                                                                    // Check if any item has invalid quantity
                                                                    bool
                                                                    hasInvalidQuantity =
                                                                        false;
                                                                    for (final itemEntry
                                                                        in items
                                                                            .asMap()
                                                                            .entries) {
                                                                      final itemIndex =
                                                                          itemEntry
                                                                              .key;
                                                                      final item =
                                                                          itemEntry
                                                                              .value;
                                                                      if (_isItemSelected(
                                                                        serialNo,
                                                                        invoiceIndex,
                                                                        itemIndex,
                                                                      )) {
                                                                        final isModified = _isItemModified(
                                                                          serialNo,
                                                                          invoiceIndex,
                                                                          itemIndex,
                                                                        );
                                                                        final modifiedItem = _getModifiedItem(
                                                                          serialNo,
                                                                          invoiceIndex,
                                                                          itemIndex,
                                                                        );
                                                                        final displayQty =
                                                                            isModified
                                                                            ? modifiedItem!['modifiedItemQty']
                                                                            : item['itemQty'] ??
                                                                                  '0';
                                                                        final originalQty =
                                                                            item['itemQty'] ??
                                                                            '0';
                                                                        if (!_isQuantityValid(
                                                                          displayQty,
                                                                          originalQty,
                                                                        )) {
                                                                          hasInvalidQuantity =
                                                                              true;
                                                                          break;
                                                                        }
                                                                      }
                                                                    }

                                                                    if (hasInvalidQuantity) {
                                                                      ScaffoldMessenger.of(
                                                                        context,
                                                                      ).showSnackBar(
                                                                        const SnackBar(
                                                                          content: Text(
                                                                            'Please fix quantities that exceed available amounts',
                                                                          ),
                                                                          backgroundColor:
                                                                              Colors.red,
                                                                          duration: Duration(
                                                                            seconds:
                                                                                3,
                                                                          ),
                                                                        ),
                                                                      );
                                                                    } else {
                                                                      _showConfirmationDialog(
                                                                        serialNo,
                                                                        invoiceIndex,
                                                                        invoice,
                                                                        items,
                                                                      );
                                                                    }
                                                                  },
                                                            style: ElevatedButton.styleFrom(
                                                              backgroundColor:
                                                                  Colors.green,
                                                              foregroundColor:
                                                                  Colors.white,
                                                              padding:
                                                                  const EdgeInsets.symmetric(
                                                                    vertical:
                                                                        12,
                                                                  ),
                                                              shape: RoundedRectangleBorder(
                                                                borderRadius:
                                                                    BorderRadius.circular(
                                                                      8,
                                                                    ),
                                                              ),
                                                            ),
                                                            icon: const Icon(
                                                              Icons
                                                                  .check_circle,
                                                            ),
                                                            label: _isSubmitting
                                                                ? const SizedBox(
                                                                    width: 20,
                                                                    height: 20,
                                                                    child: CircularProgressIndicator(
                                                                      strokeWidth:
                                                                          2,
                                                                      valueColor:
                                                                          AlwaysStoppedAnimation<
                                                                            Color
                                                                          >(
                                                                            Colors.white,
                                                                          ),
                                                                    ),
                                                                  )
                                                                : const Text(
                                                                    'Confirm Invoice Delivery',
                                                                    style: TextStyle(
                                                                      fontSize:
                                                                          16,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .bold,
                                                                    ),
                                                                  ),
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                              ],
                                            ),
                                          );
                                        }),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
              ),
            ],
          ),

          // Loading Overlay
          if (_isSubmitting)
            Container(
              color: Colors.black54,
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }
}
