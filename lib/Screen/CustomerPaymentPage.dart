// import 'dart:convert';

// import 'package:flutter/material.dart';
// import 'package:flutter_secure_storage/flutter_secure_storage.dart';
// import 'package:http/http.dart' as http;
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:teapp/Screen/customer/AddCustomer.dart';
// import 'package:teapp/Screen/customer/CustomerPayment.dart';

// class CustomerPaymentPage extends StatefulWidget {
//   @override
//   _CustomerPaymentPageState createState() => _CustomerPaymentPageState();
// }

// class _CustomerPaymentPageState extends State<CustomerPaymentPage> {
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
//         String customerName = product['cusname']?.toString().toLowerCase() ?? '';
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
//         _errorMessage = 'Failed to load customers. Please check your internet connection.';
//       });
//     } finally {
//       setState(() {
//         _isLoading = false;
//       });
//     }
//   }

//   Future<void> _fetchCustomers() async {
//   try {
//     final token1 = await storage.read(key: 'token1');
//     final token2 = await storage.read(key: 'token2');

//     if (token1 == null || token2 == null) {
//       throw Exception('Tokens not found. Please log in.');
//     }

//     final response = await http.post(
//       Uri.parse('http://www.cloudaccountz.com/main_api/Api/customers2'),
//       headers: {
//         'api-key': token2,
//         'Content-Type': 'application/json',
//       },
//       body: jsonEncode({'tokenX': token1}),
//     );

//     if (response.statusCode == 200) {
//       final decodedResponse = jsonDecode(response.body);
//       if (decodedResponse is Map<String, dynamic> &&
//           decodedResponse.containsKey('customerlist')) {
//         final customers = decodedResponse['customerlist'];
//         if (customers is List) {
//           setState(() {
//             _customers = customers;
//             _filteredCustomer = customers; // Show full list initially
//             _errorMessage = null;
//           });
//           final prefs = await SharedPreferences.getInstance();
//           await prefs.setString('customers', jsonEncode(_customers));
//         } else {
//           throw Exception('Invalid customers format received from API.');
//         }
//       } else {
//         throw Exception('Invalid data format received from API.');
//       }
//     } else {
//       throw Exception('Failed to load customers. Status code: ${response.statusCode}');
//     }
//   } catch (e) {
//     setState(() {
//       _errorMessage = 'Failed to load customers. Please check your internet connection.';
//     });
//   }
// }

//   // void _showCustomerDetails(BuildContext context, dynamic product) {
//   //   showDialog(
//   //     context: context,
//   //     builder: (BuildContext context) {
//   //       return AlertDialog(
//   //         title: Text(product['cusname'] ?? 'Customer Details'),
//   //         content: SingleChildScrollView(
//   //           child: Column(
//   //             crossAxisAlignment: CrossAxisAlignment.start,
//   //             mainAxisSize: MainAxisSize.min,
//   //             children: [
//   //               _buildDetailRow('Customer Code:', product['cuscode']),
//   //               _buildDetailRow('Customer Number:', product['cusnum']),
//   //               _buildDetailRow('Phone:', product['phone']),
//   //               _buildDetailRow('Address:', product['address']),
//   //               _buildDetailRow('Terms:', product['terms']),
//   //               _buildDetailRow('Currency:', product['currency']),
//   //               _buildDetailRow('Credit Limit:', product['creditLimit']),
//   //               _buildDetailRow('Route:', product['route']),
//   //               _buildDetailRow('Rep.:', product['rep']),
//   //               _buildDetailRow('Outstanding:', product['outstanding']),
//   //             ],
//   //           ),
//   //         ),
//   //         actions: [
//   //           TextButton(
//   //             child: Text('Close'),
//   //             onPressed: () {
//   //               Navigator.of(context).pop();
//   //             },
//   //           ),
//   //         ],
//   //       );
//   //     },
//   //   );
//   // }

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
//                         ? Center(child: Text(_searchController.text.isEmpty
//                             ? 'No customer found'
//                             : 'No customers matching "${_searchController.text}"'))
//                         : ListView.builder(
//                             itemCount: _filteredCustomer.length,
//                             itemBuilder: (context, index) {
//                               final customerlist= _filteredCustomer[index];
//                               return Card(
//                                 margin: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                                 child: ListTile(
//                                   title: Row(
//                                     crossAxisAlignment: CrossAxisAlignment.start,
//                                     children: [
//                                       Container(
//                                         width: 100, // Fixed width for item code
//                                         child: Text(
//                                           customerlist['cuscode'] ?? 'N/A',
//                                           style: TextStyle(fontWeight: FontWeight.bold),
//                                         ),
//                                       ),
//                                       SizedBox(width: 10),
//                                       Expanded(
//                                         child: Container(
//                                           height: 24, // Fixed height for name container
//                                           child: SingleChildScrollView(
//                                             scrollDirection: Axis.vertical,
//                                             child: Text(
//                                               customerlist['cusname'] ?? 'Unnamed Customer',
//                                               style: TextStyle(fontWeight: FontWeight.bold),
//                                             ),
//                                           ),
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                   subtitle: Column(
//                                     crossAxisAlignment: CrossAxisAlignment.start,
//                                     children: [
//                                       Text(
//                                         'Credit Limit: ${customerlist['creditLimit'] ?? 'N/A'}',
//                                         style: TextStyle(color: Colors.grey[600]),
//                                       ),
//                                       SizedBox(width: 25),
//                                       Text(
//                                         'Outstanding: ${customerlist['outstanding'] ?? 'N/A'}',
//                                         style: TextStyle(color: Colors.grey[600]),
//                                       ),
//                                     ],
//                                   ),
//                                   trailing: Icon(Icons.chevron_right),
//                                   onTap: () {

//                                   },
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
import 'package:sales_5/Screen/customer/CustomerPaymentMoreDetails.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CustomerPaymentPage extends StatefulWidget {
  const CustomerPaymentPage({super.key});

  @override
  _CustomerPaymentPageState createState() => _CustomerPaymentPageState();
}

class _CustomerPaymentPageState extends State<CustomerPaymentPage> {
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
      _filteredCustomer = _customers.where((customer) {
        // Filter by name and outstanding > 0
        String customerName =
            customer['cusname']?.toString().toLowerCase() ?? '';
        double outstanding =
            double.tryParse(customer['outstanding']?.toString() ?? '0') ?? 0;
        return customerName.contains(query) && outstanding > 0;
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
        _errorMessage = 'Failed to load customers.';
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
        Uri.parse('http://208.117.85.251/main_api/Api/customers2'),
        //Uri.parse('http://208.117.85.251/main_api/Api/customers2'),
        headers: {'api-key': token2, 'Content-Type': 'application/json'},
        body: jsonEncode({'tokenX': token1}),
      );

      if (response.statusCode == 200) {
        final decodedResponse = jsonDecode(response.body);
        if (decodedResponse is Map<String, dynamic> &&
            decodedResponse.containsKey('customerlist')) {
          final customers = decodedResponse['customerlist'];
          if (customers is List) {
            // Filter customers to only include those with outstanding > 0
            final filtered = customers.where((customer) {
              double outstanding =
                  double.tryParse(customer['outstanding']?.toString() ?? '0') ??
                  0;
              return outstanding > 0;
            }).toList();

            setState(() {
              _customers = filtered;
              _filteredCustomer = filtered;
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
        _errorMessage = 'No outstanding customers.';
      });
    }
  }

  void _showCustomerDetails(BuildContext context, dynamic customer) {
    final customerName = customer['cusname']?.toString().trim();
    if (customerName == null || customerName.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Customer name is missing')));
      return;
    }

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return CustomerMoreDetails(customerName: customerName);
      },
    ).then((_) {
      // Optional: Add any code to execute when the dialog is closed
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Customers with Outstanding',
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
            Navigator.of(context).pop();
          },
        ),
        actions: [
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
                          ? 'No customers with outstanding payments'
                          : 'No matching customers with outstanding payments',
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
                                    Text(
                                      'Outstanding: $outstanding',
                                      style: const TextStyle(
                                        color: Colors.red,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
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
