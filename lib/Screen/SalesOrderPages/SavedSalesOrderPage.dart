// import 'dart:convert';

// import 'package:flutter/material.dart';
// import 'package:flutter_secure_storage/flutter_secure_storage.dart';
// import 'package:http/http.dart' as http;
// import 'package:sales/Screen/SalesOrderPage.dart';
// import 'package:sales/Screen/SalesOrderPages/SalesOrder.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:url_launcher/url_launcher.dart';

// class SavedSalesOrderPage extends StatefulWidget {
//   const SavedSalesOrderPage({super.key});

//   @override
//   _SavedSalesOrderPageState createState() => _SavedSalesOrderPageState();
// }

// class _SavedSalesOrderPageState extends State<SavedSalesOrderPage> {
//   final _storage = const FlutterSecureStorage();
//   List<Map<String, dynamic>> _savedSalesOrders = [];
//   bool _isLoading = true;

//   @override
//   void initState() {
//     super.initState();
//     _loadSavedSalesOrders();
//   }

//   Future<void> _loadSavedSalesOrders() async {
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     String? savedSalesOrdersString = prefs.getString('savedSalesOrders');

//     // Check if the string is null or empty
//     if (savedSalesOrdersString == null || savedSalesOrdersString.isEmpty) {
//       setState(() {
//         _savedSalesOrders = [];
//         _isLoading = false;
//       });
//       return;
//     }

//     try {
//       final decoded = json.decode(savedSalesOrdersString);
//       if (decoded is List) {
//         setState(() {
//           _savedSalesOrders = List<Map<String, dynamic>>.from(decoded);
//           _isLoading = false;
//         });
//       } else {
//         setState(() {
//           _savedSalesOrders = [];
//           _isLoading = false;
//         });
//       }
//     } catch (e) {
//       print('Error decoding sales orders: $e');
//       setState(() {
//         _savedSalesOrders = [];
//         _isLoading = false;
//       });
//     }
//   }

//   void _editSalesOrder(int index) {
//     var salesOrder = _savedSalesOrders[index];
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (context) => const SalesOrderPage(),
//         settings: RouteSettings(
//           arguments: {
//             'salesOrder': {
//               'serial': salesOrder['serial'] ?? 'No Serial',
//               'name': salesOrder['name'] ?? 'Unknown Customer',
//               'address': salesOrder['address'] ?? 'No Address',
//               'addedItems': salesOrder['addedItems'] ?? [],
//               'location': salesOrder['location'] ?? 'Location not available',
//               'savedDate': salesOrder['savedDate'] ?? '',
//               'savedTime': salesOrder['savedTime'] ?? '',
//               'totalPrice': salesOrder['totalPrice'] ?? 0.0,
//               'totalDiscount': salesOrder['totalDiscount'] ?? 0.0,
//               'total': salesOrder['total'] ?? 0.0,
//             },
//             'index': index,
//           },
//         ),
//       ),
//     ).then((_) {
//       // Reload the saved sales orders when returning from edit
//       _loadSavedSalesOrders();
//     });
//   }

//   Future<void> _deleteSalesOrder(int index) async {
//     SharedPreferences prefs = await SharedPreferences.getInstance();

//     setState(() {
//       _savedSalesOrders.removeAt(index);

//       // Update serial numbers for all sales orders after the deleted one
//       for (int i = index; i < _savedSalesOrders.length; i++) {
//         if (_savedSalesOrders[i]['serial'] != null) {
//           _savedSalesOrders[i]['serial'] = getNewSerialNumber(
//             _savedSalesOrders[i]['serial'],
//           );
//         }
//       }
//     });

//     prefs.setString('savedSalesOrders', json.encode(_savedSalesOrders));

//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(content: Text('Sales order deleted successfully!')),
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

//   Future<void> _syncSalesOrder(int index) async {
//     String? token1 = await _storage.read(key: 'token1');
//     String? token2 = await _storage.read(key: 'token2');

//     final salesOrder = _savedSalesOrders[index];

//     if (salesOrder['serial'] == null || salesOrder['name'] == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Sales order data is incomplete. Cannot sync.'),
//         ),
//       );
//       print('Error: Missing required sales order data.');
//       return;
//     }

//     double totalAmount = calculateItemTotal(salesOrder['addedItems']);

//     final List<Map<String, dynamic>> combinedItems = [];

//     if (salesOrder['addedItems'] != null) {
//       combinedItems.addAll(
//         (salesOrder['addedItems'] as List).map((item) {
//           return {
//             "itemCode": item['itemCode'] ?? '', // Ensure this is not empty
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

//     // Prepare location data for sync
//     final locationData = salesOrder['location'] ?? 'Location not available';
//     double lat = 0;
//     double lng = 0;
//     String address = 'Location not available';

//     try {
//       if (locationData.isNotEmpty && locationData != 'Location not available') {
//         final parts = locationData.split(':');
//         if (parts.length >= 3) {
//           lat = double.tryParse(parts[1].split(',')[0].trim()) ?? 0;
//           lng = double.tryParse(parts[2].trim()) ?? 0;
//           address = parts[0].trim();
//         }
//       }
//     } catch (e) {
//       print('Error parsing location: $e');
//     }

//     final payload = {
//       "tokenX": token1,
//       "serialNo": salesOrder['serial'],
//       "cusName": salesOrder['name'] ?? 'Unknown Customer',
//       "Address": salesOrder['address'] ?? 'No Address',
//       "date": salesOrder['date'] ?? DateTime.now().toIso8601String(),
//       "datetime": salesOrder['datetime'] ?? DateTime.now().toIso8601String(),
//       "amount": totalAmount.toStringAsFixed(2),
//       "discount": salesOrder['totalDiscount'] ?? '0.00',
//       "subTotal": totalAmount.toStringAsFixed(2),
//       "finalTotal": totalAmount.toStringAsFixed(2),

//       "location": locationData,
//       "latitude": lat.toString(),
//       "longitude": lng.toString(),

//       // "address": address,
//       "itemdata": combinedItems,

//       //"location": locationData, // Include location data
//     };

//     print('Syncing the following sales order data to the database:');
//     print(json.encode(payload));

//     try {
//       final response = await http.post(
//         Uri.parse('https://www.cloudaccountz.com/main_api/Api/save_synced_Jo'),
//         headers: {'Content-Type': 'application/json', 'api-key': ?token2},
//         body: json.encode(payload),
//       );

//       if (response.statusCode == 200) {
//         // Remove without updating other serial numbers
//         setState(() {
//           _savedSalesOrders.removeAt(index);
//         });

//         SharedPreferences prefs = await SharedPreferences.getInstance();
//         prefs.setString('savedSalesOrders', json.encode(_savedSalesOrders));

//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Sales order synced successfully!')),
//         );
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text(
//               'Failed to sync sales order. Error: ${response.body}',
//             ),
//           ),
//         );
//         print(
//           'Failed to sync sales order. Status code: ${response.statusCode}',
//         );
//         print('Response body: ${response.body}');
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('An error occurred: $e')));
//       print('Exception during sync: $e');
//     }
//   }

//   void _printSalesOrder(int index) {
//     var salesOrder = _savedSalesOrders[index];
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (context) => SalesOrder(
//           addedItems: List<Map<String, dynamic>>.from(
//             salesOrder['addedItems'] ?? [],
//           ),
//           returnedItems: const [],
//           freeIssue: const [],
//           cash: 0.0,
//           cheque: 0.0,
//           balance: 0.0,
//           totalPrice: calculateItemTotal(salesOrder['addedItems']),
//           totalReturn: 0.0,
//           totalDiscount: calculateDiscountTotal(salesOrder['addedItems']),
//           total: calculateItemTotal(salesOrder['addedItems']),
//           route: salesOrder['serial'] ?? '',
//           name: salesOrder['name'] ?? 'Unknown Customer',
//           address: salesOrder['address'] ?? 'No Address',
//           location:
//               salesOrder['location'] ??
//               'Location not available', // Add location to invoice
//           chequeNo: '',
//           chequeDate: '',
//           chequeBank: '',
//           chequeBranch: '',
//         ),
//       ),
//     );
//   }

//   void _viewLocationOnMap(int index) async {
//     final salesOrder = _savedSalesOrders[index];
//     final location = salesOrder['location'] ?? '';

//     if (location.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('No location data available')),
//       );
//       return;
//     }

//     try {
//       final parts = location.split(':');
//       if (parts.length < 2) throw Exception('Invalid location format');

//       final lat = parts[1].split(',')[0].trim();
//       final lng = parts[2].trim();

//       final String googleMapsUrl =
//           "https://www.google.com/maps/search/?api=1&query=$lat,$lng";

//       if (await canLaunch(googleMapsUrl)) {
//         await launch(googleMapsUrl);
//       } else {
//         throw 'Could not launch maps';
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('Error opening map: $e')));
//     }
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

//   Future<void> _deleteAllSalesOrders() async {
//     final shouldDelete = await showDialog<bool>(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Delete All Sales Orders'),
//         content: const Text(
//           'Are you sure you want to delete all saved sales orders? This action cannot be undone.',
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
//       await prefs.remove('savedSalesOrders');

//       setState(() {
//         _savedSalesOrders = [];
//       });

//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('All sales orders deleted successfully!')),
//       );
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
//             'Saved Sales Orders',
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
//             if (_savedSalesOrders.isNotEmpty)
//               IconButton(
//                 icon: const Icon(Icons.delete_forever, color: Colors.red),
//                 onPressed: _deleteAllSalesOrders,
//                 tooltip: 'Delete All Sales Orders',
//               ),
//           ],
//         ),
//         floatingActionButton: FloatingActionButton(
//           onPressed: () {
//             Navigator.push<MaterialPageRoute>(
//               context,
//               MaterialPageRoute(builder: (context) => const SalesOrderPage()),
//             );
//           },
//           backgroundColor: Colors.green,
//           child: const Icon(Icons.add, color: Colors.white),
//         ),
//         body: _isLoading
//             ? const Center(child: CircularProgressIndicator())
//             : Padding(
//                 padding: const EdgeInsets.all(16.0),
//                 child: _savedSalesOrders.isNotEmpty
//                     ? ListView.builder(
//                         itemCount: _savedSalesOrders.length,
//                         itemBuilder: (context, index) {
//                           final salesOrder = _savedSalesOrders[index];
//                           final double total = calculateItemTotal(
//                             salesOrder['addedItems'],
//                           );
//                           return Card(
//                             margin: const EdgeInsets.symmetric(vertical: 8.0),
//                             child: ListTile(
//                               title: Text(
//                                 'SO No: ${salesOrder['serial'] ?? 'No Serial'}',
//                                 style: const TextStyle(
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                               ),
//                               subtitle: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Text(
//                                     'Saved on : ${salesOrder['savedDate'] ?? 'Unknown date'} at ${salesOrder['savedTime'] ?? 'Unknown time'}',
//                                   ),
//                                   Text(
//                                     'Customer: ${salesOrder['name'] ?? 'Unknown'}',
//                                   ),
//                                   Text('Total: Rs.${total.toStringAsFixed(2)}'),
//                                   if (salesOrder['location'] != null)
//                                     InkWell(
//                                       onTap: () => _viewLocationOnMap(index),
//                                       child: Text(
//                                         'Location: ${salesOrder['location']}',
//                                         style: const TextStyle(
//                                           color: Colors.blue,
//                                         ),
//                                       ),
//                                     ),
//                                 ],
//                               ),
//                               trailing: PopupMenuButton<String>(
//                                 onSelected: (value) {
//                                   if (value == 'edit') {
//                                     _editSalesOrder(index);
//                                   } else if (value == 'delete') {
//                                     _deleteSalesOrder(index);
//                                   } else if (value == 'sync') {
//                                     _syncSalesOrder(index);
//                                   } else if (value == 'print') {
//                                     _printSalesOrder(index);
//                                   } else if (value == 'view_map') {
//                                     _viewLocationOnMap(index);
//                                   }
//                                 },
//                                 itemBuilder: (context) => [
//                                   const PopupMenuItem(
//                                     value: 'edit',
//                                     child: Text('Edit'),
//                                   ),
//                                   const PopupMenuItem(
//                                     value: 'delete',
//                                     child: Text('Delete'),
//                                   ),
//                                   const PopupMenuItem(
//                                     value: 'sync',
//                                     child: Text('Sync'),
//                                   ),
//                                   const PopupMenuItem(
//                                     value: 'print',
//                                     child: Text('Receipt'),
//                                   ),
//                                   if (salesOrder['location'] != null)
//                                     const PopupMenuItem(
//                                       value: 'view_map',
//                                       child: Text('View Map'),
//                                     ),
//                                 ],
//                               ),
//                             ),
//                           );
//                         },
//                       )
//                     : const Center(child: Text('No saved sales orders')),
//               ),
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
import 'package:sales_5/Screen/SalesOrderPage.dart';
import 'package:sales_5/Screen/SalesOrderPages/SalesOrder.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class SavedSalesOrderPage extends StatefulWidget {
  const SavedSalesOrderPage({super.key});

  @override
  _SavedSalesOrderPageState createState() => _SavedSalesOrderPageState();
}

class _SavedSalesOrderPageState extends State<SavedSalesOrderPage> {
  final _storage = const FlutterSecureStorage();
  List<Map<String, dynamic>> _savedSalesOrders = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSavedSalesOrders();
  }

  Future<void> _loadSavedSalesOrders() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? savedSalesOrdersString = prefs.getString('savedSalesOrders');

    // Check if the string is null or empty
    if (savedSalesOrdersString == null || savedSalesOrdersString.isEmpty) {
      setState(() {
        _savedSalesOrders = [];
        _isLoading = false;
      });
      return;
    }

    try {
      final decoded = json.decode(savedSalesOrdersString);
      if (decoded is List) {
        setState(() {
          _savedSalesOrders = List<Map<String, dynamic>>.from(decoded);
          _isLoading = false;
        });
      } else {
        setState(() {
          _savedSalesOrders = [];
        });
      }
    } catch (e) {
      print('Error decoding sales orders: $e');
      setState(() {
        _savedSalesOrders = [];
        _isLoading = false;
      });
    }
  }

  void _editSalesOrder(int index) {
    var salesOrder = _savedSalesOrders[index];
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SalesOrderPage(),
        settings: RouteSettings(
          arguments: {
            'salesOrder': {
              'serial': salesOrder['serial'] ?? 'No Serial',
              'name': salesOrder['name'] ?? 'Unknown Customer',
              'address': salesOrder['address'] ?? 'No Address',
              'addedItems': salesOrder['addedItems'] ?? [],
              'location': salesOrder['location'] ?? 'Location not available',
              'savedDate': salesOrder['savedDate'] ?? '',
              'savedTime': salesOrder['savedTime'] ?? '',
              'totalPrice': salesOrder['totalPrice'] ?? 0.0,
              'totalDiscount': salesOrder['totalDiscount'] ?? 0.0,
              'total': salesOrder['total'] ?? 0.0,
              'itemDiscountPrect': salesOrder['itemDiscountPrect'] ?? 0.0,
            },
            'index': index,
          },
        ),
      ),
    ).then((_) {
      // Reload the saved sales orders when returning from edit
      _loadSavedSalesOrders();
    });
  }

  Future<void> _deleteSalesOrder(int index) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    setState(() {
      _savedSalesOrders.removeAt(index);

      // Update serial numbers for all sales orders after the deleted one
      for (int i = index; i < _savedSalesOrders.length; i++) {
        if (_savedSalesOrders[i]['serial'] != null) {
          _savedSalesOrders[i]['serial'] = getNewSerialNumber(
            _savedSalesOrders[i]['serial'],
          );
        }
      }
    });

    prefs.setString('savedSalesOrders', json.encode(_savedSalesOrders));

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Sales order deleted successfully!')),
    );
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

  Future<void> _syncSalesOrder(int index) async {
    String? token1 = await _storage.read(key: 'token1');
    String? token2 = await _storage.read(key: 'token2');

    final salesOrder = _savedSalesOrders[index];

    if (salesOrder['serial'] == null || salesOrder['name'] == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sales order data is incomplete. Cannot sync.'),
        ),
      );
      print('Error: Missing required sales order data.');
      return;
    }

    double totalAmount = calculateItemTotal(salesOrder['addedItems']);

    final List<Map<String, dynamic>> combinedItems = [];

    if (salesOrder['addedItems'] != null) {
      combinedItems.addAll(
        (salesOrder['addedItems'] as List).map((item) {
          return {
            "itemCode": item['itemCode'] ?? '', // Ensure this is not empty
            "itemName": item['itemName'] ?? '',
            "itemRate": item['itemRate'] ?? '',
            "itemType": "Inventory Part",
            "itemQty": item['quantity'] ?? '',
            "itemDiscount": item['Discount'] ?? 0.0,
            "itemDiscountPrect": item['itemDiscountPrect'] ?? 0.00,
            "itemSubTotal": item['totalPrice'] ?? 0.0,
            "itemFTotal": item['totalPrice'] ?? 0.00,
          };
        }).toList(),
      );
    }

    // Prepare location data for sync
    final locationData = salesOrder['location'] ?? 'Location not available';
    double lat = 0;
    double lng = 0;
    String address = 'Location not available';

    try {
      if (locationData.isNotEmpty && locationData != 'Location not available') {
        final parts = locationData.split(':');
        if (parts.length >= 3) {
          lat = double.tryParse(parts[1].split(',')[0].trim()) ?? 0;
          lng = double.tryParse(parts[2].trim()) ?? 0;
          address = parts[0].trim();
        }
      }
    } catch (e) {
      print('Error parsing location: $e');
    }

    // Format date and time to required format
    String formattedDate = '';
    String formattedDateTime = '';

    try {
      // Try to parse from saved date and time
      if (salesOrder['savedDate'] != null && salesOrder['savedTime'] != null) {
        String datePart = salesOrder['savedDate'];
        String timePart = salesOrder['savedTime'];

        // If you have separate date and time fields, combine them
        DateTime parsedDate = DateTime.parse('$datePart $timePart');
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

    final payload = {
      "tokenX": token1,
      "serialNo": salesOrder['serial'],
      "cusName": salesOrder['name'] ?? 'Unknown Customer',
      "Address": salesOrder['address'] ?? 'No Address',
      "date": formattedDate, // Use formatted date
      "datetime": formattedDateTime, // Use formatted datetime
      "amount": totalAmount.toStringAsFixed(2),
      "discount": salesOrder['totalDiscount'] ?? '0.00',
      "subTotal": totalAmount.toStringAsFixed(2),
      "finalTotal": totalAmount.toStringAsFixed(2),

      "location": locationData,
      "latitude": lat.toString(),
      "longitude": lng.toString(),

      "itemdata": combinedItems,
    };

    print('Syncing the following sales order data to the database:');
    print(json.encode(payload));

    try {
      final response = await http.post(
        Uri.parse('https://208.117.85.251/main_api/Api/save_synced_Jo'),
        headers: {'Content-Type': 'application/json', 'api-key': token2 ?? ''},
        body: json.encode(payload),
      );

      if (response.statusCode == 200) {
        // Remove without updating other serial numbers
        setState(() {
          _savedSalesOrders.removeAt(index);
        });

        SharedPreferences prefs = await SharedPreferences.getInstance();
        prefs.setString('savedSalesOrders', json.encode(_savedSalesOrders));

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sales order synced successfully!')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Failed to sync sales order. Error: ${response.body}',
            ),
          ),
        );
        print(
          'Failed to sync sales order. Status code: ${response.statusCode}',
        );
        print('Response body: ${response.body}');
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('An error occurred: $e')));
      print('Exception during sync: $e');
    }
  }

  // Helper function to format DateTime to required format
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

  void _printSalesOrder(int index) {
    var salesOrder = _savedSalesOrders[index];
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SalesOrder(
          addedItems: List<Map<String, dynamic>>.from(
            salesOrder['addedItems'] ?? [],
          ),
          returnedItems: const [],
          freeIssue: const [],
          cash: 0.0,
          cheque: 0.0,
          balance: 0.0,
          totalPrice: calculateItemTotal(salesOrder['addedItems']),
          totalReturn: 0.0,
          totalDiscount: calculateDiscountTotal(salesOrder['addedItems']),
          total: calculateItemTotal(salesOrder['addedItems']),
          route: salesOrder['serial'] ?? '',
          name: salesOrder['name'] ?? 'Unknown Customer',
          address: salesOrder['address'] ?? 'No Address',
          location:
              salesOrder['location'] ??
              'Location not available', // Add location to invoice
          chequeNo: '',
          chequeDate: '',
          chequeBank: '',
          chequeBranch: '',
        ),
      ),
    );
  }

  void _viewLocationOnMap(int index) async {
    final salesOrder = _savedSalesOrders[index];
    final location = salesOrder['location'] ?? '';

    if (location.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No location data available')),
      );
      return;
    }

    try {
      final parts = location.split(':');
      if (parts.length < 2) throw Exception('Invalid location format');

      final lat = parts[1].split(',')[0].trim();
      final lng = parts[2].trim();

      final String googleMapsUrl =
          "https://www.google.com/maps/search/?api=1&query=$lat,$lng";

      if (await canLaunch(googleMapsUrl)) {
        await launch(googleMapsUrl);
      } else {
        throw 'Could not launch maps';
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error opening map: $e')));
    }
  }

  double calculateItemTotal(List<dynamic> addedItems) {
    double total = 0;
    for (var item in addedItems) {
      total += item['totalPrice'] ?? 0;
    }
    return total;
  }

  double calculateDiscountTotal(List<dynamic> addedItems) {
    double totalDiscount = 0;
    for (var item in addedItems) {
      totalDiscount += item['Discount'] ?? 0;
    }
    return totalDiscount;
  }

  Future<void> _deleteAllSalesOrders() async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete All Sales Orders'),
        content: const Text(
          'Are you sure you want to delete all saved sales orders? This action cannot be undone.',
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
      await prefs.remove('savedSalesOrders');

      setState(() {
        _savedSalesOrders = [];
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All sales orders deleted successfully!')),
      );
    }
  }

  String _getColumnLetter(int index) {
    return String.fromCharCode(65 + index);
  }

  // CSV export function with all data in one sheet
  Future<void> _exportToCSV() async {
    if (_savedSalesOrders.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No sales orders to export')),
      );
      return;
    }

    try {
      // Create CSV content
      StringBuffer csvContent = StringBuffer();

      // Headers - Comprehensive columns for all data
      csvContent.writeln(
        'SO No,Customer Name,Address,Date,Time,Item Type,Item Code,Item Name,Quantity,Rate,Discount,Total Amount,Location,Total Items,Total Price,Total Discount,Final Total',
      );

      // Process each sales order
      for (var salesOrder in _savedSalesOrders) {
        final double totalPrice = calculateItemTotal(salesOrder['addedItems']);
        final double totalDiscount = calculateDiscountTotal(
          salesOrder['addedItems'],
        );
        final int totalItems = (salesOrder['addedItems'] as List).length;

        // Escape commas in text fields
        String escapeCommas(String text) {
          if (text.contains(',')) {
            return '"$text"';
          }
          return text;
        }

        // Add sales order summary row
        csvContent.writeln(
          [
            escapeCommas(salesOrder['serial'] ?? 'N/A'),
            escapeCommas(salesOrder['name'] ?? 'Unknown'),
            escapeCommas(salesOrder['address'] ?? 'N/A'),
            escapeCommas(salesOrder['savedDate'] ?? 'N/A'),
            escapeCommas(salesOrder['savedTime'] ?? 'N/A'),
            'SALES ORDER SUMMARY', // Item Type
            '', // Item Code
            '', // Item Name
            '', // Quantity
            '', // Rate
            '', // Discount
            '', // Total Amount
            escapeCommas(salesOrder['location'] ?? 'N/A'),
            totalItems,
            totalPrice,
            totalDiscount,
            totalPrice, // Final total is same as total price for sales orders
          ].join(','),
        );

        // Process added items
        if (salesOrder['addedItems'] != null) {
          for (var item in (salesOrder['addedItems'] as List)) {
            csvContent.writeln(
              [
                escapeCommas(salesOrder['serial'] ?? 'N/A'),
                escapeCommas(salesOrder['name'] ?? 'Unknown'),
                escapeCommas(salesOrder['address'] ?? 'N/A'),
                escapeCommas(salesOrder['savedDate'] ?? 'N/A'),
                escapeCommas(salesOrder['savedTime'] ?? 'N/A'),
                'ADDED ITEM',
                escapeCommas(item['itemCode'] ?? 'N/A'),
                escapeCommas(item['itemName'] ?? 'N/A'),
                item['quantity'] ?? 0,
                item['itemRate'] ?? 0.0,
                item['Discount'] ?? 0.0,
                item['totalPrice'] ?? 0.0,
                '', // Location (already in summary)
                '', // Total Items
                '', // Total Price
                '', // Total Discount
                '', // Final Total
              ].join(','),
            );
          }
        }

        // Add an empty row between sales orders for better readability
        csvContent.writeln('');
      }

      // Save file to temporary directory
      final directory = await getTemporaryDirectory();
      final filePath =
          '${directory.path}/sales_orders_detailed_export_${DateTime.now().millisecondsSinceEpoch}.csv';

      // Write CSV content to file
      File(filePath)
        ..createSync(recursive: true)
        ..writeAsStringSync(csvContent.toString());

      // Share the file
      await Share.shareXFiles([
        XFile(filePath),
      ], text: 'Sales Orders Detailed Export');

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Sales orders exported successfully with detailed item data',
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error exporting sales orders: $e')),
      );
      print('Error exporting to CSV: $e');
    }
  }

  // Excel export function with all data in one sheet
  Future<void> _exportToExcel() async {
    if (_savedSalesOrders.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No sales orders to export')),
      );
      return;
    }

    try {
      // Create Excel workbook
      var excel = Excel.createExcel();
      var sheet = excel['All Sales Orders Data'];

      // Add headers for comprehensive data
      List<String> headers = [
        'SO No',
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
        'Discount Percentage',
        'Total Amount',
        'Location',
        'Total Items',
        'Total Price',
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

      // Process each sales order
      for (var salesOrder in _savedSalesOrders) {
        final double totalPrice = calculateItemTotal(salesOrder['addedItems']);
        final double totalDiscount = calculateDiscountTotal(
          salesOrder['addedItems'],
        );
        final int totalItems = (salesOrder['addedItems'] as List).length;

        // Add sales order summary as the first row for this sales order
        List<dynamic> salesOrderData = [
          salesOrder['serial'] ?? 'N/A',
          salesOrder['name'] ?? 'Unknown',
          salesOrder['address'] ?? 'N/A',
          salesOrder['savedDate'] ?? 'N/A',
          salesOrder['savedTime'] ?? 'N/A',
          'SALES ORDER SUMMARY', // Item Type
          '', // Item Code
          '', // Item Name
          '', // Quantity
          '', // Rate
          '', // Discount
          '', // Total Amount
          salesOrder['location'] ?? 'N/A',
          totalItems,
          totalPrice,
          totalDiscount,
          totalPrice, // Final total is same as total price for sales orders
        ];

        for (int colIndex = 0; colIndex < salesOrderData.length; colIndex++) {
          var cell = sheet.cell(
            CellIndex.indexByString('${_getColumnLetter(colIndex)}$currentRow'),
          );
          cell.value = salesOrderData[colIndex];

          // Style the summary row differently
          cell.cellStyle = CellStyle(bold: true, backgroundColorHex: "#E8F5E8");
        }
        currentRow++;

        // Process added items
        if (salesOrder['addedItems'] != null &&
            (salesOrder['addedItems'] as List).isNotEmpty) {
          for (var item in (salesOrder['addedItems'] as List)) {
            List<dynamic> itemData = [
              salesOrder['serial'] ?? 'N/A',
              salesOrder['name'] ?? 'Unknown',
              salesOrder['address'] ?? 'N/A',
              salesOrder['savedDate'] ?? 'N/A',
              salesOrder['savedTime'] ?? 'N/A',
              'ADDED ITEM', // Item Type
              item['itemCode'] ?? 'N/A',
              item['itemName'] ?? 'N/A',
              item['quantity'] ?? 0,
              item['itemRate'] ?? 0.0,
              item['Discount'] ?? 0.0,
              item['itemDiscountPrect'] ?? 0.0,
              item['totalPrice'] ?? 0.0,
              '', // Location
              '', // Total Items
              '', // Total Price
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

        // Add an empty row between sales orders for better readability
        currentRow++;
      }

      // Auto-size columns for better readability
      for (int i = 0; i < headers.length; i++) {
        sheet.setColAutoFit(i);
      }

      // Save file to temporary directory
      final directory = await getTemporaryDirectory();
      final filePath =
          '${directory.path}/sales_orders_detailed_export_${DateTime.now().millisecondsSinceEpoch}.xlsx';

      // Save the Excel file
      var fileBytes = excel.save();
      if (fileBytes != null) {
        File(filePath)
          ..createSync(recursive: true)
          ..writeAsBytesSync(fileBytes);

        // Share the file
        await Share.shareXFiles([
          XFile(filePath),
        ], text: 'Sales Orders Detailed Export');

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Sales orders exported successfully with detailed item data',
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to export sales orders')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error exporting sales orders: $e')),
      );
      print('Error exporting to Excel: $e');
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
            const SnackBar(content: Text('Sales orders imported successfully')),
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error importing sales orders: $e')),
      );
      print('Error importing from CSV: $e');
    }
  }

  // Process CSV content with improved parsing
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

      // Parse CSV and create sales orders
      List<Map<String, dynamic>> importedSalesOrders = [];
      Map<String, dynamic> currentSalesOrder = {};
      List<Map<String, dynamic>> currentItems = [];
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

        // Check if this is a new sales order (new serial number or summary row)
        if (rowSerial.isNotEmpty && rowSerial != currentSerial) {
          // If we have a previous sales order, save it
          if (currentSalesOrder.isNotEmpty) {
            currentSalesOrder['addedItems'] = List.from(currentItems);
            importedSalesOrders.add(Map.from(currentSalesOrder));
            currentItems.clear();
          }

          currentSerial = rowSerial;

          // Parse location data from CSV format
          String locationData = row.length > 12
              ? row[12].toString().trim()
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

          // Create new sales order from summary row
          currentSalesOrder = {
            'serial': rowSerial,
            'name': row.length > 1 ? row[1].toString().trim() : 'Unknown',
            'address': row.length > 2 ? row[2].toString().trim() : 'No Address',
            'savedDate': row.length > 3
                ? row[3].toString().trim()
                : DateTime.now().toString().split(' ')[0],
            'savedTime': row.length > 4
                ? row[4].toString().trim()
                : DateTime.now().toString().split(' ')[1],
            'location': formattedLocation,
            'addedItems': [],
            'totalPrice': row.length > 14
                ? double.tryParse(row[14].toString().replaceAll(',', '')) ?? 0.0
                : 0.0,
            'totalDiscount': row.length > 15
                ? double.tryParse(row[15].toString().replaceAll(',', '')) ?? 0.0
                : 0.0,
            'total': row.length > 16
                ? double.tryParse(row[16].toString().replaceAll(',', '')) ?? 0.0
                : 0.0,
          };
        }
        // Check if this is an item row (ADDED ITEM or has item data)
        else if (row.length > 5 &&
            (row[5]?.toString().contains('ADDED ITEM') == true ||
                (row[6]?.toString().isNotEmpty == true &&
                    row[7]?.toString().isNotEmpty == true))) {
          // Add item to current sales order
          Map<String, dynamic> item = {
            'itemCode': row.length > 6 ? row[6].toString().trim() : '',
            'itemName': row.length > 7 ? row[7].toString().trim() : '',
            'quantity': row.length > 8
                ? double.tryParse(row[8].toString().replaceAll(',', '')) ?? 0.0
                : 0.0,
            'itemRate': row.length > 9
                ? double.tryParse(row[9].toString().replaceAll(',', '')) ?? 0.0
                : 0.0,
            'Discount': row.length > 10
                ? double.tryParse(row[10].toString().replaceAll(',', '')) ?? 0.0
                : 0.0,
            'itemDiscountPrect':
                row.length >
                    11 // Add this
                ? double.tryParse(row[11].toString().replaceAll(',', '')) ?? 0.0
                : 0.0,
            'totalPrice': row.length > 12
                ? double.tryParse(row[11].toString().replaceAll(',', '')) ?? 0.0
                : 0.0,
          };
          currentItems.add(item);
        }
      }

      // Add the last sales order
      if (currentSalesOrder.isNotEmpty) {
        currentSalesOrder['addedItems'] = List.from(currentItems);
        importedSalesOrders.add(Map.from(currentSalesOrder));
      }

      if (importedSalesOrders.isEmpty) {
        throw Exception('No valid sales orders found in CSV file');
      }

      print('Successfully parsed ${importedSalesOrders.length} sales orders');
      for (var order in importedSalesOrders) {
        print(
          'Order: ${order['serial']} with ${order['addedItems']?.length ?? 0} items',
        );
      }

      // Save imported sales orders
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? savedSalesOrdersString = prefs.getString('savedSalesOrders');
      List<Map<String, dynamic>> existingSalesOrders = [];

      if (savedSalesOrdersString != null && savedSalesOrdersString.isNotEmpty) {
        try {
          final decoded = json.decode(savedSalesOrdersString);
          if (decoded is List) {
            existingSalesOrders = List<Map<String, dynamic>>.from(decoded);
          }
        } catch (e) {
          print('Error decoding existing sales orders: $e');
        }
      }

      existingSalesOrders.addAll(importedSalesOrders);
      prefs.setString('savedSalesOrders', json.encode(existingSalesOrders));

      // Reload the list
      _loadSavedSalesOrders();
    } catch (e) {
      print('Error processing CSV: $e');
      throw Exception('Error processing CSV file: $e');
    }
  }

  String _extractLatitude(String location) {
    if (location.isEmpty || location == 'Location not available') {
      return 'No location';
    }

    try {
      // Extract latitude from format like "Address: Lat: 6.9271, Long: 79.8612"
      final latMatch = RegExp(r'Lat:\s*([\d.]+)').firstMatch(location);
      if (latMatch != null && latMatch.groupCount >= 1) {
        return 'Lat: ${latMatch.group(1)}';
      }

      // If the pattern doesn't match, return the original string truncated
      return location.length > 20
          ? '${location.substring(0, 20)}...'
          : location;
    } catch (e) {
      print('Error parsing location: $e');
      return 'Location available';
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.popUntil(context, (route) => route.isFirst);
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Saved Sales Orders',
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
                  if (_savedSalesOrders.isNotEmpty) {
                    _exportToCSV();
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('No sales orders to export'),
                      ),
                    );
                  }
                } else if (value == 'import_csv') {
                  _importFromCSV();
                } else if (value == 'export_excel') {
                  if (_savedSalesOrders.isNotEmpty) {
                    _exportToExcel();
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('No sales orders to export'),
                      ),
                    );
                  }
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
            if (_savedSalesOrders.isNotEmpty)
              IconButton(
                icon: const Icon(Icons.delete_forever, color: Colors.white),
                onPressed: _deleteAllSalesOrders,
                tooltip: 'Delete All Sales Orders',
              ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            Navigator.push<MaterialPageRoute>(
              context,
              MaterialPageRoute(builder: (context) => const SalesOrderPage()),
            );
          },
          backgroundColor: Colors.green,
          child: const Icon(Icons.add, color: Colors.white),
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Padding(
                padding: const EdgeInsets.all(16.0),
                child: _savedSalesOrders.isNotEmpty
                    ? ListView.builder(
                        itemCount: _savedSalesOrders.length,
                        itemBuilder: (context, index) {
                          final salesOrder = _savedSalesOrders[index];
                          final double total = calculateItemTotal(
                            salesOrder['addedItems'],
                          );
                          final int itemCount =
                              (salesOrder['addedItems'] as List?)?.length ?? 0;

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
                                  Icons.shopping_cart,
                                  color: Theme.of(context).primaryColor,
                                  size: 28,
                                ),
                              ),
                              title: Text(
                                '${salesOrder['serial'] ?? 'No Serial'}',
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
                                    '${salesOrder['name'] ?? 'Unknown Customer'}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${salesOrder['savedDate'] ?? ''} • ${salesOrder['savedTime'] ?? ''}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  _buildItemCountBadge(
                                    itemCount,
                                    'Items',
                                    Colors.blue,
                                  ),
                                  const SizedBox(height: 4),
                                  // if (salesOrder['location'] != null &&
                                  //     salesOrder['location'] !=
                                  //         'Location not available')
                                  //   InkWell(
                                  //     onTap: () => _viewLocationOnMap(index),
                                  //     child: Row(
                                  //       children: [
                                  //         Icon(
                                  //           Icons.location_on,
                                  //           size: 16,
                                  //           color: Colors.blue,
                                  //         ),
                                  //         const SizedBox(width: 4),
                                  //         Text(
                                  //           'View Location',
                                  //           style: TextStyle(
                                  //             fontSize: 12,
                                  //             color: Colors.blue,
                                  //             decoration:
                                  //                 TextDecoration.underline,
                                  //           ),
                                  //         ),
                                  //       ],
                                  //     ),
                                  //   ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Rs. ${total.toStringAsFixed(2)}',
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
                                    _editSalesOrder(index);
                                  } else if (value == 'delete') {
                                    _deleteSalesOrder(index);
                                  } else if (value == 'sync') {
                                    _syncSalesOrder(index);
                                  } else if (value == 'print') {
                                    _printSalesOrder(index);
                                  } else if (value == 'view_map') {
                                    _viewLocationOnMap(index);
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
                                        Icon(
                                          Icons.cloud_upload,
                                          color: Colors.green,
                                        ),
                                        SizedBox(width: 8),
                                        Text('Sync'),
                                      ],
                                    ),
                                  ),
                                  if (salesOrder['location'] != null &&
                                      salesOrder['location'] !=
                                          'Location not available')
                                    const PopupMenuItem(
                                      value: 'view_map',
                                      child: Row(
                                        children: [
                                          Icon(Icons.map, color: Colors.orange),
                                          SizedBox(width: 8),
                                          Text('View Map'),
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
                              Icons.shopping_cart,
                              size: 64,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No saved sales orders',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Create your first sales order to get started',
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
}
