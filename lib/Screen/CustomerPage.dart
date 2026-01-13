// import 'dart:convert';

// import 'package:flutter/material.dart';
// import 'package:flutter_secure_storage/flutter_secure_storage.dart';
// import 'package:http/http.dart' as http;
// import 'package:maps_launcher/maps_launcher.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:teapp/Screen/customer/AddCustomer.dart';
// import 'package:teapp/Screen/customer/CustomerPayment.dart';

// class CustomerPage extends StatefulWidget {
//   @override
//   _CustomerPageState createState() => _CustomerPageState();
// }

// class _CustomerPageState extends State<CustomerPage> {
//   final storage = const FlutterSecureStorage();
//   List<dynamic> _customers = [];
//   List<dynamic> _filteredCustomer = [];
//   String? _errorMessage;
//   bool _isLoading = false;
//   TextEditingController _searchController = TextEditingController();

//   @override
//   void initState() {
//     super.initState();
//     _loadData();
//     _searchController.addListener(_filterProducts);
//   }

//   @override
//   void dispose() {
//     _searchController.dispose();
//     super.dispose();
//   }

//   void _filterProducts() {
//     String query = _searchController.text.toLowerCase();
//     setState(() {
//       _filteredCustomer = _customers.where((product) {
//         String customerName =
//             product['cusname']?.toString().toLowerCase() ?? '';
//         return customerName.contains(query);
//       }).toList();
//     });
//   }

//   Future<void> _loadData() async {
//     setState(() {
//       _isLoading = true;
//       _errorMessage = null;
//     });

//     try {
//       await _fetchCustomers();
//     } catch (e) {
//       setState(() {
//         _errorMessage =
//             'Failed to load customers please check your route setup or connect system admin';
//       });
//     } finally {
//       setState(() {
//         _isLoading = false;
//       });
//     }
//   }

//   Future<void> _fetchCustomers() async {
//     try {
//       final token1 = await storage.read(key: 'token1');
//       final token2 = await storage.read(key: 'token2');

//       if (token1 == null || token2 == null) {
//         throw Exception('Tokens not found. Please log in.');
//       }

//       final response = await http.post(
//         Uri.parse('http://www.cloudaccountz.com/main_api/Api/customers2'),
//         //Uri.parse('http://208.117.85.251/main_api/Api/customers2'),
//         headers: {
//           'api-key': token2,
//           'Content-Type': 'application/json',
//         },
//         body: jsonEncode({'tokenX': token1}),
//       );

//       if (response.statusCode == 200) {
//         final decodedResponse = jsonDecode(response.body);
//         if (decodedResponse is Map<String, dynamic> &&
//             decodedResponse.containsKey('customerlist')) {
//           final customers = decodedResponse['customerlist'];
//           if (customers is List) {
//             setState(() {
//               _customers = customers;
//               _filteredCustomer = customers; // Show full list initially
//               _errorMessage = null;
//             });
//             final prefs = await SharedPreferences.getInstance();
//             await prefs.setString('customers', jsonEncode(_customers));
//           } else {
//             throw Exception('Invalid customers format received from API.');
//           }
//         } else {
//           throw Exception('Invalid data format received from API.');
//         }
//       } else {
//         throw Exception(
//             'Failed to load customers. Status code: ${response.statusCode}');
//       }
//     } catch (e) {
//       setState(() {
//         _errorMessage =
//             'Failed to load customers please check your route setup or connect system admin';
//       });
//     }
//   }

//   void _showCustomerDetails(BuildContext context, dynamic product) {
//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           title: Text(product['cusname'] ?? 'Customer Details'),
//           content: SingleChildScrollView(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 _buildDetailRow('Customer Code:', product['cuscode']),
//                 _buildDetailRow('Customer Number:', product['cusnum']),
//                 _buildDetailRow('Phone:', product['phone']),
//                 _buildDetailRow('Address:', product['address']),
//                 _buildDetailRow('Terms:', product['terms']),
//                 _buildDetailRow('Currency:', product['currency']),
//                 _buildDetailRow('Credit Limit:', product['creditLimit']),
//                 _buildDetailRow('Route:', product['route']),
//                 _buildDetailRow('Rep.:', product['rep']),
//                 _buildDetailRow('Outstanding:', product['outstanding']),
//               ],
//             ),
//           ),
//           actions: [
//             TextButton(
//   child: Text('Map'),
//   onPressed: () {
//     // Try to use coordinates if available, otherwise use the address
//     final lat = product['latitude'];
//     final lng = product['longitude'];
//     final address = product['address']?.toString() ?? '';

//     if (lat != null && lng != null) {
//       MapsLauncher.launchCoordinates(double.parse(lat), double.parse(lng));
//     } else if (address.isNotEmpty) {
//       MapsLauncher.launchQuery(address);
//     }
//     Navigator.of(context).pop();
//   },
// ),

//             TextButton(
//               child: Text('Close'),
//               onPressed: () {
//                 Navigator.of(context).pop();
//               },
//             ),
//           ],
//         );
//       },
//     );
//   }

//   Widget _buildDetailRow(String label, dynamic value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 4.0),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             label,
//             style: TextStyle(fontWeight: FontWeight.bold),
//           ),
//           SizedBox(width: 8),
//           Expanded(
//             child: Text(
//               '${value ?? 'N/A'}',
//               softWrap: true,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Customers'),
//         backgroundColor: Color.fromARGB(255, 178, 252, 176),
//         leading: IconButton(
//           icon: Icon(Icons.arrow_back),
//           onPressed: () {
//             Navigator.of(context).pop();
//           },
//         ),
//         actions: [
//           IconButton(
//             icon: Icon(Icons.payments),
//             onPressed: () {
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(builder: (context) => CustomerPayment()),
//               );
//             },
//           ),
//           IconButton(
//             icon: Icon(Icons.add),
//             onPressed: () {
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(builder: (context) => AddCustomer()),
//               );
//             },
//           ),
//           IconButton(
//             icon: Icon(Icons.refresh),
//             onPressed: _loadData,
//           ),
//         ],
//       ),
//       body: Column(
//         children: [
//           Padding(
//             padding: const EdgeInsets.all(8.0),
//             child: TextField(
//               controller: _searchController,
//               decoration: InputDecoration(
//                 hintText: 'Search by customer name...',
//                 prefixIcon: Icon(Icons.search),
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(8.0),
//                 ),
//               ),
//             ),
//           ),
//           Expanded(
//             child: _isLoading
//                 ? Center(child: CircularProgressIndicator())
//                 : _errorMessage != null
//                     ? Center(child: Text(_errorMessage!))
//                     : _filteredCustomer.isEmpty
//                         ? Center(
//                             child: Text(_searchController.text.isEmpty
//                                 ? 'No customer found'
//                                 : 'No customers matching "${_searchController.text}"'))
//                         : ListView.builder(
//                             itemCount: _filteredCustomer.length,
//                             itemBuilder: (context, index) {
//                               final customer = _filteredCustomer[index];
//                               final customerName =
//                                   customer['cusname']?.toString() ??
//                                       'Unnamed Customer';
//                               final customerCode =
//                                   customer['cuscode']?.toString() ?? 'N/A';
//                               final creditLimit =
//                                   customer['creditLimit']?.toString() ?? 'N/A';
//                               final outstanding =
//                                   customer['outstanding']?.toString() ?? 'N/A';

//                               return Card(
//                                 margin: const EdgeInsets.symmetric(
//                                     horizontal: 8, vertical: 4),
//                                 child: InkWell(
//                                   onTap: () =>
//                                       _showCustomerDetails(context, customer),
//                                   child: Padding(
//                                     padding: const EdgeInsets.all(12.0),
//                                     child: Column(
//                                       crossAxisAlignment:
//                                           CrossAxisAlignment.start,
//                                       children: [
//                                         Row(
//                                           crossAxisAlignment:
//                                               CrossAxisAlignment.start,
//                                           children: [
//                                             SizedBox(
//                                               width: 100,
//                                               child: Text(
//                                                 customerCode,
//                                                 style: const TextStyle(
//                                                   fontWeight: FontWeight.bold,
//                                                   fontSize: 15,
//                                                 ),
//                                               ),
//                                             ),
//                                             const SizedBox(width: 10),
//                                             Expanded(
//                                               child: Text(
//                                                 customerName,
//                                                 style: const TextStyle(
//                                                   fontWeight: FontWeight.bold,
//                                                   fontSize: 15,
//                                                 ),
//                                                 maxLines:
//                                                     2, // Allow name to wrap to second line
//                                                 overflow: TextOverflow
//                                                     .ellipsis, // Show ellipsis if still too long
//                                               ),
//                                             ),
//                                             const Icon(Icons.chevron_right),
//                                           ],
//                                         ),
//                                         const SizedBox(height: 8),
//                                         Column(
//                                           crossAxisAlignment:
//                                               CrossAxisAlignment.start,
//                                           children: [
//                                             Text(
//                                               'Credit Limit: $creditLimit',
//                                               style: TextStyle(
//                                                 color: Colors.grey[600],
//                                                 fontSize: 13,
//                                               ),
//                                             ),
//                                             const SizedBox(width: 16),
//                                             Text(
//                                               'Outstanding: $outstanding',
//                                             ),
//                                           ],
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 ),
//                               );
//                             },
//                           ),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:sales_5/Screen/customer/AddCustomer.dart';
import 'package:sales_5/Screen/customer/CustomerPayment.dart';
import 'package:sales_5/Screen/customer/InvoiceHistoryPage.dart';
import 'package:sales_5/Screen/customer/OrderHistoryPage.dart';
import 'package:sales_5/Screen/customer/PaymentHistoryPage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class CustomerPage extends StatefulWidget {
  const CustomerPage({super.key});

  @override
  _CustomerPageState createState() => _CustomerPageState();
}

class _CustomerPageState extends State<CustomerPage> {
  final storage = const FlutterSecureStorage();
  List<dynamic> _customers = [];
  List<dynamic> _filteredCustomer = [];
  String? _errorMessage;
  bool _isLoading = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
    _searchController.addListener(_filterProducts);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterProducts() {
    String query = _searchController.text.toLowerCase();
    setState(() {
      _filteredCustomer = _customers.where((product) {
        String customerName =
            product['cusname']?.toString().toLowerCase() ?? '';
        return customerName.contains(query);
      }).toList();
    });
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await _fetchCustomers();
    } catch (e) {
      setState(() {
        _errorMessage =
            'Failed to load customers please check your route setup or connect system admin';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _fetchCustomers() async {
    try {
      final token1 = await storage.read(key: 'token1');
      final token2 = await storage.read(key: 'token2');

      if (token1 == null || token2 == null) {
        throw Exception('Tokens not found. Please log in.');
      }

      final response = await http.post(
        Uri.parse('https://208.117.85.251/main_api/Api/get_customersList'),
        headers: {'api-key': token2, 'Content-Type': 'application/json'},
        body: jsonEncode({'tokenX': token1}),
      );

      if (response.statusCode == 200) {
        final decodedResponse = jsonDecode(response.body);
        if (decodedResponse is Map<String, dynamic> &&
            decodedResponse.containsKey('customerlist')) {
          final customers = decodedResponse['customerlist'];
          if (customers is List) {
            setState(() {
              _customers = customers;
              _filteredCustomer = customers; // Show full list initially
              _errorMessage = null;
            });
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString('customers', jsonEncode(_customers));
          } else {
            throw Exception('Invalid customers format received from API.');
          }
        } else {
          throw Exception('Invalid data format received from API.');
        }
      } else {
        throw Exception(
          'Failed to load customers. Status code: ${response.statusCode}',
        );
      }
    } catch (e) {
      setState(() {
        _errorMessage =
            'Failed to load customers please check your route setup or connect system admin';
      });
    }
  }

  void _showCustomerDetails(BuildContext context, dynamic product) {
    Navigator.of(context).push(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (BuildContext context) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Customer Details'),
              backgroundColor: const Color.fromARGB(255, 209, 250, 196),
              leading: IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(5.0),
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  Text(
                    product['cusname'],
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                  Text(product['cuscode']),
                  const SizedBox(height: 10),
                  Table(
                    columnWidths: const {
                      0: FlexColumnWidth(1.2),
                      1: FlexColumnWidth(2),
                    },
                    children: [
                      _buildTableRow('Phone:', product['phone']),
                      _buildTableRow('Address:', product['address']),
                      _buildTableRow('Credit Limit:', product['creditLimit']),
                      _buildTableRow('Outstanding:', product['outstanding']),
                      // _buildTableRow('Outstanding:', product['Longitude']),
                      // _buildTableRow('Outstanding:', product['Latitude']),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Column(
                    children: [
                      ElevatedButton.icon(
                        icon: const Icon(Icons.maps_home_work_rounded),
                        label: const Text('Go to Map'),
                        onPressed: () async {
                          final lat = product['Latitude']?.toString();
                          final lng = product['Longitude']?.toString();

                          if (lat != null &&
                              lng != null &&
                              lat.isNotEmpty &&
                              lng.isNotEmpty) {
                            final customerName = Uri.encodeComponent(
                              product['cusname']?.toString() ?? 'Customer',
                            );
                            final googleMapsUrl =
                                'https://www.google.com/maps?q=$lat,$lng&query=$lat,$lng+($customerName)';
                            if (await canLaunchUrl(Uri.parse(googleMapsUrl))) {
                              await launchUrl(Uri.parse(googleMapsUrl));
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Could not open Google Maps.'),
                                ),
                              );
                            }
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Location coordinates not available.',
                                ),
                              ),
                            );
                          }
                        },
                      ),
                      const SizedBox(width: 5),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.phone),
                        label: const Text('Call'),
                        onPressed: () {
                          final phone = product['phone']?.toString() ?? '';
                          if (phone.isNotEmpty) {
                            final telUrl = 'tel:$phone';
                            launchUrl(Uri.parse(telUrl));
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Phone number not available.'),
                              ),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Column(
                    children: [
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 48),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          side: const BorderSide(color: Colors.black54),
                        ),
                        onPressed: () {
                          // Navigate to Order page
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => OrderHistoryPage(
                                customerName: product['cusname'],
                              ),
                            ),
                          );
                        },
                        child: const Row(
                          children: [
                            Icon(Icons.shopping_cart, color: Colors.black54),
                            SizedBox(width: 8),
                            Text(
                              'Order',
                              style: TextStyle(color: Colors.black),
                            ),
                            Spacer(),
                            Icon(Icons.chevron_right, color: Colors.black54),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 48),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          side: const BorderSide(color: Colors.black54),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => InvoiceHistoryPage(
                                customerName: product['cusname'],
                              ),
                            ),
                          );
                        },
                        child: const Row(
                          children: [
                            Icon(Icons.receipt, color: Colors.black54),
                            SizedBox(width: 10),
                            Text(
                              'Invoice',
                              style: TextStyle(color: Colors.black),
                            ),
                            Spacer(),
                            Icon(Icons.chevron_right, color: Colors.black54),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 48),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          side: const BorderSide(color: Colors.black54),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PaymentHistoryPage(
                                customerName: product['cusname'],
                              ),
                            ),
                          );
                        },
                        child: const Row(
                          children: [
                            Icon(Icons.payment, color: Colors.black54),
                            SizedBox(width: 10),
                            Text(
                              'Payment',
                              style: TextStyle(color: Colors.black),
                            ),
                            Spacer(),
                            Icon(Icons.chevron_right, color: Colors.black54),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 48),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          side: const BorderSide(color: Colors.black54),
                        ),
                        onPressed: () {
                          // Navigate to Ledger page
                        },
                        child: const Row(
                          children: [
                            Icon(Icons.book, color: Colors.black54),
                            SizedBox(width: 10),
                            Text(
                              'Ledger',
                              style: TextStyle(color: Colors.black),
                            ),
                            Spacer(),
                            Icon(Icons.chevron_right, color: Colors.black54),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  TableRow _buildTableRow(String label, dynamic value) {
    return TableRow(
      children: [
        TableCell(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(label),
          ),
        ),
        TableCell(
          child: Padding(
            padding: const EdgeInsets.all(6.0),
            child: Text(
              value?.toString() ?? 'N/A',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }

  // void _showCustomerDetails(BuildContext context, dynamic product) {
  //   showDialog(
  //     context: context,
  //     builder: (BuildContext context) {
  //       return AlertDialog(
  //         title: Text(product['cusname'] ?? 'Customer Details'),
  //         content: SingleChildScrollView(
  //           child: Column(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             mainAxisSize: MainAxisSize.min,
  //             children: [
  //               _buildDetailRow('Customer Code:', product['cuscode']),
  //               _buildDetailRow('Customer Number:', product['cusnum']),
  //               _buildDetailRow('Phone:', product['phone']),
  //               _buildDetailRow('Address:', product['address']),
  //               _buildDetailRow('Terms:', product['terms']),
  //               _buildDetailRow('Currency:', product['currency']),
  //               _buildDetailRow('Credit Limit:', product['creditLimit']),
  //               _buildDetailRow('Route:', product['route']),
  //               _buildDetailRow('Rep.:', product['rep']),
  //               _buildDetailRow('Outstanding:', product['outstanding']),
  //               _buildDetailRow('Latitude:', product['lat']),
  //               _buildDetailRow('Longitude:', product['lng']),
  //             ],
  //           ),
  //         ),
  //         actions: [
  //           TextButton.icon(
  //             icon: Icon(Icons.maps_home_work_rounded, color: Colors.blue),
  //             label: const Text('Go to Map', style: TextStyle(color: Colors.blue)),
  //             onPressed: () async {
  //               final address = (product['address'] ?? '').toString();
  //               if (address.isNotEmpty) {
  //                 final googleMapsUrl = Uri.encodeFull(
  //                     'https://www.google.com/maps/search/?api=1&query=$address');
  //                 if (await canLaunchUrl(Uri.parse(googleMapsUrl))) {
  //                   await launchUrl(Uri.parse(googleMapsUrl));
  //                 } else {
  //                   ScaffoldMessenger.of(context).showSnackBar(
  //                       SnackBar(content: Text('Could not open Google Maps.')));
  //                 }
  //               } else {
  //                 ScaffoldMessenger.of(context).showSnackBar(
  //                     SnackBar(content: Text('Address not available.')));
  //               }
  //             },
  //           ),
  //           TextButton(
  //             child: Text('Close'),
  //             onPressed: () {
  //               Navigator.of(context).pop();
  //             },
  //           ),
  //         ],
  //       );
  //     },
  //   );
  // }

  Widget _buildDetailRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(width: 8),
          Expanded(child: Text('${value ?? 'N/A'}', softWrap: true)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Customers', style: TextStyle(color: Colors.white)),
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
          IconButton(
            icon: const Icon(Icons.payments, color: Colors.black),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CustomerPayment(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.add, color: Colors.black),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddCustomer()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.black),
            onPressed: _loadData,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by customer name...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _errorMessage != null
                ? Center(child: Text(_errorMessage!))
                : _filteredCustomer.isEmpty
                ? Center(
                    child: Text(
                      _searchController.text.isEmpty
                          ? 'No customer found'
                          : 'No customers matching "${_searchController.text}"',
                    ),
                  )
                : ListView.builder(
                    itemCount: _filteredCustomer.length,
                    itemBuilder: (context, index) {
                      final customer = _filteredCustomer[index];
                      final customerName =
                          customer['cusname']?.toString() ?? 'Unnamed Customer';
                      final customerCode =
                          customer['cuscode']?.toString() ?? 'N/A';
                      final creditLimit =
                          customer['creditLimit']?.toString() ?? 'N/A';
                      final outstanding =
                          customer['outstanding']?.toString() ?? 'N/A';

                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        child: InkWell(
                          onTap: () => _showCustomerDetails(context, customer),
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(
                                      width: 100,
                                      child: Text(
                                        customerCode,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        customerName,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                        ),
                                        maxLines:
                                            2, // Allow name to wrap to second line
                                        overflow: TextOverflow
                                            .ellipsis, // Show ellipsis if still too long
                                      ),
                                    ),
                                    const Icon(Icons.chevron_right),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Credit Limit: $creditLimit',
                                      style: TextStyle(
                                        color: Colors.grey[600],
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Text('Outstanding: $outstanding'),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
