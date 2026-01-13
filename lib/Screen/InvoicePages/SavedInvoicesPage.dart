// import 'dart:convert';
// import 'dart:io' show Platform, File, Directory;
// import 'dart:math';

// import 'package:csv/csv.dart';
// import 'package:device_info_plus/device_info_plus.dart';
// import 'package:excel/excel.dart';
// import 'package:file_selector/file_selector.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_secure_storage/flutter_secure_storage.dart';
// import 'package:http/http.dart' as http;
// import 'package:path_provider/path_provider.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'package:sales/Screen/InvoicePage.dart';
// import 'package:sales/Screen/InvoicePages/Invoice.dart';
// import 'package:share_plus/share_plus.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// class SavedInvoicesPage extends StatefulWidget {
//   const SavedInvoicesPage({super.key});

//   @override
//   _SavedInvoicesPageState createState() => _SavedInvoicesPageState();
// }

// class _SavedInvoicesPageState extends State<SavedInvoicesPage> {
//   final _storage = const FlutterSecureStorage();
//   List<Map<String, dynamic>> _savedInvoices = [];

//   @override
//   void initState() {
//     super.initState();
//     _loadSavedInvoices();
//   }

//   Future<void> _loadSavedInvoices() async {
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     String? savedInvoicesString = prefs.getString('savedInvoices');

//     // PROPER NULL CHECKING - This is where your error is occurring
//     if (savedInvoicesString == null || savedInvoicesString.isEmpty) {
//       setState(() {
//         _savedInvoices = [];
//       });
//       return;
//     }

//     try {
//       final decoded = json.decode(savedInvoicesString);

//       // ADD THIS TYPE CHECK - Ensure it's actually a List
//       if (decoded is List) {
//         setState(() {
//           _savedInvoices = List<Map<String, dynamic>>.from(decoded);
//         });
//       } else {
//         // If it's not a List, handle it gracefully
//         print('Warning: Saved invoices is not a List, it\'s: $decoded');
//         setState(() {
//           _savedInvoices = [];
//         });
//       }
//     } catch (e) {
//       print('Error decoding invoices: $e');
//       setState(() {
//         _savedInvoices = [];
//       });
//     }
//   }

//   void _editInvoice(int index) {
//     var invoice = _savedInvoices[index];
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (context) => const InvoicePage(),
//         settings: RouteSettings(
//           arguments: {
//             'invoice': {
//               'invoiceNo': invoice['serial'] ?? 'No Serial',
//               'name': invoice['name'] ?? 'Unknown Customer',
//               'address': invoice['address'] ?? 'No Address',
//               'addedItems': invoice['addedItems'] ?? [],
//               'returnedItems': invoice['returnedItems'] ?? [],
//               'freeIssue': invoice['freeIssue'] ?? [],
//               'cash': invoice['cash'] ?? 0.0,
//               'cheque': invoice['cheque'] ?? 0.0,
//               'balance': invoice['balance'] ?? 0.0,
//               'chequeNo': invoice['chequeNo'] ?? '',
//               'chequeDate': invoice['chequeDate'] ?? '',
//               'chequeBank': invoice['chequeBank'] ?? '',
//               'chequeBranch': invoice['chequeBranch'] ?? '',
//               'serial': invoice['serial'] ?? 'No Serial',
//               'location': invoice['location'] ?? 'Location not available',
//               'savedDate': invoice['savedDate'] ?? '',
//               'savedTime': invoice['savedTime'] ?? '',
//               'totalPrice': invoice['totalPrice'] ?? 0.0,
//               'totalReturn': invoice['totalReturn'] ?? 0.0,
//               'totalDiscount': invoice['totalDiscount'] ?? 0.0,
//               'total': invoice['total'] ?? 0.0,
//             },
//             'index': index,
//           },
//         ),
//       ),
//     ).then((_) {
//       _loadSavedInvoices(); // Reload invoices after editing
//     });
//   }

//   Future<void> _deleteInvoice(int index) async {
//     SharedPreferences prefs = await SharedPreferences.getInstance();

//     // Remove the invoice from the current list
//     setState(() {
//       _savedInvoices.removeAt(index);
//     });

//     // PROPERLY HANDLE THE SAVED INVOICES STRING
//     String? savedInvoicesString = prefs.getString('savedInvoices');
//     List<Map<String, dynamic>> savedInvoices = [];

//     if (savedInvoicesString != null && savedInvoicesString.isNotEmpty) {
//       try {
//         final decoded = json.decode(savedInvoicesString);
//         if (decoded is List) {
//           savedInvoices = List<Map<String, dynamic>>.from(decoded);
//         }
//       } catch (e) {
//         print('Error decoding saved invoices: $e');
//         savedInvoices = [];
//       }
//     }

//     // Remove the synced invoice
//     if (index < savedInvoices.length) {
//       savedInvoices.removeAt(index);
//     }

//     await prefs.setString('savedInvoices', json.encode(savedInvoices));

//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(content: Text('Invoice deleted successfully!')),
//     );
//   }

//   String getNewSerialNumber(String currentSerial) {
//     try {
//       final parts = currentSerial.split('/');
//       if (parts.length == 2) {
//         final numberPart = int.tryParse(parts[1]) ?? 0;
//         final newNumberPart = numberPart - 1; // Decrement the serial number
//         return '${parts[0]}/${newNumberPart.toString().padLeft(5, '0')}';
//       }
//     } catch (e) {
//       print('Error parsing serial number: $e');
//     }
//     return currentSerial; // Return original if parsing fails
//   }

//   Future<void> _syncInvoice(int index) async {
//     String? token1 = await _storage.read(key: 'token1');
//     String? token2 = await _storage.read(key: 'token2');

//     final invoice = _savedInvoices[index];

//     if (invoice['serial'] == null || invoice['name'] == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Invoice data is incomplete. Cannot sync.'),
//         ),
//       );
//       print('Error: Missing required invoice data.');
//       return;
//     }

//     double finalTotal = calculateFinalTotal(
//       invoice['addedItems'],
//       invoice['returnedItems'],
//     );
//     double totalAmount = calculateItemTotal(invoice['addedItems']);

//     final List<Map<String, dynamic>> combinedItems = [];

//     if (invoice['addedItems'] != null) {
//       combinedItems.addAll(
//         (invoice['addedItems'] as List).map((item) {
//           return {
//             "itemCode": item['itemCode'] ?? '',
//             "itemName": item['itemName'] ?? '',
//             "itemRate": item['itemRate'] ?? '',
//             "itemType": "Inventory Part",
//             "itemQty": item['quantity'] ?? '',
//             "itemDiscount": item['Discount'] ?? "0.00",
//             "itemSubTotal": item['totalPrice'] ?? '0.00',
//             "itemFTotal": item['totalPrice'] ?? '0.00',
//           };
//         }).toList(),
//       );
//     }

//     if (invoice['returnedItems'] != null) {
//       combinedItems.addAll(
//         (invoice['returnedItems'] as List).map((item) {
//           return {
//             "itemCode": item['itemCode'] ?? '',
//             "itemName": item['itemName'] ?? '',
//             "itemRate": item['itemRate'] ?? '',
//             "itemQty": -item['quantity'] ?? '',
//             "itemSubTotal": -item['totalReturns'] ?? '0.00',
//             "itemFTotal": -item['totalReturns'] ?? '0.00',
//           };
//         }).toList(),
//       );
//     }

//     if (invoice['freeIssue'] != null) {
//       combinedItems.addAll(
//         (invoice['freeIssue'] as List).map((item) {
//           return {
//             "itemCode": item['itemCode'] ?? '',
//             "itemName": item['itemName'] ?? '',
//             "itemQty": item['quantity'] ?? '',
//           };
//         }).toList(),
//       );
//     }

//     final Invoice = {
//       "tokenX": token1,
//       "serialNo": invoice['serial'],
//       "cusName": invoice['name'] ?? 'Unknown Customer',
//       "Address": invoice['address'] ?? 'No Address',
//       "date": invoice['date'] ?? DateTime.now().toIso8601String(),
//       "class": invoice['clas'] ?? '',
//       "amount": totalAmount.toStringAsFixed(2),
//       "discount": invoice['totalDiscount'] ?? '0.00',
//       "subTotal": totalAmount.toStringAsFixed(2),
//       "finalTotal": finalTotal.toStringAsFixed(2),
//       "site": invoice['site'] ?? '',
//       "cash": invoice['cash']?.toStringAsFixed(2) ?? '0.00',
//       "cheque": invoice['cheque']?.toStringAsFixed(2) ?? '0.00',
//       "balance": invoice['balance']?.toStringAsFixed(2) ?? '0.00',
//       "itemdata": combinedItems,
//     };

//     print('Syncing the following data to the database:');
//     print(json.encode(Invoice));

//     try {
//       final response = await http.post(
//         Uri.parse('https://www.cloudaccountz.com/main_api/Api/save_synced_Inv'),
//         //Uri.parse('http://208.117.85.251/main_api/Api/save_synced_Inv'),
//         headers: {'Content-Type': 'application/json', 'api-key': ?token2},
//         body: json.encode(Invoice),
//       );

//       if (response.statusCode == 200) {
//         // Remove the invoice without updating other serial numbers
//         setState(() {
//           _savedInvoices.removeAt(index);
//         });

//         SharedPreferences prefs = await SharedPreferences.getInstance();
//         prefs.setString('savedInvoices', json.encode(_savedInvoices));

//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Invoice synced successfully!')),
//         );
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Failed to sync invoice. Error: ${response.body}'),
//           ),
//         );
//         print('Failed to sync invoice. Status code: ${response.statusCode}');
//         print('Response body: ${response.body}');
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('An error occurred: $e')));
//       print('Exception during sync: $e');
//     }
//   }

//   // Rest of your existing methods (printInvoice, calculate methods, etc.) remain the same
//   void _printInvoice(int index) {
//     var invoice = _savedInvoices[index];
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (context) => Invoice(
//           addedItems: List<Map<String, dynamic>>.from(
//             invoice['addedItems'] ?? [],
//           ),
//           returnedItems: List<Map<String, dynamic>>.from(
//             invoice['returnedItems'] ?? [],
//           ),
//           freeIssue: List<Map<String, dynamic>>.from(
//             invoice['freeIssue'] ?? [],
//           ),
//           cash: invoice['cash'] ?? 0.0,
//           cheque: invoice['cheque'] ?? 0.0,
//           balance: invoice['balance'] ?? 0.0,
//           totalPrice: calculateItemTotal(invoice['addedItems']),
//           totalReturn: calculateReturnTotal(invoice['returnedItems']),
//           totalDiscount: calculateDiscountTotal(invoice['addedItems']),
//           total: calculateFinalTotal(
//             invoice['addedItems'],
//             invoice['returnedItems'],
//           ),
//           route: invoice['serial'] ?? '',
//           name: invoice['name'] ?? 'Unknown Customer',
//           address: invoice['address'] ?? 'No Address',
//           chequeNo: invoice['chequeNo'] ?? '',
//           chequeDate: invoice['chequeDate'] ?? '',
//           chequeBank: invoice['chequeBank'] ?? '',
//           chequeBranch: invoice['chequeBranch'] ?? '',
//           location: '',
//         ),
//       ),
//     );
//   }

//   double calculateFinalTotal(
//     List<dynamic> addedItems,
//     List<dynamic> returnedItems,
//   ) {
//     double totalPrice = 0;
//     double totalReturn = calculateReturnTotal(returnedItems);

//     for (var item in addedItems) {
//       totalPrice += item['totalPrice'] ?? 0;
//     }

//     return totalPrice - totalReturn;
//   }

//   double calculateReturnTotal(List<dynamic> returnedItems) {
//     double totalReturn = 0;
//     for (var item in returnedItems) {
//       totalReturn += item['totalReturns'] ?? 0;
//     }
//     return totalReturn;
//   }

//   double calculateItemTotal(List<dynamic> addedItems) {
//     double total = 0;
//     for (var item in addedItems) {
//       total += item['totalPrice'] ?? 0;
//     }
//     return total;
//   }

//   double calculateDiscountTotal(List<dynamic> addedItems) {
//     double totalDiscount = 0;
//     for (var item in addedItems) {
//       totalDiscount += item['Discount'] ?? 0;
//     }
//     return totalDiscount;
//   }

//   Future<void> _deleteAllInvoices() async {
//     final shouldDelete = await showDialog<bool>(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Delete All Invoices'),
//         content: const Text(
//           'Are you sure you want to delete all saved invoices? This action cannot be undone.',
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context, false),
//             child: const Text('Cancel'),
//           ),
//           TextButton(
//             onPressed: () => Navigator.pop(context, true),
//             child: const Text('Delete', style: TextStyle(color: Colors.red)),
//           ),
//         ],
//       ),
//     );

//     if (shouldDelete == true) {
//       SharedPreferences prefs = await SharedPreferences.getInstance();
//       await prefs.remove('savedInvoices');

//       setState(() {
//         _savedInvoices = [];
//       });

//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('All invoices deleted successfully!')),
//       );
//     }
//   }

//   String _getColumnLetter(int index) {
//     return String.fromCharCode(65 + index);
//   }

//   // Excel export function with all data in one sheet
//   Future<void> _exportToExcel() async {
//     if (_savedInvoices.isEmpty) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(const SnackBar(content: Text('No invoices to export')));
//       return;
//     }

//     try {
//       // Create Excel workbook
//       var excel = Excel.createExcel();
//       var sheet = excel['All Invoices Data'];

//       // Add headers for comprehensive data
//       List<String> headers = [
//         'Invoice No',
//         'Customer Name',
//         'Address',
//         'Date',
//         'Time',
//         'Item Type',
//         'Item Code',
//         'Item Name',
//         'Quantity',
//         'Rate',
//         'Discount',
//         'Total Amount',
//         'Cash',
//         'Cheque',
//         'Balance',
//         'Cheque No',
//         'Cheque Date',
//         'Cheque Bank',
//         'Cheque Branch',
//         'Location',
//         'Total Items',
//         'Total Price',
//         'Total Returns',
//         'Total Discount',
//         'Final Total',
//       ];

//       // Add header row
//       for (int i = 0; i < headers.length; i++) {
//         var cell = sheet.cell(
//           CellIndex.indexByString('${_getColumnLetter(i)}1'),
//         );
//         cell.value = headers[i];
//         cell.cellStyle = CellStyle(
//           bold: true,
//           backgroundColorHex: "#2a9d8f",
//           fontColorHex: "#FFFFFF",
//         );
//       }

//       int currentRow = 2;

//       // Process each invoice
//       for (var invoice in _savedInvoices) {
//         final double totalPrice = calculateItemTotal(invoice['addedItems']);
//         final double totalReturn = calculateReturnTotal(
//           invoice['returnedItems'],
//         );
//         final double totalDiscount = calculateDiscountTotal(
//           invoice['addedItems'],
//         );
//         final double finalTotal = calculateFinalTotal(
//           invoice['addedItems'],
//           invoice['returnedItems'],
//         );
//         final int totalItems =
//             ((invoice['addedItems'] as List).length +
//             (invoice['returnedItems'] as List).length +
//             (invoice['freeIssue'] as List).length);

//         // Add customer and invoice info as the first row for this invoice
//         List<dynamic> invoiceData = [
//           invoice['serial'] ?? 'N/A',
//           invoice['name'] ?? 'Unknown',
//           invoice['address'] ?? 'N/A',
//           invoice['savedDate'] ?? 'N/A',
//           invoice['savedTime'] ?? 'N/A',
//           'INVOICE SUMMARY', // Item Type
//           '', // Item Code
//           '', // Item Name
//           '', // Quantity
//           '', // Rate
//           '', // Discount
//           '', // Total Amount
//           invoice['cash'] ?? 0.0,
//           invoice['cheque'] ?? 0.0,
//           invoice['balance'] ?? 0.0,
//           invoice['chequeNo'] ?? 'N/A',
//           invoice['chequeDate'] ?? 'N/A',
//           invoice['chequeBank'] ?? 'N/A',
//           invoice['chequeBranch'] ?? 'N/A',
//           invoice['location'] ?? 'N/A',
//           totalItems,
//           totalPrice,
//           totalReturn,
//           totalDiscount,
//           finalTotal,
//         ];

//         for (int colIndex = 0; colIndex < invoiceData.length; colIndex++) {
//           var cell = sheet.cell(
//             CellIndex.indexByString('${_getColumnLetter(colIndex)}$currentRow'),
//           );
//           cell.value = invoiceData[colIndex];

//           // Style the summary row differently
//           cell.cellStyle = CellStyle(bold: true, backgroundColorHex: "#E8F5E8");
//         }
//         currentRow++;

//         // Process added items
//         if (invoice['addedItems'] != null &&
//             (invoice['addedItems'] as List).isNotEmpty) {
//           for (var item in (invoice['addedItems'] as List)) {
//             List<dynamic> itemData = [
//               invoice['serial'] ?? 'N/A',
//               invoice['name'] ?? 'Unknown',
//               invoice['address'] ?? 'N/A',
//               invoice['savedDate'] ?? 'N/A',
//               invoice['savedTime'] ?? 'N/A',
//               'ADDED ITEM', // Item Type
//               item['itemCode'] ?? 'N/A',
//               item['itemName'] ?? 'N/A',
//               item['quantity'] ?? 0,
//               item['itemRate'] ?? 0.0,
//               item['Discount'] ?? 0.0,
//               item['totalPrice'] ?? 0.0,
//               '', // Cash
//               '', // Cheque
//               '', // Balance
//               '', // Cheque No
//               '', // Cheque Date
//               '', // Cheque Bank
//               '', // Cheque Branch
//               '', // Location
//               '', // Total Items
//               '', // Total Price
//               '', // Total Returns
//               '', // Total Discount
//               '', // Final Total
//             ];

//             for (int colIndex = 0; colIndex < itemData.length; colIndex++) {
//               var cell = sheet.cell(
//                 CellIndex.indexByString(
//                   '${_getColumnLetter(colIndex)}$currentRow',
//                 ),
//               );
//               cell.value = itemData[colIndex];
//             }
//             currentRow++;
//           }
//         }

//         // Process returned items
//         if (invoice['returnedItems'] != null &&
//             (invoice['returnedItems'] as List).isNotEmpty) {
//           for (var item in (invoice['returnedItems'] as List)) {
//             List<dynamic> itemData = [
//               invoice['serial'] ?? 'N/A',
//               invoice['name'] ?? 'Unknown',
//               invoice['address'] ?? 'N/A',
//               invoice['savedDate'] ?? 'N/A',
//               invoice['savedTime'] ?? 'N/A',
//               'RETURNED ITEM', // Item Type
//               item['itemCode'] ?? 'N/A',
//               item['itemName'] ?? 'N/A',
//               item['quantity'] ?? 0,
//               item['itemRate'] ?? 0.0,
//               item['Discount'] ?? 0.0,
//               item['totalReturns'] ?? 0.0,
//               '', // Cash
//               '', // Cheque
//               '', // Balance
//               '', // Cheque No
//               '', // Cheque Date
//               '', // Cheque Bank
//               '', // Cheque Branch
//               '', // Location
//               '', // Total Items
//               '', // Total Price
//               '', // Total Returns
//               '', // Total Discount
//               '', // Final Total
//             ];

//             for (int colIndex = 0; colIndex < itemData.length; colIndex++) {
//               var cell = sheet.cell(
//                 CellIndex.indexByString(
//                   '${_getColumnLetter(colIndex)}$currentRow',
//                 ),
//               );
//               cell.value = itemData[colIndex];

//               // Style returned items differently
//               if (colIndex == 5) {
//                 // Item Type column
//                 cell.cellStyle = CellStyle(
//                   fontColorHex: "#FF0000", // Red color for returned items
//                 );
//               }
//             }
//             currentRow++;
//           }
//         }

//         // Process free issue items
//         if (invoice['freeIssue'] != null &&
//             (invoice['freeIssue'] as List).isNotEmpty) {
//           for (var item in (invoice['freeIssue'] as List)) {
//             List<dynamic> itemData = [
//               invoice['serial'] ?? 'N/A',
//               invoice['name'] ?? 'Unknown',
//               invoice['address'] ?? 'N/A',
//               invoice['savedDate'] ?? 'N/A',
//               invoice['savedTime'] ?? 'N/A',
//               'FREE ISSUE', // Item Type
//               item['itemCode'] ?? 'N/A',
//               item['itemName'] ?? 'N/A',
//               item['quantity'] ?? 0,
//               '', // Rate (free items don't have rate)
//               '', // Discount
//               '', // Total Amount (free items don't have total)
//               '', // Cash
//               '', // Cheque
//               '', // Balance
//               '', // Cheque No
//               '', // Cheque Date
//               '', // Cheque Bank
//               '', // Cheque Branch
//               '', // Location
//               '', // Total Items
//               '', // Total Price
//               '', // Total Returns
//               '', // Total Discount
//               '', // Final Total
//             ];

//             for (int colIndex = 0; colIndex < itemData.length; colIndex++) {
//               var cell = sheet.cell(
//                 CellIndex.indexByString(
//                   '${_getColumnLetter(colIndex)}$currentRow',
//                 ),
//               );
//               cell.value = itemData[colIndex];

//               // Style free issue items differently
//               if (colIndex == 5) {
//                 // Item Type column
//                 cell.cellStyle = CellStyle(
//                   fontColorHex: "#0000FF", // Blue color for free items
//                 );
//               }
//             }
//             currentRow++;
//           }
//         }

//         // Add an empty row between invoices for better readability
//         currentRow++;
//       }

//       // Auto-size columns for better readability
//       for (int i = 0; i < headers.length; i++) {
//         sheet.setColAutoFit(i);
//       }

//       // Save file to temporary directory
//       final directory = await getTemporaryDirectory();
//       final filePath =
//           '${directory.path}/all_invoices_data_${DateTime.now().millisecondsSinceEpoch}.xlsx';

//       // Save the Excel file
//       var fileBytes = excel.save();
//       if (fileBytes != null) {
//         File(filePath)
//           ..createSync(recursive: true)
//           ..writeAsBytesSync(fileBytes);

//         // Share the file
//         await Share.shareXFiles([
//           XFile(filePath),
//         ], text: 'All Invoices Data Export');

//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text(
//               'All invoices data exported successfully in one sheet',
//             ),
//           ),
//         );
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Failed to export invoices')),
//         );
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('Error exporting invoices: $e')));
//       print('Error exporting to Excel: $e');
//     }
//   }

//   // CSV export function with all data in one sheet
//   Future<void> _exportToCSV() async {
//     if (_savedInvoices.isEmpty) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(const SnackBar(content: Text('No invoices to export')));
//       return;
//     }

//     try {
//       // Create CSV content
//       StringBuffer csvContent = StringBuffer();

//       // Headers
//       csvContent.writeln(
//         'Invoice No,Customer Name,Address,Date,Time,Item Type,Item Code,Item Name,Quantity,Rate,Discount,Total Amount,Cash,Cheque,Balance,Cheque No,Cheque Date,Cheque Bank,Cheque Branch,Location,Total Items,Total Price,Total Returns,Total Discount,Final Total',
//       );

//       // Process each invoice
//       for (var invoice in _savedInvoices) {
//         final double totalPrice = calculateItemTotal(invoice['addedItems']);
//         final double totalReturn = calculateReturnTotal(
//           invoice['returnedItems'],
//         );
//         final double totalDiscount = calculateDiscountTotal(
//           invoice['addedItems'],
//         );
//         final double finalTotal = calculateFinalTotal(
//           invoice['addedItems'],
//           invoice['returnedItems'],
//         );
//         final int totalItems =
//             ((invoice['addedItems'] as List).length +
//             (invoice['returnedItems'] as List).length +
//             (invoice['freeIssue'] as List).length);

//         // Escape commas in text fields
//         String escapeCommas(String text) {
//           if (text.contains(',')) {
//             return '"$text"';
//           }
//           return text;
//         }

//         // Add invoice summary row
//         csvContent.writeln(
//           [
//             escapeCommas(invoice['serial'] ?? 'N/A'),
//             escapeCommas(invoice['name'] ?? 'Unknown'),
//             escapeCommas(invoice['address'] ?? 'N/A'),
//             escapeCommas(invoice['savedDate'] ?? 'N/A'),
//             escapeCommas(invoice['savedTime'] ?? 'N/A'),
//             'INVOICE SUMMARY',
//             '', // Item Code
//             '', // Item Name
//             '', // Quantity
//             '', // Rate
//             '', // Discount
//             '', // Total Amount
//             invoice['cash'] ?? 0.0,
//             invoice['cheque'] ?? 0.0,
//             invoice['balance'] ?? 0.0,
//             escapeCommas(invoice['chequeNo'] ?? 'N/A'),
//             escapeCommas(invoice['chequeDate'] ?? 'N/A'),
//             escapeCommas(invoice['chequeBank'] ?? 'N/A'),
//             escapeCommas(invoice['chequeBranch'] ?? 'N/A'),
//             escapeCommas(invoice['location'] ?? 'N/A'),
//             totalItems,
//             totalPrice,
//             totalReturn,
//             totalDiscount,
//             finalTotal,
//           ].join(','),
//         );

//         // Process added items
//         if (invoice['addedItems'] != null) {
//           for (var item in (invoice['addedItems'] as List)) {
//             csvContent.writeln(
//               [
//                 escapeCommas(invoice['serial'] ?? 'N/A'),
//                 escapeCommas(invoice['name'] ?? 'Unknown'),
//                 escapeCommas(invoice['address'] ?? 'N/A'),
//                 escapeCommas(invoice['savedDate'] ?? 'N/A'),
//                 escapeCommas(invoice['savedTime'] ?? 'N/A'),
//                 'ADDED ITEM',
//                 escapeCommas(item['itemCode'] ?? 'N/A'),
//                 escapeCommas(item['itemName'] ?? 'N/A'),
//                 item['quantity'] ?? 0,
//                 item['itemRate'] ?? 0.0,
//                 item['Discount'] ?? 0.0,
//                 item['totalPrice'] ?? 0.0,
//                 '', // Cash
//                 '', // Cheque
//                 '', // Balance
//                 '', // Cheque No
//                 '', // Cheque Date
//                 '', // Cheque Bank
//                 '', // Cheque Branch
//                 '', // Location
//                 '', // Total Items
//                 '', // Total Price
//                 '', // Total Returns
//                 '', // Total Discount
//                 '', // Final Total
//               ].join(','),
//             );
//           }
//         }

//         // Process returned items
//         if (invoice['returnedItems'] != null) {
//           for (var item in (invoice['returnedItems'] as List)) {
//             csvContent.writeln(
//               [
//                 escapeCommas(invoice['serial'] ?? 'N/A'),
//                 escapeCommas(invoice['name'] ?? 'Unknown'),
//                 escapeCommas(invoice['address'] ?? 'N/A'),
//                 escapeCommas(invoice['savedDate'] ?? 'N/A'),
//                 escapeCommas(invoice['savedTime'] ?? 'N/A'),
//                 'RETURNED ITEM',
//                 escapeCommas(item['itemCode'] ?? 'N/A'),
//                 escapeCommas(item['itemName'] ?? 'N/A'),
//                 item['quantity'] ?? 0,
//                 item['itemRate'] ?? 0.0,
//                 item['Discount'] ?? 0.0,
//                 item['totalReturns'] ?? 0.0,
//                 '', // Cash
//                 '', // Cheque
//                 '', // Balance
//                 '', // Cheque No
//                 '', // Cheque Date
//                 '', // Cheque Bank
//                 '', // Cheque Branch
//                 '', // Location
//                 '', // Total Items
//                 '', // Total Price
//                 '', // Total Returns
//                 '', // Total Discount
//                 '', // Final Total
//               ].join(','),
//             );
//           }
//         }

//         // Process free issue items
//         if (invoice['freeIssue'] != null) {
//           for (var item in (invoice['freeIssue'] as List)) {
//             csvContent.writeln(
//               [
//                 escapeCommas(invoice['serial'] ?? 'N/A'),
//                 escapeCommas(invoice['name'] ?? 'Unknown'),
//                 escapeCommas(invoice['address'] ?? 'N/A'),
//                 escapeCommas(invoice['savedDate'] ?? 'N/A'),
//                 escapeCommas(invoice['savedTime'] ?? 'N/A'),
//                 'FREE ISSUE',
//                 escapeCommas(item['itemCode'] ?? 'N/A'),
//                 escapeCommas(item['itemName'] ?? 'N/A'),
//                 item['quantity'] ?? 0,
//                 '', // Rate
//                 '', // Discount
//                 '', // Total Amount
//                 '', // Cash
//                 '', // Cheque
//                 '', // Balance
//                 '', // Cheque No
//                 '', // Cheque Date
//                 '', // Cheque Bank
//                 '', // Cheque Branch
//                 '', // Location
//                 '', // Total Items
//                 '', // Total Price
//                 '', // Total Returns
//                 '', // Total Discount
//                 '', // Final Total
//               ].join(','),
//             );
//           }
//         }

//         // Add an empty row between invoices
//         csvContent.writeln('');
//       }

//       // Save file to temporary directory
//       final directory = await getTemporaryDirectory();
//       final filePath =
//           '${directory.path}/all_invoices_data_${DateTime.now().millisecondsSinceEpoch}.csv';

//       // Write CSV content to file
//       File(filePath)
//         ..createSync(recursive: true)
//         ..writeAsStringSync(csvContent.toString());

//       // Share the file
//       await Share.shareXFiles([
//         XFile(filePath),
//       ], text: 'All Invoices Data Export');

//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('All invoices data exported successfully in one sheet'),
//         ),
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('Error exporting invoices: $e')));
//       print('Error exporting to CSV: $e');
//     }
//   }

//   // Permission handling function
//   Future<bool> _requestStoragePermission() async {
//     if (!Platform.isAndroid) {
//       return true; // For non-Android platforms, return true
//     }

//     try {
//       // Check device info to determine Android version
//       final androidInfo = await DeviceInfoPlugin().androidInfo;
//       final sdkInt = androidInfo.version.sdkInt;

//       if (sdkInt >= 33) {
//         // Android 13+ - Use photo picker or request READ_MEDIA_IMAGES
//         var status = await Permission.photos.status;
//         if (status.isDenied) {
//           status = await Permission.photos.request();
//         }
//         return status.isGranted;
//       } else if (sdkInt >= 30) {
//         // Android 11+ - Use scoped storage or request MANAGE_EXTERNAL_STORAGE
//         var status = await Permission.manageExternalStorage.status;
//         if (status.isDenied) {
//           status = await Permission.manageExternalStorage.request();

//           if (status.isPermanentlyDenied) {
//             // Guide user to app settings
//             bool openSettings =
//                 await showDialog(
//                   context: context,
//                   builder: (context) => AlertDialog(
//                     title: const Text('Permission Required'),
//                     content: const Text(
//                       'Storage access is required. Please enable "Allow management of all files" in app settings.',
//                     ),
//                     actions: [
//                       TextButton(
//                         onPressed: () => Navigator.pop(context, false),
//                         child: const Text('Cancel'),
//                       ),
//                       TextButton(
//                         onPressed: () => Navigator.pop(context, true),
//                         child: const Text('Open Settings'),
//                       ),
//                     ],
//                   ),
//                 ) ??
//                 false;

//             if (openSettings) {
//               await openAppSettings();
//             }
//           }
//         }
//         return status.isGranted;
//       } else {
//         // Android 10 and below - Use traditional storage permissions
//         var status = await Permission.storage.status;
//         if (status.isDenied) {
//           status = await Permission.storage.request();
//         }
//         return status.isGranted;
//       }
//     } catch (e) {
//       print('Error requesting storage permission: $e');
//       return false;
//     }
//   }

//   // Import function using file_selector with better error handling
//   Future<void> _importFromCSV() async {
//     try {
//       // Request storage permission first
//       bool hasPermission = await _requestStoragePermission();

//       if (!hasPermission) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('Storage permission is required to import files'),
//           ),
//         );
//         return;
//       }

//       // Use file_selector to pick CSV file
//       final XFile? file = await openFile(
//         acceptedTypeGroups: [
//           XTypeGroup(
//             label: 'CSV files',
//             extensions: ['csv', 'txt'],
//             mimeTypes: ['text/csv', 'text/plain'],
//           ),
//         ],
//       );

//       if (file != null) {
//         // Show loading indicator
//         showDialog(
//           context: context,
//           barrierDismissible: false,
//           builder: (context) =>
//               const Center(child: CircularProgressIndicator()),
//         );

//         try {
//           String csvContent = await file.readAsString();

//           // Check if file is empty
//           if (csvContent.isEmpty) {
//             Navigator.pop(context); // Close loading dialog
//             ScaffoldMessenger.of(context).showSnackBar(
//               const SnackBar(content: Text('The selected file is empty')),
//             );
//             return;
//           }

//           print('File content length: ${csvContent.length}');
//           print(
//             'First 200 characters: ${csvContent.substring(0, min(200, csvContent.length))}',
//           );

//           // Process the CSV content
//           await _processCSVContent(csvContent);

//           // Close loading dialog
//           Navigator.pop(context);

//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(content: Text('Invoices imported successfully')),
//           );
//         } catch (e) {
//           Navigator.pop(context); // Close loading dialog
//           ScaffoldMessenger.of(
//             context,
//           ).showSnackBar(SnackBar(content: Text('Error processing file: $e')));
//           print('Error reading/processing file: $e');
//         }
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('Error importing invoices: $e')));
//       print('Error importing from CSV: $e');
//     }
//   }

//   // Process CSV content with improved parsing for invoices
//   Future<void> _processCSVContent(String csvContent) async {
//     try {
//       // Remove any BOM (Byte Order Mark) characters that might be present
//       if (csvContent.startsWith('\uFEFF')) {
//         csvContent = csvContent.substring(1);
//       }

//       // Parse CSV content
//       final csvTable = CsvToListConverter(
//         shouldParseNumbers: false, // Keep all values as strings for processing
//         eol: '\n', // Use standard line ending
//       ).convert(csvContent);

//       if (csvTable.isEmpty || csvTable.length < 2) {
//         throw Exception('CSV file is empty or contains only headers');
//       }

//       // Get headers to understand the CSV structure
//       List<dynamic> headers = csvTable[0];
//       print('CSV Headers: $headers');

//       // Parse CSV and create invoices
//       List<Map<String, dynamic>> importedInvoices = [];
//       Map<String, dynamic> currentInvoice = {};
//       List<Map<String, dynamic>> currentAddedItems = [];
//       List<Map<String, dynamic>> currentReturnedItems = [];
//       List<Map<String, dynamic>> currentFreeIssueItems = [];
//       String currentSerial = '';

//       // Start from row 1 (skip headers)
//       for (int i = 1; i < csvTable.length; i++) {
//         List<dynamic> row = csvTable[i];

//         // Skip empty rows
//         if (row.isEmpty ||
//             row.every((cell) => cell.toString().trim().isEmpty)) {
//           continue;
//         }

//         // Get the serial number from the row
//         String rowSerial = row.isNotEmpty ? row[0].toString().trim() : '';

//         // Check if this is a new invoice (new serial number or summary row)
//         if (rowSerial.isNotEmpty && rowSerial != currentSerial) {
//           // If we have a previous invoice, save it
//           if (currentInvoice.isNotEmpty) {
//             currentInvoice['addedItems'] = List.from(currentAddedItems);
//             currentInvoice['returnedItems'] = List.from(currentReturnedItems);
//             currentInvoice['freeIssue'] = List.from(currentFreeIssueItems);
//             importedInvoices.add(Map.from(currentInvoice));

//             currentAddedItems.clear();
//             currentReturnedItems.clear();
//             currentFreeIssueItems.clear();
//           }

//           currentSerial = rowSerial;

//           // Parse location data from CSV format
//           String locationData = row.length > 19
//               ? row[19].toString().trim()
//               : '';
//           String formattedLocation = 'Location not available';

//           if (locationData.isNotEmpty && locationData != 'N/A') {
//             // Handle both formats: "Lat: X, Long: Y" and "Address: Lat: X, Long: Y"
//             if (locationData.contains('Lat:') &&
//                 locationData.contains('Long:')) {
//               if (!locationData.contains('Address:')) {
//                 // Add "Address: " prefix if it's missing
//                 formattedLocation = 'Address: $locationData';
//               } else {
//                 formattedLocation = locationData;
//               }
//             }
//           }

//           // Create new invoice from summary row
//           currentInvoice = {
//             'serial': rowSerial,
//             'name': row.length > 1 ? row[1].toString().trim() : 'Unknown',
//             'address': row.length > 2 ? row[2].toString().trim() : 'No Address',
//             'savedDate': row.length > 3
//                 ? row[3].toString().trim()
//                 : DateTime.now().toString().split(' ')[0],
//             'savedTime': row.length > 4
//                 ? row[4].toString().trim()
//                 : DateTime.now().toString().split(' ')[1],
//             'cash': row.length > 12
//                 ? double.tryParse(row[12].toString().replaceAll(',', '')) ?? 0.0
//                 : 0.0,
//             'cheque': row.length > 13
//                 ? double.tryParse(row[13].toString().replaceAll(',', '')) ?? 0.0
//                 : 0.0,
//             'balance': row.length > 14
//                 ? double.tryParse(row[14].toString().replaceAll(',', '')) ?? 0.0
//                 : 0.0,
//             'chequeNo': row.length > 15 ? row[15].toString().trim() : '',
//             'chequeDate': row.length > 16 ? row[16].toString().trim() : '',
//             'chequeBank': row.length > 17 ? row[17].toString().trim() : '',
//             'chequeBranch': row.length > 18 ? row[18].toString().trim() : '',
//             'location': formattedLocation,
//             'addedItems': [],
//             'returnedItems': [],
//             'freeIssue': [],
//             'totalPrice': row.length > 21
//                 ? double.tryParse(row[21].toString().replaceAll(',', '')) ?? 0.0
//                 : 0.0,
//             'totalReturn': row.length > 22
//                 ? double.tryParse(row[22].toString().replaceAll(',', '')) ?? 0.0
//                 : 0.0,
//             'totalDiscount': row.length > 23
//                 ? double.tryParse(row[23].toString().replaceAll(',', '')) ?? 0.0
//                 : 0.0,
//             'total': row.length > 24
//                 ? double.tryParse(row[24].toString().replaceAll(',', '')) ?? 0.0
//                 : 0.0,
//           };
//         }
//         // Check if this is an item row
//         else if (row.length > 5 && row[5]?.toString().isNotEmpty == true) {
//           String itemType = row[5].toString().trim();

//           if (itemType == 'ADDED ITEM' ||
//               (itemType != 'RETURNED ITEM' &&
//                   itemType != 'FREE ISSUE' &&
//                   row[6]?.toString().isNotEmpty == true &&
//                   row[7]?.toString().isNotEmpty == true)) {
//             // Add item to current invoice
//             Map<String, dynamic> item = {
//               'itemCode': row.length > 6 ? row[6].toString().trim() : '',
//               'itemName': row.length > 7 ? row[7].toString().trim() : '',
//               'quantity': row.length > 8
//                   ? double.tryParse(row[8].toString().replaceAll(',', '')) ??
//                         0.0
//                   : 0.0,
//               'itemRate': row.length > 9
//                   ? double.tryParse(row[9].toString().replaceAll(',', '')) ??
//                         0.0
//                   : 0.0,
//               'Discount': row.length > 10
//                   ? double.tryParse(row[10].toString().replaceAll(',', '')) ??
//                         0.0
//                   : 0.0,
//               'totalPrice': row.length > 11
//                   ? double.tryParse(row[11].toString().replaceAll(',', '')) ??
//                         0.0
//                   : 0.0,
//             };
//             currentAddedItems.add(item);
//           } else if (itemType == 'RETURNED ITEM') {
//             // Add returned item to current invoice
//             Map<String, dynamic> item = {
//               'itemCode': row.length > 6 ? row[6].toString().trim() : '',
//               'itemName': row.length > 7 ? row[7].toString().trim() : '',
//               'quantity': row.length > 8
//                   ? double.tryParse(row[8].toString().replaceAll(',', '')) ??
//                         0.0
//                   : 0.0,
//               'itemRate': row.length > 9
//                   ? double.tryParse(row[9].toString().replaceAll(',', '')) ??
//                         0.0
//                   : 0.0,
//               'Discount': row.length > 10
//                   ? double.tryParse(row[10].toString().replaceAll(',', '')) ??
//                         0.0
//                   : 0.0,
//               'totalReturns': row.length > 11
//                   ? double.tryParse(row[11].toString().replaceAll(',', '')) ??
//                         0.0
//                   : 0.0,
//             };
//             currentReturnedItems.add(item);
//           } else if (itemType == 'FREE ISSUE') {
//             // Add free issue item to current invoice
//             Map<String, dynamic> item = {
//               'itemCode': row.length > 6 ? row[6].toString().trim() : '',
//               'itemName': row.length > 7 ? row[7].toString().trim() : '',
//               'quantity': row.length > 8
//                   ? double.tryParse(row[8].toString().replaceAll(',', '')) ??
//                         0.0
//                   : 0.0,
//             };
//             currentFreeIssueItems.add(item);
//           }
//         }
//       }

//       // Add the last invoice
//       if (currentInvoice.isNotEmpty) {
//         currentInvoice['addedItems'] = List.from(currentAddedItems);
//         currentInvoice['returnedItems'] = List.from(currentReturnedItems);
//         currentInvoice['freeIssue'] = List.from(currentFreeIssueItems);
//         importedInvoices.add(Map.from(currentInvoice));
//       }

//       if (importedInvoices.isEmpty) {
//         throw Exception('No valid invoices found in CSV file');
//       }

//       print('Successfully parsed ${importedInvoices.length} invoices');
//       for (var invoice in importedInvoices) {
//         print(
//           'Invoice: ${invoice['serial']} with ${invoice['addedItems']?.length ?? 0} added items, ${invoice['returnedItems']?.length ?? 0} returned items, ${invoice['freeIssue']?.length ?? 0} free items',
//         );
//       }

//       // Save imported invoices
//       SharedPreferences prefs = await SharedPreferences.getInstance();
//       String? savedInvoicesString = prefs.getString('savedInvoices');
//       List<Map<String, dynamic>> existingInvoices = [];

//       if (savedInvoicesString != null && savedInvoicesString.isNotEmpty) {
//         try {
//           final decoded = json.decode(savedInvoicesString);
//           if (decoded is List) {
//             existingInvoices = List<Map<String, dynamic>>.from(decoded);
//           }
//         } catch (e) {
//           print('Error decoding existing invoices: $e');
//         }
//       }

//       existingInvoices.addAll(importedInvoices);
//       prefs.setString('savedInvoices', json.encode(existingInvoices));

//       // Reload the list
//       _loadSavedInvoices();
//     } catch (e) {
//       print('Error processing CSV: $e');
//       throw Exception('Error processing CSV file: $e');
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: () async {
//         Navigator.popUntil(context, (route) => route.isFirst);
//         return false;
//       },
//       child: Scaffold(
//         appBar: AppBar(
//           title: const Text(
//             'Saved Invoices',
//             style: TextStyle(color: Colors.white),
//           ),
//           flexibleSpace: Container(
//             decoration: const BoxDecoration(
//               gradient: LinearGradient(
//                 colors: [Color(0xFF2a9d8f), Color(0xFF0077b6)],
//                 begin: Alignment.topLeft,
//                 end: Alignment.bottomRight,
//               ),
//             ),
//           ),
//           leading: IconButton(
//             icon: const Icon(Icons.arrow_back),
//             onPressed: () {
//               Navigator.popUntil(context, (route) => route.isFirst);
//             },
//           ),
//           actions: [
//             PopupMenuButton<String>(
//               icon: const Icon(Icons.download, color: Colors.white),
//               onSelected: (value) {
//                 if (value == 'export_csv') {
//                   _exportToCSV();
//                 } else if (value == 'import_csv') {
//                   _importFromCSV();
//                 }
//                 // else if (value == 'export_excel') {
//                 //   _exportToExcel();
//                 // }
//               },
//               itemBuilder: (context) => [
//                 const PopupMenuItem(
//                   value: 'export_csv',
//                   child: Text('Export to CSV'),
//                 ),
//                 // const PopupMenuItem(
//                 //   value: 'export_excel',
//                 //   child: Text('Export to Excel'),
//                 // ),
//                 const PopupMenuItem(
//                   value: 'import_csv',
//                   child: Text('Import from CSV'),
//                 ),
//               ],
//             ),
//             if (_savedInvoices.isNotEmpty)
//               IconButton(
//                 icon: const Icon(Icons.delete_forever, color: Colors.red),
//                 onPressed: _deleteAllInvoices,
//                 tooltip: 'Delete All Sales Orders',
//               ),
//           ],
//         ),
//         floatingActionButton: FloatingActionButton(
//           onPressed: () {
//             Navigator.push<MaterialPageRoute>(
//               context,
//               MaterialPageRoute(builder: (context) => const InvoicePage()),
//             );
//           },
//           backgroundColor: Colors.green,
//           child: const Icon(Icons.add, color: Colors.white),
//         ),
//         body: Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: _savedInvoices.isNotEmpty
//               ? ListView.builder(
//                   itemCount: _savedInvoices.length,
//                   itemBuilder: (context, index) {
//                     final invoice = _savedInvoices[index];
//                     final double finalTotal = calculateFinalTotal(
//                       invoice['addedItems'],
//                       invoice['returnedItems'],
//                     );
//                     return Card(
//                       margin: const EdgeInsets.symmetric(vertical: 8.0),
//                       child: ListTile(
//                         title: Text(
//                           'Invoice No: ${invoice['serial'] ?? 'No Serial'}',
//                           style: const TextStyle(fontWeight: FontWeight.bold),
//                         ),
//                         subtitle: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               'Saved on: ${invoice['savedDate'] ?? 'Unknown date'} at ${invoice['savedTime'] ?? 'Unknown time'}',
//                             ),
//                             Text('Customer: ${invoice['name'] ?? 'Unknown'}'),
//                             Text('Total: Rs.${finalTotal.toStringAsFixed(2)}'),
//                           ],
//                         ),
//                         trailing: PopupMenuButton<String>(
//                           onSelected: (value) {
//                             if (value == 'edit') {
//                               _editInvoice(index);
//                             } else if (value == 'delete') {
//                               _deleteInvoice(index);
//                             } else if (value == 'sync') {
//                               _syncInvoice(index);
//                             } else if (value == 'print') {
//                               _printInvoice(index);
//                             }
//                           },
//                           itemBuilder: (context) => [
//                             const PopupMenuItem(
//                               value: 'edit',
//                               child: Text('Edit'),
//                             ),
//                             const PopupMenuItem(
//                               value: 'delete',
//                               child: Text('Delete'),
//                             ),
//                             const PopupMenuItem(
//                               value: 'sync',
//                               child: Text('Sync'),
//                             ),
//                             const PopupMenuItem(
//                               value: 'print',
//                               child: Text('Receipt'),
//                             ),
//                           ],
//                         ),
//                       ),
//                     );
//                   },
//                 )
//               : const Center(child: Text('No saved invoices')),
//         ),
//       ),
//     );
//   }
// }

import 'dart:convert';
import 'dart:io' show Platform, File, Directory;
import 'dart:math';

import 'package:csv/csv.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:excel/excel.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sales_5/Screen/InvoicePage.dart';
import 'package:sales_5/Screen/InvoicePages/Invoice.dart';
import 'package:sales_5/Screen/NewInvoice.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SavedInvoicesPage extends StatefulWidget {
  const SavedInvoicesPage({super.key});

  @override
  _SavedInvoicesPageState createState() => _SavedInvoicesPageState();
}

class _SavedInvoicesPageState extends State<SavedInvoicesPage> {
  final _storage = const FlutterSecureStorage();
  List<Map<String, dynamic>> _savedInvoices = [];
  bool _isFabOpen = false;

  @override
  void initState() {
    super.initState();
    _loadSavedInvoices();
  }

  Future<void> _loadSavedInvoices() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? savedInvoicesString = prefs.getString('savedInvoices');

    // PROPER NULL CHECKING - This is where your error is occurring
    if (savedInvoicesString == null || savedInvoicesString.isEmpty) {
      setState(() {
        _savedInvoices = [];
      });
      return;
    }

    try {
      final decoded = json.decode(savedInvoicesString);

      // ADD THIS TYPE CHECK - Ensure it's actually a List
      if (decoded is List) {
        setState(() {
          _savedInvoices = List<Map<String, dynamic>>.from(decoded);
        });
      } else {
        // If it's not a List, handle it gracefully
        print('Warning: Saved invoices is not a List, it\'s: $decoded');
        setState(() {
          _savedInvoices = [];
        });
      }
    } catch (e) {
      print('Error decoding invoices: $e');
      setState(() {
        _savedInvoices = [];
      });
    }
  }

  void _editInvoice(int index) {
    var invoice = _savedInvoices[index];
    String createdIn =
        invoice['createdIn'] ??
        'InvoicePage'; // Default to InvoicePage for backward compatibility

    if (createdIn == 'NewInvoicePage') {
      // Open in NewInvoicePage
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const NewInvoicePage(),
          settings: RouteSettings(
            arguments: {
              'invoice': {
                'invoiceNo': invoice['serial'] ?? 'No Serial',
                'name': invoice['name'] ?? 'Unknown Customer',
                'address': invoice['address'] ?? 'No Address',
                'addedItems': invoice['addedItems'] ?? [],
                'returnedItems': invoice['returnedItems'] ?? [],
                'freeIssue': invoice['freeIssue'] ?? [],
                'cash': invoice['cash'] ?? 0.0,
                'cheque': invoice['cheque'] ?? 0.0,
                'balance': invoice['balance'] ?? 0.0,
                'chequeNo': invoice['chequeNo'] ?? '',
                'chequeDate': invoice['chequeDate'] ?? '',
                'chequeBank': invoice['chequeBank'] ?? '',
                'chequeBranch': invoice['chequeBranch'] ?? '',
                'serial': invoice['serial'] ?? 'No Serial',
                'location': invoice['location'] ?? 'Location not available',
                'savedDate': invoice['savedDate'] ?? '',
                'savedTime': invoice['savedTime'] ?? '',
                'totalPrice': invoice['totalPrice'] ?? 0.0,
                'totalReturn': invoice['totalReturn'] ?? 0.0,
                'totalDiscount': invoice['totalDiscount'] ?? 0.0,
                'total': invoice['total'] ?? 0.0,
                'createdIn': invoice['createdIn'] ?? 'InvoicePage',
              },
              'index': index,
              'isEditing': true,
            },
          ),
        ),
      ).then((_) {
        _loadSavedInvoices(); // Reload invoices after editing
      });
    } else {
      // Open in InvoicePage (default)
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const InvoicePage(),
          settings: RouteSettings(
            arguments: {
              'invoice': {
                'invoiceNo': invoice['serial'] ?? 'No Serial',
                'name': invoice['name'] ?? 'Unknown Customer',
                'address': invoice['address'] ?? 'No Address',
                'addedItems': invoice['addedItems'] ?? [],
                'returnedItems': invoice['returnedItems'] ?? [],
                'freeIssue': invoice['freeIssue'] ?? [],
                'cash': invoice['cash'] ?? 0.0,
                'cheque': invoice['cheque'] ?? 0.0,
                'balance': invoice['balance'] ?? 0.0,
                'chequeNo': invoice['chequeNo'] ?? '',
                'chequeDate': invoice['chequeDate'] ?? '',
                'chequeBank': invoice['chequeBank'] ?? '',
                'chequeBranch': invoice['chequeBranch'] ?? '',
                'serial': invoice['serial'] ?? 'No Serial',
                'location': invoice['location'] ?? 'Location not available',
                'savedDate': invoice['savedDate'] ?? '',
                'savedTime': invoice['savedTime'] ?? '',
                'totalPrice': invoice['totalPrice'] ?? 0.0,
                'totalReturn': invoice['totalReturn'] ?? 0.0,
                'totalDiscount': invoice['totalDiscount'] ?? 0.0,
                'total': invoice['total'] ?? 0.0,
                'createdIn': invoice['createdIn'] ?? 'InvoicePage',
              },
              'index': index,
            },
          ),
        ),
      ).then((_) {
        _loadSavedInvoices(); // Reload invoices after editing
      });
    }
  }

  Future<void> _deleteInvoice(int index) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    // Store the serial number of the invoice being deleted
    String deletedSerial = _savedInvoices[index]['serial'] ?? '';

    // Remove the invoice from the current list
    setState(() {
      _savedInvoices.removeAt(index);
    });

    // Update serial numbers for all invoices after the deleted one
    for (int i = index; i < _savedInvoices.length; i++) {
      String currentSerial = _savedInvoices[i]['serial'] ?? '';
      String newSerial = _getPreviousSerialNumber(currentSerial);
      _savedInvoices[i]['serial'] = newSerial;
    }

    // PROPERLY HANDLE THE SAVED INVOICES STRING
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

    // Remove the deleted invoice from saved list
    if (index < savedInvoices.length) {
      savedInvoices.removeAt(index);

      // Update serial numbers in the saved list too
      for (int i = index; i < savedInvoices.length; i++) {
        String currentSerial = savedInvoices[i]['serial'] ?? '';
        String newSerial = _getPreviousSerialNumber(currentSerial);
        savedInvoices[i]['serial'] = newSerial;
      }
    }

    await prefs.setString('savedInvoices', json.encode(savedInvoices));

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Invoice deleted successfully!')),
    );
  }

  // Helper method to decrement serial number
  String _getPreviousSerialNumber(String currentSerial) {
    try {
      final parts = currentSerial.split('/');
      if (parts.length == 2) {
        final numberPart = int.tryParse(parts[1]) ?? 0;
        final newNumberPart = numberPart - 1; // Decrement the serial number
        return '${parts[0]}/${newNumberPart.toString().padLeft(5, '0')}';
      }
    } catch (e) {
      print('Error parsing serial number: $e');
    }
    return currentSerial; // Return original if parsing fails
  }

  // Helper method to increment serial number (for reference)
  String _getNextSerialNumber(String currentSerial) {
    try {
      final parts = currentSerial.split('/');
      if (parts.length == 2) {
        final numberPart = int.tryParse(parts[1]) ?? 0;
        final newNumberPart = numberPart + 1; // Increment the serial number
        return '${parts[0]}/${newNumberPart.toString().padLeft(5, '0')}';
      }
    } catch (e) {
      print('Error parsing serial number: $e');
    }
    return currentSerial; // Return original if parsing fails
  }

  String getNewSerialNumber(String currentSerial) {
    try {
      final parts = currentSerial.split('/');
      if (parts.length == 2) {
        final numberPart = int.tryParse(parts[1]) ?? 0;
        final newNumberPart = numberPart - 1; // Decrement the serial number
        return '${parts[0]}/${newNumberPart.toString().padLeft(5, '0')}';
      }
    } catch (e) {
      print('Error parsing serial number: $e');
    }
    return currentSerial; // Return original if parsing fails
  }

  String _formatDateTime(DateTime dateTime, {bool dateOnly = false}) {
    String year = dateTime.year.toString();
    String month = dateTime.month.toString().padLeft(2, '0');
    String day = dateTime.day.toString().padLeft(2, '0');
    String hour = dateTime.hour.toString().padLeft(2, '0');
    String minute = dateTime.minute.toString().padLeft(2, '0');
    String second = dateTime.second.toString().padLeft(2, '0');

    if (dateOnly) {
      return '$year-$month-$day';
    } else {
      return '$year-$month-$day $hour:$minute:$second';
    }
  }

  // Parse saved date and time to DateTime object
  DateTime? _parseSavedDateTime(String? savedDate, String? savedTime) {
    try {
      if (savedDate != null && savedTime != null) {
        // Handle different date formats (dd/MM/yyyy or yyyy-MM-dd)
        List<String> dateParts = savedDate.contains('/')
            ? savedDate.split('/')
            : savedDate.split('-');

        if (dateParts.length == 3) {
          int day, month, year;

          if (savedDate.contains('/')) {
            // Format: dd/MM/yyyy
            day = int.parse(dateParts[0]);
            month = int.parse(dateParts[1]);
            year = int.parse(dateParts[2]);
          } else {
            // Format: yyyy-MM-dd
            year = int.parse(dateParts[0]);
            month = int.parse(dateParts[1]);
            day = int.parse(dateParts[2]);
          }

          // Parse time (format: HH:mm or HH:mm:ss)
          List<String> timeParts = savedTime.split(':');
          int hour = int.parse(timeParts[0]);
          int minute = int.parse(timeParts[1]);
          int second = timeParts.length > 2 ? int.parse(timeParts[2]) : 0;

          return DateTime(year, month, day, hour, minute, second);
        }
      }
    } catch (e) {
      print('Error parsing saved date/time: $e');
    }
    return null;
  }

  Future<void> _syncInvoice(int index) async {
    String? token1 = await _storage.read(key: 'token1');
    String? token2 = await _storage.read(key: 'token2');

    final invoice = _savedInvoices[index];

    if (invoice['serial'] == null || invoice['name'] == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invoice data is incomplete. Cannot sync.'),
        ),
      );
      print('Error: Missing required invoice data.');
      return;
    }

    double finalTotal = calculateFinalTotal(
      invoice['addedItems'] ?? [],
      invoice['returnedItems'] ?? [],
    );
    double totalAmount = calculateItemTotal(invoice['addedItems'] ?? []);

    final List<Map<String, dynamic>> combinedItems = [];

    if (invoice['addedItems'] != null) {
      combinedItems.addAll(
        ((invoice['addedItems'] as List?) ?? []).map((item) {
          return {
            "itemCode": item['itemCode'] ?? '',
            "itemName": item['itemName'] ?? '',
            "itemRate": item['itemRate'] ?? '',
            "itemType": "Inventory Part",
            "itemQty": item['quantity'] ?? '',
            "itemDiscount": item['Discount'] ?? "0.00",
            "itemSubTotal": item['totalPrice'] ?? '0.00',
            "itemFTotal": item['totalPrice'] ?? '0.00',
          };
        }).toList(),
      );
    }

    if (invoice['returnedItems'] != null) {
      combinedItems.addAll(
        ((invoice['returnedItems'] as List?) ?? []).map((item) {
          return {
            "itemCode": item['itemCode'] ?? '',
            "itemName": item['itemName'] ?? '',
            "itemRate": item['itemRate'] ?? '',
            "itemQty": -(item['quantity'] ?? 0),
            "itemSubTotal": -(item['totalReturns'] ?? 0.0),
            "itemFTotal": -(item['totalReturns'] ?? 0.0),
          };
        }).toList(),
      );
    }

    if (invoice['freeIssue'] != null) {
      combinedItems.addAll(
        ((invoice['freeIssue'] as List?) ?? []).map((item) {
          return {
            "itemCode": item['itemCode'] ?? '',
            "itemName": item['itemName'] ?? '',
            "itemQty": item['quantity'] ?? '',
          };
        }).toList(),
      );
    }

    // Format date and time to required format
    String formattedDate = '';
    String formattedDateTime = '';

    try {
      // Try to parse from saved date and time
      DateTime? parsedDate = _parseSavedDateTime(
        invoice['savedDate'],
        invoice['savedTime'],
      );

      if (parsedDate != null) {
        formattedDate = _formatDateTime(parsedDate, dateOnly: true);
        formattedDateTime = _formatDateTime(parsedDate);
      } else {
        // Fallback to current date/time
        DateTime now = DateTime.now();
        formattedDate = _formatDateTime(now, dateOnly: true);
        formattedDateTime = _formatDateTime(now);
      }
    } catch (e) {
      // Fallback if parsing fails
      print('Error parsing saved date/time: $e');
      DateTime now = DateTime.now();
      formattedDate = _formatDateTime(now, dateOnly: true);
      formattedDateTime = _formatDateTime(now);
    }

    final Invoice = {
      "tokenX": token1,
      "serialNo": invoice['serial'],
      "cusName": invoice['name'] ?? 'Unknown Customer',
      "Address": invoice['address'] ?? 'No Address',
      "date": formattedDate, // Use formatted date "yyyy-MM-dd"
      "datetime":
          formattedDateTime, // Use formatted datetime "yyyy-MM-dd HH:mm:ss"
      "class": invoice['clas'] ?? '',
      "amount": totalAmount.toStringAsFixed(2),
      "discount": invoice['totalDiscount'] ?? '0.00',
      "subTotal": totalAmount.toStringAsFixed(2),
      "finalTotal": finalTotal.toStringAsFixed(2),
      "site": invoice['site'] ?? '',
      "cash": invoice['cash']?.toStringAsFixed(2) ?? '0.00',
      "cheque": invoice['cheque']?.toStringAsFixed(2) ?? '0.00',
      "balance": invoice['balance']?.toStringAsFixed(2) ?? '0.00',
      "itemdata": combinedItems,
    };

    print('Syncing the following data to the database:');
    print(json.encode(Invoice));

    try {
      final response = await http.post(
        Uri.parse('https://208.117.85.251/main_api/Api/save_synced_Inv'),
        headers: {'Content-Type': 'application/json', 'api-key': token2 ?? ''},
        body: json.encode(Invoice),
      );

      if (response.statusCode == 200) {
        // Remove the invoice without updating other serial numbers
        setState(() {
          _savedInvoices.removeAt(index);
        });

        SharedPreferences prefs = await SharedPreferences.getInstance();
        prefs.setString('savedInvoices', json.encode(_savedInvoices));

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Invoice synced successfully!')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to sync invoice. Error: ${response.body}'),
          ),
        );
        print('Failed to sync invoice. Status code: ${response.statusCode}');
        print('Response body: ${response.body}');
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('An error occurred: $e')));
      print('Exception during sync: $e');
    }
  }

  void _printInvoice(int index) {
    var invoice = _savedInvoices[index];
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Invoice(
          addedItems: List<Map<String, dynamic>>.from(
            invoice['addedItems'] ?? [],
          ),
          returnedItems: List<Map<String, dynamic>>.from(
            invoice['returnedItems'] ?? [],
          ),
          freeIssue: List<Map<String, dynamic>>.from(
            invoice['freeIssue'] ?? [],
          ),
          cash: invoice['cash'] ?? 0.0,
          cheque: invoice['cheque'] ?? 0.0,
          balance: invoice['balance'] ?? 0.0,
          totalPrice: calculateItemTotal(invoice['addedItems'] ?? []),
          totalReturn: calculateReturnTotal(invoice['returnedItems'] ?? []),
          totalDiscount: calculateDiscountTotal(invoice['addedItems'] ?? []),
          total: calculateFinalTotal(
            invoice['addedItems'] ?? [],
            invoice['returnedItems'] ?? [],
          ),
          route: invoice['serial'] ?? '',
          name: invoice['name'] ?? 'Unknown Customer',
          address: invoice['address'] ?? 'No Address',
          chequeNo: invoice['chequeNo'] ?? '',
          chequeDate: invoice['chequeDate'] ?? '',
          chequeBank: invoice['chequeBank'] ?? '',
          chequeBranch: invoice['chequeBranch'] ?? '',
          location: '',
        ),
      ),
    );
  }

  double calculateFinalTotal(
    List<dynamic> addedItems,
    List<dynamic> returnedItems,
  ) {
    double totalPrice = 0;
    double totalReturn = calculateReturnTotal(returnedItems);

    for (var item in addedItems) {
      totalPrice += (item['totalPrice'] as num?)?.toDouble() ?? 0;
    }

    return totalPrice - totalReturn;
  }

  double calculateReturnTotal(List<dynamic> returnedItems) {
    double totalReturn = 0;
    for (var item in returnedItems) {
      totalReturn += (item['totalReturns'] as num?)?.toDouble() ?? 0;
    }
    return totalReturn;
  }

  double calculateItemTotal(List<dynamic> addedItems) {
    double total = 0;
    for (var item in addedItems) {
      total += (item['totalPrice'] as num?)?.toDouble() ?? 0;
    }
    return total;
  }

  double calculateDiscountTotal(List<dynamic> addedItems) {
    double totalDiscount = 0;
    for (var item in addedItems) {
      totalDiscount += (item['Discount'] as num?)?.toDouble() ?? 0;
    }
    return totalDiscount;
  }

  Future<void> _deleteAllInvoices() async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete All Invoices'),
        content: const Text(
          'Are you sure you want to delete all saved invoices? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (shouldDelete == true) {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.remove('savedInvoices');

      setState(() {
        _savedInvoices = [];
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All invoices deleted successfully!')),
      );
    }
  }

  String _getColumnLetter(int index) {
    return String.fromCharCode(65 + index);
  }

  // Excel export function with all data in one sheet
  Future<void> _exportToExcel() async {
    if (_savedInvoices.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('No invoices to export')));
      return;
    }

    try {
      // Create Excel workbook
      var excel = Excel.createExcel();
      var sheet = excel['All Invoices Data'];

      // Add headers for comprehensive data
      List<String> headers = [
        'Invoice No',
        'Customer Name',
        'Address',
        'Date',
        'Time',
        'Item Type',
        'Item Code',
        'Item Name',
        'Quantity',
        'Rate',
        'Discount',
        'Total Amount',
        'Cash',
        'Cheque',
        'Balance',
        'Cheque No',
        'Cheque Date',
        'Cheque Bank',
        'Cheque Branch',
        'Location',
        'Total Items',
        'Total Price',
        'Total Returns',
        'Total Discount',
        'Final Total',
      ];

      // Add header row
      for (int i = 0; i < headers.length; i++) {
        var cell = sheet.cell(
          CellIndex.indexByString('${_getColumnLetter(i)}1'),
        );
        cell.value = headers[i];
        cell.cellStyle = CellStyle(
          bold: true,
          backgroundColorHex: "#2a9d8f",
          fontColorHex: "#FFFFFF",
        );
      }

      int currentRow = 2;

      // Process each invoice
      for (var invoice in _savedInvoices) {
        final double totalPrice = calculateItemTotal(
          invoice['addedItems'] ?? [],
        );
        final double totalReturn = calculateReturnTotal(
          invoice['returnedItems'] ?? [],
        );
        final double totalDiscount = calculateDiscountTotal(
          invoice['addedItems'] ?? [],
        );
        final double finalTotal = calculateFinalTotal(
          invoice['addedItems'] ?? [],
          invoice['returnedItems'] ?? [],
        );

        final addedItemsCount = (invoice['addedItems'] as List?)?.length ?? 0;
        final returnedItemsCount =
            (invoice['returnedItems'] as List?)?.length ?? 0;
        final freeIssueCount = (invoice['freeIssue'] as List?)?.length ?? 0;
        final int totalItems =
            addedItemsCount + returnedItemsCount + freeIssueCount;

        // Add customer and invoice info as the first row for this invoice
        List<dynamic> invoiceData = [
          invoice['serial'] ?? 'N/A',
          invoice['name'] ?? 'Unknown',
          invoice['address'] ?? 'N/A',
          invoice['savedDate'] ?? 'N/A',
          invoice['savedTime'] ?? 'N/A',
          'INVOICE SUMMARY', // Item Type
          '', // Item Code
          '', // Item Name
          '', // Quantity
          '', // Rate
          '', // Discount
          '', // Total Amount
          invoice['cash'] ?? 0.0,
          invoice['cheque'] ?? 0.0,
          invoice['balance'] ?? 0.0,
          invoice['chequeNo'] ?? 'N/A',
          invoice['chequeDate'] ?? 'N/A',
          invoice['chequeBank'] ?? 'N/A',
          invoice['chequeBranch'] ?? 'N/A',
          invoice['location'] ?? 'N/A',
          totalItems,
          totalPrice,
          totalReturn,
          totalDiscount,
          finalTotal,
        ];

        for (int colIndex = 0; colIndex < invoiceData.length; colIndex++) {
          var cell = sheet.cell(
            CellIndex.indexByString('${_getColumnLetter(colIndex)}$currentRow'),
          );
          cell.value = invoiceData[colIndex];

          // Style the summary row differently
          cell.cellStyle = CellStyle(bold: true, backgroundColorHex: "#E8F5E8");
        }
        currentRow++;

        // Process added items
        final addedItems = (invoice['addedItems'] as List?) ?? [];
        if (addedItems.isNotEmpty) {
          for (var item in addedItems) {
            List<dynamic> itemData = [
              invoice['serial'] ?? 'N/A',
              invoice['name'] ?? 'Unknown',
              invoice['address'] ?? 'N/A',
              invoice['savedDate'] ?? 'N/A',
              invoice['savedTime'] ?? 'N/A',
              'ADDED ITEM', // Item Type
              item['itemCode'] ?? 'N/A',
              item['itemName'] ?? 'N/A',
              item['quantity'] ?? 0,
              item['itemRate'] ?? 0.0,
              item['Discount'] ?? 0.0,
              item['totalPrice'] ?? 0.0,
              '', // Cash
              '', // Cheque
              '', // Balance
              '', // Cheque No
              '', // Cheque Date
              '', // Cheque Bank
              '', // Cheque Branch
              '', // Location
              '', // Total Items
              '', // Total Price
              '', // Total Returns
              '', // Total Discount
              '', // Final Total
            ];

            for (int colIndex = 0; colIndex < itemData.length; colIndex++) {
              var cell = sheet.cell(
                CellIndex.indexByString(
                  '${_getColumnLetter(colIndex)}$currentRow',
                ),
              );
              cell.value = itemData[colIndex];
            }
            currentRow++;
          }
        }

        // Process returned items
        final returnedItems = (invoice['returnedItems'] as List?) ?? [];
        if (returnedItems.isNotEmpty) {
          for (var item in returnedItems) {
            List<dynamic> itemData = [
              invoice['serial'] ?? 'N/A',
              invoice['name'] ?? 'Unknown',
              invoice['address'] ?? 'N/A',
              invoice['savedDate'] ?? 'N/A',
              invoice['savedTime'] ?? 'N/A',
              'RETURNED ITEM', // Item Type
              item['itemCode'] ?? 'N/A',
              item['itemName'] ?? 'N/A',
              item['quantity'] ?? 0,
              item['itemRate'] ?? 0.0,
              item['Discount'] ?? 0.0,
              item['totalReturns'] ?? 0.0,
              '', // Cash
              '', // Cheque
              '', // Balance
              '', // Cheque No
              '', // Cheque Date
              '', // Cheque Bank
              '', // Cheque Branch
              '', // Location
              '', // Total Items
              '', // Total Price
              '', // Total Returns
              '', // Total Discount
              '', // Final Total
            ];

            for (int colIndex = 0; colIndex < itemData.length; colIndex++) {
              var cell = sheet.cell(
                CellIndex.indexByString(
                  '${_getColumnLetter(colIndex)}$currentRow',
                ),
              );
              cell.value = itemData[colIndex];

              // Style returned items differently
              if (colIndex == 5) {
                // Item Type column
                cell.cellStyle = CellStyle(
                  fontColorHex: "#FF0000", // Red color for returned items
                );
              }
            }
            currentRow++;
          }
        }

        // Process free issue items
        final freeIssueItems = (invoice['freeIssue'] as List?) ?? [];
        if (freeIssueItems.isNotEmpty) {
          for (var item in freeIssueItems) {
            List<dynamic> itemData = [
              invoice['serial'] ?? 'N/A',
              invoice['name'] ?? 'Unknown',
              invoice['address'] ?? 'N/A',
              invoice['savedDate'] ?? 'N/A',
              invoice['savedTime'] ?? 'N/A',
              'FREE ISSUE', // Item Type
              item['itemCode'] ?? 'N/A',
              item['itemName'] ?? 'N/A',
              item['quantity'] ?? 0,
              '', // Rate (free items don't have rate)
              '', // Discount
              '', // Total Amount (free items don't have total)
              '', // Cash
              '', // Cheque
              '', // Balance
              '', // Cheque No
              '', // Cheque Date
              '', // Cheque Bank
              '', // Cheque Branch
              '', // Location
              '', // Total Items
              '', // Total Price
              '', // Total Returns
              '', // Total Discount
              '', // Final Total
            ];

            for (int colIndex = 0; colIndex < itemData.length; colIndex++) {
              var cell = sheet.cell(
                CellIndex.indexByString(
                  '${_getColumnLetter(colIndex)}$currentRow',
                ),
              );
              cell.value = itemData[colIndex];

              // Style free issue items differently
              if (colIndex == 5) {
                // Item Type column
                cell.cellStyle = CellStyle(
                  fontColorHex: "#0000FF", // Blue color for free items
                );
              }
            }
            currentRow++;
          }
        }

        // Add an empty row between invoices for better readability
        currentRow++;
      }

      // Auto-size columns for better readability
      for (int i = 0; i < headers.length; i++) {
        sheet.setColAutoFit(i);
      }

      // Save file to temporary directory
      final directory = await getTemporaryDirectory();
      final filePath =
          '${directory.path}/all_invoices_data_${DateTime.now().millisecondsSinceEpoch}.xlsx';

      // Save the Excel file
      var fileBytes = excel.save();
      if (fileBytes != null) {
        File(filePath)
          ..createSync(recursive: true)
          ..writeAsBytesSync(fileBytes);

        // Share the file
        await Share.shareXFiles([
          XFile(filePath),
        ], text: 'All Invoices Data Export');

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'All invoices data exported successfully in one sheet',
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to export invoices')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error exporting invoices: $e')));
      print('Error exporting to Excel: $e');
    }
  }

  // CSV export function with all data in one sheet
  Future<void> _exportToCSV() async {
    if (_savedInvoices.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('No invoices to export')));
      return;
    }

    try {
      // Create CSV content
      StringBuffer csvContent = StringBuffer();

      // Headers
      csvContent.writeln(
        'Invoice No,Customer Name,Address,Date,Time,Item Type,Item Code,Item Name,Quantity,Rate,Discount,Total Amount,Cash,Cheque,Balance,Cheque No,Cheque Date,Cheque Bank,Cheque Branch,Location,Total Items,Total Price,Total Returns,Total Discount,Final Total',
      );

      // Process each invoice
      for (var invoice in _savedInvoices) {
        final double totalPrice = calculateItemTotal(
          invoice['addedItems'] ?? [],
        );
        final double totalReturn = calculateReturnTotal(
          invoice['returnedItems'] ?? [],
        );
        final double totalDiscount = calculateDiscountTotal(
          invoice['addedItems'] ?? [],
        );
        final double finalTotal = calculateFinalTotal(
          invoice['addedItems'] ?? [],
          invoice['returnedItems'] ?? [],
        );

        final addedItemsCount = (invoice['addedItems'] as List?)?.length ?? 0;
        final returnedItemsCount =
            (invoice['returnedItems'] as List?)?.length ?? 0;
        final freeIssueCount = (invoice['freeIssue'] as List?)?.length ?? 0;
        final int totalItems =
            addedItemsCount + returnedItemsCount + freeIssueCount;

        // Escape commas in text fields
        String escapeCommas(String text) {
          if (text.contains(',')) {
            return '"$text"';
          }
          return text;
        }

        // Add invoice summary row
        csvContent.writeln(
          [
            escapeCommas(invoice['serial'] ?? 'N/A'),
            escapeCommas(invoice['name'] ?? 'Unknown'),
            escapeCommas(invoice['address'] ?? 'N/A'),
            escapeCommas(invoice['savedDate'] ?? 'N/A'),
            escapeCommas(invoice['savedTime'] ?? 'N/A'),
            'INVOICE SUMMARY',
            '', // Item Code
            '', // Item Name
            '', // Quantity
            '', // Rate
            '', // Discount
            '', // Total Amount
            invoice['cash'] ?? 0.0,
            invoice['cheque'] ?? 0.0,
            invoice['balance'] ?? 0.0,
            escapeCommas(invoice['chequeNo'] ?? 'N/A'),
            escapeCommas(invoice['chequeDate'] ?? 'N/A'),
            escapeCommas(invoice['chequeBank'] ?? 'N/A'),
            escapeCommas(invoice['chequeBranch'] ?? 'N/A'),
            escapeCommas(invoice['location'] ?? 'N/A'),
            totalItems,
            totalPrice,
            totalReturn,
            totalDiscount,
            finalTotal,
          ].join(','),
        );

        // Process added items
        final addedItems = (invoice['addedItems'] as List?) ?? [];
        if (addedItems.isNotEmpty) {
          for (var item in addedItems) {
            csvContent.writeln(
              [
                escapeCommas(invoice['serial'] ?? 'N/A'),
                escapeCommas(invoice['name'] ?? 'Unknown'),
                escapeCommas(invoice['address'] ?? 'N/A'),
                escapeCommas(invoice['savedDate'] ?? 'N/A'),
                escapeCommas(invoice['savedTime'] ?? 'N/A'),
                'ADDED ITEM',
                escapeCommas(item['itemCode'] ?? 'N/A'),
                escapeCommas(item['itemName'] ?? 'N/A'),
                item['quantity'] ?? 0,
                item['itemRate'] ?? 0.0,
                item['Discount'] ?? 0.0,
                item['totalPrice'] ?? 0.0,
                '', // Cash
                '', // Cheque
                '', // Balance
                '', // Cheque No
                '', // Cheque Date
                '', // Cheque Bank
                '', // Cheque Branch
                '', // Location
                '', // Total Items
                '', // Total Price
                '', // Total Returns
                '', // Total Discount
                '', // Final Total
              ].join(','),
            );
          }
        }

        // Process returned items
        final returnedItems = (invoice['returnedItems'] as List?) ?? [];
        if (returnedItems.isNotEmpty) {
          for (var item in returnedItems) {
            csvContent.writeln(
              [
                escapeCommas(invoice['serial'] ?? 'N/A'),
                escapeCommas(invoice['name'] ?? 'Unknown'),
                escapeCommas(invoice['address'] ?? 'N/A'),
                escapeCommas(invoice['savedDate'] ?? 'N/A'),
                escapeCommas(invoice['savedTime'] ?? 'N/A'),
                'RETURNED ITEM',
                escapeCommas(item['itemCode'] ?? 'N/A'),
                escapeCommas(item['itemName'] ?? 'N/A'),
                item['quantity'] ?? 0,
                item['itemRate'] ?? 0.0,
                item['Discount'] ?? 0.0,
                item['totalReturns'] ?? 0.0,
                '', // Cash
                '', // Cheque
                '', // Balance
                '', // Cheque No
                '', // Cheque Date
                '', // Cheque Bank
                '', // Cheque Branch
                '', // Location
                '', // Total Items
                '', // Total Price
                '', // Total Returns
                '', // Total Discount
                '', // Final Total
              ].join(','),
            );
          }
        }

        // Process free issue items
        final freeIssueItems = (invoice['freeIssue'] as List?) ?? [];
        if (freeIssueItems.isNotEmpty) {
          for (var item in freeIssueItems) {
            csvContent.writeln(
              [
                escapeCommas(invoice['serial'] ?? 'N/A'),
                escapeCommas(invoice['name'] ?? 'Unknown'),
                escapeCommas(invoice['address'] ?? 'N/A'),
                escapeCommas(invoice['savedDate'] ?? 'N/A'),
                escapeCommas(invoice['savedTime'] ?? 'N/A'),
                'FREE ISSUE',
                escapeCommas(item['itemCode'] ?? 'N/A'),
                escapeCommas(item['itemName'] ?? 'N/A'),
                item['quantity'] ?? 0,
                '', // Rate
                '', // Discount
                '', // Total Amount
                '', // Cash
                '', // Cheque
                '', // Balance
                '', // Cheque No
                '', // Cheque Date
                '', // Cheque Bank
                '', // Cheque Branch
                '', // Location
                '', // Total Items
                '', // Total Price
                '', // Total Returns
                '', // Total Discount
                '', // Final Total
              ].join(','),
            );
          }
        }

        // Add an empty row between invoices
        csvContent.writeln('');
      }

      // Save file to temporary directory
      final directory = await getTemporaryDirectory();
      final filePath =
          '${directory.path}/all_invoices_data_${DateTime.now().millisecondsSinceEpoch}.csv';

      // Write CSV content to file
      File(filePath)
        ..createSync(recursive: true)
        ..writeAsStringSync(csvContent.toString());

      // Share the file
      await Share.shareXFiles([
        XFile(filePath),
      ], text: 'All Invoices Data Export');

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('All invoices data exported successfully in one sheet'),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error exporting invoices: $e')));
      print('Error exporting to CSV: $e');
    }
  }

  // Permission handling function
  Future<bool> _requestStoragePermission() async {
    if (!Platform.isAndroid) {
      return true; // For non-Android platforms, return true
    }

    try {
      // Check device info to determine Android version
      final androidInfo = await DeviceInfoPlugin().androidInfo;
      final sdkInt = androidInfo.version.sdkInt;

      if (sdkInt >= 33) {
        // Android 13+ - Use photo picker or request READ_MEDIA_IMAGES
        var status = await Permission.photos.status;
        if (status.isDenied) {
          status = await Permission.photos.request();
        }
        return status.isGranted;
      } else if (sdkInt >= 30) {
        // Android 11+ - Use scoped storage or request MANAGE_EXTERNAL_STORAGE
        var status = await Permission.manageExternalStorage.status;
        if (status.isDenied) {
          status = await Permission.manageExternalStorage.request();

          if (status.isPermanentlyDenied) {
            // Guide user to app settings
            bool openSettings =
                await showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Permission Required'),
                    content: const Text(
                      'Storage access is required. Please enable "Allow management of all files" in app settings.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Open Settings'),
                      ),
                    ],
                  ),
                ) ??
                false;

            if (openSettings) {
              await openAppSettings();
            }
          }
        }
        return status.isGranted;
      } else {
        // Android 10 and below - Use traditional storage permissions
        var status = await Permission.storage.status;
        if (status.isDenied) {
          status = await Permission.storage.request();
        }
        return status.isGranted;
      }
    } catch (e) {
      print('Error requesting storage permission: $e');
      return false;
    }
  }

  // Import function using file_selector with better error handling
  Future<void> _importFromCSV() async {
    try {
      // Request storage permission first
      bool hasPermission = await _requestStoragePermission();

      if (!hasPermission) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Storage permission is required to import files'),
          ),
        );
        return;
      }

      // Use file_selector to pick CSV file
      final XFile? file = await openFile(
        acceptedTypeGroups: [
          XTypeGroup(
            label: 'CSV files',
            extensions: ['csv', 'txt'],
            mimeTypes: ['text/csv', 'text/plain'],
          ),
        ],
      );

      if (file != null) {
        // Show loading indicator
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) =>
              const Center(child: CircularProgressIndicator()),
        );

        try {
          String csvContent = await file.readAsString();

          // Check if file is empty
          if (csvContent.isEmpty) {
            Navigator.pop(context); // Close loading dialog
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('The selected file is empty')),
            );
            return;
          }

          print('File content length: ${csvContent.length}');
          print(
            'First 200 characters: ${csvContent.substring(0, min(200, csvContent.length))}',
          );

          // Process the CSV content
          await _processCSVContent(csvContent);

          // Close loading dialog
          Navigator.pop(context);

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Invoices imported successfully')),
          );
        } catch (e) {
          Navigator.pop(context); // Close loading dialog
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error processing file: $e')));
          print('Error reading/processing file: $e');
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error importing invoices: $e')));
      print('Error importing from CSV: $e');
    }
  }

  // Process CSV content with improved parsing for invoices
  Future<void> _processCSVContent(String csvContent) async {
    try {
      // Remove any BOM (Byte Order Mark) characters that might be present
      if (csvContent.startsWith('\uFEFF')) {
        csvContent = csvContent.substring(1);
      }

      // Parse CSV content
      final csvTable = CsvToListConverter(
        shouldParseNumbers: false, // Keep all values as strings for processing
        eol: '\n', // Use standard line ending
      ).convert(csvContent);

      if (csvTable.isEmpty || csvTable.length < 2) {
        throw Exception('CSV file is empty or contains only headers');
      }

      // Get headers to understand the CSV structure
      List<dynamic> headers = csvTable[0];
      print('CSV Headers: $headers');

      // Parse CSV and create invoices
      List<Map<String, dynamic>> importedInvoices = [];
      Map<String, dynamic> currentInvoice = {};
      List<Map<String, dynamic>> currentAddedItems = [];
      List<Map<String, dynamic>> currentReturnedItems = [];
      List<Map<String, dynamic>> currentFreeIssueItems = [];
      String currentSerial = '';

      // Start from row 1 (skip headers)
      for (int i = 1; i < csvTable.length; i++) {
        List<dynamic> row = csvTable[i];

        // Skip empty rows
        if (row.isEmpty ||
            row.every((cell) => cell.toString().trim().isEmpty)) {
          continue;
        }

        // Get the serial number from the row
        String rowSerial = row.isNotEmpty ? row[0].toString().trim() : '';

        // Check if this is a new invoice (new serial number or summary row)
        if (rowSerial.isNotEmpty && rowSerial != currentSerial) {
          // If we have a previous invoice, save it
          if (currentInvoice.isNotEmpty) {
            currentInvoice['addedItems'] = List.from(currentAddedItems);
            currentInvoice['returnedItems'] = List.from(currentReturnedItems);
            currentInvoice['freeIssue'] = List.from(currentFreeIssueItems);
            importedInvoices.add(Map.from(currentInvoice));

            currentAddedItems.clear();
            currentReturnedItems.clear();
            currentFreeIssueItems.clear();
          }

          currentSerial = rowSerial;

          // Parse location data from CSV format
          String locationData = row.length > 19
              ? row[19].toString().trim()
              : '';
          String formattedLocation = 'Location not available';

          if (locationData.isNotEmpty && locationData != 'N/A') {
            // Handle both formats: "Lat: X, Long: Y" and "Address: Lat: X, Long: Y"
            if (locationData.contains('Lat:') &&
                locationData.contains('Long:')) {
              if (!locationData.contains('Address:')) {
                // Add "Address: " prefix if it's missing
                formattedLocation = 'Address: $locationData';
              } else {
                formattedLocation = locationData;
              }
            }
          }

          // Create new invoice from summary row
          currentInvoice = {
            'serial': rowSerial,
            'name': row.length > 1 ? row[1].toString().trim() : 'Unknown',
            'address': row.length > 2 ? row[2].toString().trim() : 'No Address',
            'savedDate': row.length > 3
                ? row[3].toString().trim()
                : DateTime.now().toString().split(' ')[0],
            'savedTime': row.length > 4
                ? row[4].toString().trim()
                : DateTime.now().toString().split(' ')[1],
            'cash': row.length > 12
                ? double.tryParse(row[12].toString().replaceAll(',', '')) ?? 0.0
                : 0.0,
            'cheque': row.length > 13
                ? double.tryParse(row[13].toString().replaceAll(',', '')) ?? 0.0
                : 0.0,
            'balance': row.length > 14
                ? double.tryParse(row[14].toString().replaceAll(',', '')) ?? 0.0
                : 0.0,
            'chequeNo': row.length > 15 ? row[15].toString().trim() : '',
            'chequeDate': row.length > 16 ? row[16].toString().trim() : '',
            'chequeBank': row.length > 17 ? row[17].toString().trim() : '',
            'chequeBranch': row.length > 18 ? row[18].toString().trim() : '',
            'location': formattedLocation,
            'addedItems': [],
            'returnedItems': [],
            'freeIssue': [],
            'totalPrice': row.length > 21
                ? double.tryParse(row[21].toString().replaceAll(',', '')) ?? 0.0
                : 0.0,
            'totalReturn': row.length > 22
                ? double.tryParse(row[22].toString().replaceAll(',', '')) ?? 0.0
                : 0.0,
            'totalDiscount': row.length > 23
                ? double.tryParse(row[23].toString().replaceAll(',', '')) ?? 0.0
                : 0.0,
            'total': row.length > 24
                ? double.tryParse(row[24].toString().replaceAll(',', '')) ?? 0.0
                : 0.0,
          };
        }
        // Check if this is an item row
        else if (row.length > 5 && row[5]?.toString().isNotEmpty == true) {
          String itemType = row[5].toString().trim();

          if (itemType == 'ADDED ITEM' ||
              (itemType != 'RETURNED ITEM' &&
                  itemType != 'FREE ISSUE' &&
                  row[6]?.toString().isNotEmpty == true &&
                  row[7]?.toString().isNotEmpty == true)) {
            // Add item to current invoice
            Map<String, dynamic> item = {
              'itemCode': row.length > 6 ? row[6].toString().trim() : '',
              'itemName': row.length > 7 ? row[7].toString().trim() : '',
              'quantity': row.length > 8
                  ? double.tryParse(row[8].toString().replaceAll(',', '')) ??
                        0.0
                  : 0.0,
              'itemRate': row.length > 9
                  ? double.tryParse(row[9].toString().replaceAll(',', '')) ??
                        0.0
                  : 0.0,
              'Discount': row.length > 10
                  ? double.tryParse(row[10].toString().replaceAll(',', '')) ??
                        0.0
                  : 0.0,
              'totalPrice': row.length > 11
                  ? double.tryParse(row[11].toString().replaceAll(',', '')) ??
                        0.0
                  : 0.0,
            };
            currentAddedItems.add(item);
          } else if (itemType == 'RETURNED ITEM') {
            // Add returned item to current invoice
            Map<String, dynamic> item = {
              'itemCode': row.length > 6 ? row[6].toString().trim() : '',
              'itemName': row.length > 7 ? row[7].toString().trim() : '',
              'quantity': row.length > 8
                  ? double.tryParse(row[8].toString().replaceAll(',', '')) ??
                        0.0
                  : 0.0,
              'itemRate': row.length > 9
                  ? double.tryParse(row[9].toString().replaceAll(',', '')) ??
                        0.0
                  : 0.0,
              'Discount': row.length > 10
                  ? double.tryParse(row[10].toString().replaceAll(',', '')) ??
                        0.0
                  : 0.0,
              'totalReturns': row.length > 11
                  ? double.tryParse(row[11].toString().replaceAll(',', '')) ??
                        0.0
                  : 0.0,
            };
            currentReturnedItems.add(item);
          } else if (itemType == 'FREE ISSUE') {
            // Add free issue item to current invoice
            Map<String, dynamic> item = {
              'itemCode': row.length > 6 ? row[6].toString().trim() : '',
              'itemName': row.length > 7 ? row[7].toString().trim() : '',
              'quantity': row.length > 8
                  ? double.tryParse(row[8].toString().replaceAll(',', '')) ??
                        0.0
                  : 0.0,
            };
            currentFreeIssueItems.add(item);
          }
        }
      }

      // Add the last invoice
      if (currentInvoice.isNotEmpty) {
        currentInvoice['addedItems'] = List.from(currentAddedItems);
        currentInvoice['returnedItems'] = List.from(currentReturnedItems);
        currentInvoice['freeIssue'] = List.from(currentFreeIssueItems);
        importedInvoices.add(Map.from(currentInvoice));
      }

      if (importedInvoices.isEmpty) {
        throw Exception('No valid invoices found in CSV file');
      }

      print('Successfully parsed ${importedInvoices.length} invoices');
      for (var invoice in importedInvoices) {
        print(
          'Invoice: ${invoice['serial']} with ${invoice['addedItems']?.length ?? 0} added items, ${invoice['returnedItems']?.length ?? 0} returned items, ${invoice['freeIssue']?.length ?? 0} free items',
        );
      }

      // Save imported invoices
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? savedInvoicesString = prefs.getString('savedInvoices');
      List<Map<String, dynamic>> existingInvoices = [];

      if (savedInvoicesString != null && savedInvoicesString.isNotEmpty) {
        try {
          final decoded = json.decode(savedInvoicesString);
          if (decoded is List) {
            existingInvoices = List<Map<String, dynamic>>.from(decoded);
          }
        } catch (e) {
          print('Error decoding existing invoices: $e');
        }
      }

      existingInvoices.addAll(importedInvoices);
      prefs.setString('savedInvoices', json.encode(existingInvoices));

      // Reload the list
      _loadSavedInvoices();
    } catch (e) {
      print('Error processing CSV: $e');
      throw Exception('Error processing CSV file: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (_isFabOpen) {
          setState(() => _isFabOpen = false);
          return false;
        }
        Navigator.popUntil(context, (route) => route.isFirst);
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Saved Invoices',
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
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.popUntil(context, (route) => route.isFirst);
            },
          ),
          actions: [
            PopupMenuButton<String>(
              icon: const Icon(Icons.download, color: Colors.white),
              onSelected: (value) {
                if (value == 'export_csv') {
                  _exportToCSV();
                } else if (value == 'import_csv') {
                  _importFromCSV();
                } else if (value == 'export_excel') {
                  _exportToExcel();
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'export_excel',
                  child: Row(
                    children: [
                      Icon(Icons.table_chart, color: Colors.blue),
                      SizedBox(width: 8),
                      Text('Export to Excel'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'export_csv',
                  child: Row(
                    children: [
                      Icon(Icons.description, color: Colors.green),
                      SizedBox(width: 8),
                      Text('Export to CSV'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'import_csv',
                  child: Row(
                    children: [
                      Icon(Icons.file_upload, color: Colors.orange),
                      SizedBox(width: 8),
                      Text('Import from CSV'),
                    ],
                  ),
                ),
              ],
            ),
            if (_savedInvoices.isNotEmpty)
              IconButton(
                icon: const Icon(Icons.delete_forever, color: Colors.white),
                onPressed: _deleteAllInvoices,
                tooltip: 'Delete All Sales Orders',
              ),
          ],
        ),
        floatingActionButton: _buildFloatingActionButton(),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: _savedInvoices.isNotEmpty
              ? ListView.builder(
                  itemCount: _savedInvoices.length,
                  itemBuilder: (context, index) {
                    final invoice = _savedInvoices[index];
                    final double finalTotal = calculateFinalTotal(
                      invoice['addedItems'] ?? [],
                      invoice['returnedItems'] ?? [],
                    );

                    // Get item counts
                    final addedItemsCount =
                        (invoice['addedItems'] as List?)?.length ?? 0;
                    final returnedItemsCount =
                        (invoice['returnedItems'] as List?)?.length ?? 0;
                    final freeIssueCount =
                        (invoice['freeIssue'] as List?)?.length ?? 0;

                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 8.0),
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        leading: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.receipt_long,
                            color: Theme.of(context).primaryColor,
                            size: 28,
                          ),
                        ),
                        title: Text(
                          '${invoice['serial'] ?? 'No Serial'}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text(
                              '${invoice['name'] ?? 'Unknown Customer'}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${invoice['savedDate'] ?? ''} • ${invoice['savedTime'] ?? ''}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                _buildItemCountBadge(
                                  addedItemsCount,
                                  'Sold',
                                  Colors.green,
                                ),
                                const SizedBox(width: 6),
                                _buildItemCountBadge(
                                  returnedItemsCount,
                                  'Returned',
                                  Colors.orange,
                                ),
                                const SizedBox(width: 6),
                                _buildItemCountBadge(
                                  freeIssueCount,
                                  'Free',
                                  Colors.blue,
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Rs. ${finalTotal.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                        trailing: PopupMenuButton<String>(
                          icon: const Icon(Icons.more_vert),
                          onSelected: (value) {
                            if (value == 'edit') {
                              _editInvoice(index);
                            } else if (value == 'delete') {
                              _deleteInvoice(index);
                            } else if (value == 'sync') {
                              _syncInvoice(index);
                            } else if (value == 'print') {
                              _printInvoice(index);
                            }
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem(
                              value: 'edit',
                              child: Row(
                                children: [
                                  Icon(Icons.edit, color: Colors.blue),
                                  SizedBox(width: 8),
                                  Text('Edit'),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'print',
                              child: Row(
                                children: [
                                  Icon(Icons.print, color: Colors.purple),
                                  SizedBox(width: 8),
                                  Text('Receipt'),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'sync',
                              child: Row(
                                children: [
                                  Icon(Icons.cloud_upload, color: Colors.green),
                                  SizedBox(width: 8),
                                  Text('Sync'),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'delete',
                              child: Row(
                                children: [
                                  Icon(Icons.delete, color: Colors.red),
                                  SizedBox(width: 8),
                                  Text('Delete'),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                )
              : Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.receipt_long,
                        size: 64,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No saved invoices',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Create your first invoice to get started',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildItemCountBadge(int count, String label, Color color) {
    if (count == 0) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        '$count $label',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  Widget _buildFloatingActionButton() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // if (_isFabOpen) ...[
        //   // New Invoice Option
        //   ScaleTransition(
        //     scale: CurvedAnimation(
        //       parent: AlwaysStoppedAnimation(_isFabOpen ? 1.0 : 0.0),
        //       curve: Curves.easeInOut,
        //     ),
        //     child: FloatingActionButton.extended(
        //       heroTag: 'newInvoice',
        //       onPressed: () {
        //         setState(() => _isFabOpen = false);
        //         Navigator.push(
        //           context,
        //           MaterialPageRoute(
        //             builder: (context) => const NewInvoicePage(),
        //           ),
        //         );
        //       },
        //       backgroundColor: Colors.blue,
        //       foregroundColor: Colors.white,
        //       icon: const Icon(Icons.add_circle_outline),
        //       label: const Text('New Invoice'),
        //     ),
        //   ),
        //   const SizedBox(height: 16),
        //   // Classic Invoice Option
        //   ScaleTransition(
        //     scale: CurvedAnimation(
        //       parent: AlwaysStoppedAnimation(_isFabOpen ? 1.0 : 0.0),
        //       curve: Curves.easeInOut,
        //     ),
        //     child: FloatingActionButton.extended(
        //       heroTag: 'classicInvoice',
        //       onPressed: () {
        //         setState(() => _isFabOpen = false);
        //         Navigator.push(
        //           context,
        //           MaterialPageRoute(builder: (context) => const InvoicePage()),
        //         );
        //       },
        //       backgroundColor: Colors.green,
        //       foregroundColor: Colors.white,
        //       icon: const Icon(Icons.receipt),
        //       label: const Text('Classic Invoice'),
        //     ),
        //   ),
        //   const SizedBox(height: 16),
        // ],
        // Main FAB
        FloatingActionButton(
          onPressed: () {
            setState(() => _isFabOpen = false);
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const InvoicePage()),
            );
          },
          backgroundColor: _isFabOpen
              ? Colors.red
              : Theme.of(context).primaryColor,
          child: AnimatedRotation(
            turns: _isFabOpen ? 0.125 : 0,
            duration: const Duration(milliseconds: 300),
            child: Icon(
              _isFabOpen ? Icons.close : Icons.add,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}
