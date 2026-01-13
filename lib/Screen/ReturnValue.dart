// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:flutter_secure_storage/flutter_secure_storage.dart';
// import 'package:http/http.dart' as http;

// class ReturnValue extends StatefulWidget {
//   const ReturnValue({super.key});

//   @override
//   State<ReturnValue> createState() => _ReturnValueState();
// }

// class _ReturnValueState extends State<ReturnValue> {
//   final _formKey = GlobalKey<FormState>();
//   final TextEditingController _returnAmountController = TextEditingController();
//   final TextEditingController _memoController = TextEditingController();
//   final TextEditingController _searchController = TextEditingController();

//   final storage = const FlutterSecureStorage();

//   List<String> customerList = [];
//   List<String> filteredCustomerList = [];
//   String? selectedCustomer;
//   bool _isLoading = true;
//   bool _isSaving = false;

//   @override
//   void initState() {
//     super.initState();
//     _fetchCustomers();
//     _searchController.addListener(_filterCustomers);
//   }

//   @override
//   void dispose() {
//     _returnAmountController.dispose();
//     _memoController.dispose();
//     _searchController.dispose();
//     super.dispose();
//   }

//   // Filter customers based on search query
//   void _filterCustomers() {
//     final query = _searchController.text.toLowerCase();
//     setState(() {
//       if (query.isEmpty) {
//         filteredCustomerList = List.from(customerList);
//       } else {
//         filteredCustomerList = customerList.where((customer) {
//           return customer.toLowerCase().contains(query);
//         }).toList();
//       }
//     });
//   }

//   // Fetch customers from the API
//   Future<void> _fetchCustomers() async {
//     final token1 = await storage.read(key: 'token1');
//     final token2 = await storage.read(key: 'token2');

//     if (token1 == null || token2 == null) {
//       _showErrorSnackBar('Authentication error. Please log in again.');
//       setState(() => _isLoading = false);
//       return;
//     }

//     try {
//       final response = await http.post(
//         Uri.parse('https://thirdeyeerp.com/main_api/Api/createLoadingSheets'),
//         headers: {'Content-Type': 'application/json', 'api-key': token2},
//         body: jsonEncode({'tokenX': token1}),
//       );

//       print("Customers API Response: ${response.body}");

//       if (response.statusCode == 200) {
//         final decodedResponse = jsonDecode(response.body);

//         if (decodedResponse['result'] == 'success' &&
//             decodedResponse['LoadingSheets'] != null &&
//             decodedResponse['LoadingSheets']['invoiceList'] != null) {
//           final invoiceList =
//               decodedResponse['LoadingSheets']['invoiceList'] as List;

//           // Extract unique customer names
//           final Set<String> uniqueCustomers = {};
//           for (var invoice in invoiceList) {
//             final customerName = invoice['cusName']?.toString();
//             if (customerName != null && customerName.isNotEmpty) {
//               uniqueCustomers.add(customerName);
//             }
//           }

//           setState(() {
//             customerList = uniqueCustomers.toList()..sort();
//             filteredCustomerList = List.from(customerList);
//             _isLoading = false;
//           });

//           print("Loaded ${customerList.length} customers");
//         } else {
//           _showErrorSnackBar('Failed to load customer data from API');
//           setState(() => _isLoading = false);
//         }
//       } else {
//         _showErrorSnackBar('Failed to fetch customers: ${response.statusCode}');
//         setState(() => _isLoading = false);
//       }
//     } catch (e) {
//       print("Error fetching customers: $e");
//       _showErrorSnackBar('Error loading customers: $e');
//       setState(() => _isLoading = false);
//     }
//   }

//   // Save return data to the API
//   Future<void> _saveReturnData() async {
//     if (!_formKey.currentState!.validate()) {
//       return;
//     }

//     if (selectedCustomer == null || selectedCustomer!.isEmpty) {
//       _showErrorSnackBar('Please select a customer');
//       return;
//     }

//     setState(() => _isSaving = true);

//     final token1 = await storage.read(key: 'token1');
//     final token2 = await storage.read(key: 'token2');

//     if (token1 == null || token2 == null) {
//       _showErrorSnackBar('Authentication error. Please log in again.');
//       setState(() => _isSaving = false);
//       return;
//     }

//     try {
//       final payload = {
//         "tokenX": token1,
//         "returndata": [
//           {
//             "customerName": selectedCustomer,
//             "returnAmount": _returnAmountController.text,
//             "memo": _memoController.text.isEmpty ? "" : _memoController.text,
//           },
//         ],
//       };

//       print("Saving payload: ${jsonEncode(payload)}");

//       final response = await http.post(
//         Uri.parse(
//           'https://thirdeyeerp.com/main_api/Api/saveCustomerReturndata',
//         ),
//         headers: {'Content-Type': 'application/json', 'api-key': token2},
//         body: jsonEncode(payload),
//       );

//       print("Save API Response: ${response.statusCode} - ${response.body}");

//       if (response.statusCode == 200) {
//         final decodedResponse = jsonDecode(response.body);

//         if (decodedResponse['result'] == 'success') {
//           _showSuccessSnackBar('Return data saved successfully!');

//           // Clear form after successful save
//           _formKey.currentState!.reset();
//           setState(() {
//             selectedCustomer = null;
//             _returnAmountController.clear();
//             _memoController.clear();
//             _searchController.clear();
//             filteredCustomerList = List.from(customerList);
//           });
//         } else {
//           _showErrorSnackBar(
//             decodedResponse['message'] ?? 'Failed to save return data',
//           );
//         }
//       } else {
//         _showErrorSnackBar(
//           'Failed to save return data: ${response.statusCode}',
//         );
//       }
//     } catch (e) {
//       print("Error saving return data: $e");
//       _showErrorSnackBar('Error saving return data: $e');
//     } finally {
//       setState(() => _isSaving = false);
//     }
//   }

//   void _showErrorSnackBar(String message) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(message),
//         backgroundColor: Colors.red,
//         duration: const Duration(seconds: 3),
//       ),
//     );
//   }

//   void _showSuccessSnackBar(String message) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(message),
//         backgroundColor: Colors.green,
//         duration: const Duration(seconds: 3),
//       ),
//     );
//   }

//   Widget _buildCustomerDropdown() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const Text(
//           'Customer',
//           style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
//         ),
//         const SizedBox(height: 8),

//         _isLoading
//             ? const Center(child: CircularProgressIndicator())
//             : DropdownButtonFormField<String>(
//                 value: selectedCustomer,
//                 decoration: InputDecoration(
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   contentPadding: const EdgeInsets.symmetric(
//                     horizontal: 12,
//                     vertical: 16,
//                   ),
//                 ),
//                 isExpanded: true,
//                 hint: const Text('Select Customer'),
//                 items: [
//                   // Special item for search - not selectable
//                   DropdownMenuItem<String>(
//                     value: null,
//                     enabled: false,
//                     child: _buildSearchBar(),
//                   ),
//                   // Customer items
//                   ...filteredCustomerList.map((String customer) {
//                     return DropdownMenuItem<String>(
//                       value: customer,
//                       child: Text(
//                         customer,
//                         overflow: TextOverflow.ellipsis,
//                         style: const TextStyle(fontSize: 16),
//                       ),
//                     );
//                   }).toList(),
//                 ],
//                 onChanged: (String? newValue) {
//                   if (newValue != null) {
//                     setState(() {
//                       selectedCustomer = newValue;
//                       _searchController.clear();
//                       filteredCustomerList = List.from(customerList);
//                     });
//                   }
//                 },
//                 selectedItemBuilder: (BuildContext context) {
//                   return [
//                     if (selectedCustomer != null)
//                       Text(
//                         selectedCustomer!,
//                         overflow: TextOverflow.ellipsis,
//                         style: const TextStyle(fontSize: 16),
//                       )
//                     else
//                       const Text(
//                         'Select Customer',
//                         style: TextStyle(fontSize: 16, color: Colors.grey),
//                       ),
//                   ];
//                 },
//               ),

//         // Show search results count when dropdown is open
//         if (filteredCustomerList.length != customerList.length)
//           Padding(
//             padding: const EdgeInsets.only(top: 8.0),
//             child: Text(
//               '${filteredCustomerList.length} customer(s) found',
//               style: TextStyle(
//                 fontSize: 12,
//                 color: Colors.grey.shade600,
//                 fontStyle: FontStyle.italic,
//               ),
//             ),
//           ),
//       ],
//     );
//   }

//   Widget _buildSearchBar() {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//       decoration: BoxDecoration(
//         color: Colors.grey[100],
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: Colors.grey.shade300),
//       ),
//       child: Row(
//         children: [
//           const Icon(Icons.search, color: Colors.grey, size: 20),
//           const SizedBox(width: 8),
//           Expanded(
//             child: TextField(
//               controller: _searchController,
//               decoration: const InputDecoration(
//                 hintText: 'Search customers...',
//                 border: InputBorder.none,
//                 contentPadding: EdgeInsets.symmetric(horizontal: 4),
//                 isDense: true,
//               ),
//               style: const TextStyle(fontSize: 14),
//               onChanged: (value) => _filterCustomers(),
//             ),
//           ),
//           if (_searchController.text.isNotEmpty)
//             IconButton(
//               icon: const Icon(Icons.clear, size: 16),
//               onPressed: () {
//                 setState(() {
//                   _searchController.clear();
//                   filteredCustomerList = List.from(customerList);
//                 });
//               },
//               padding: EdgeInsets.zero,
//               constraints: const BoxConstraints(),
//             ),
//         ],
//       ),
//     );
//   }

//   Widget _buildReturnAmountField() {
//     return TextFormField(
//       controller: _returnAmountController,
//       decoration: const InputDecoration(
//         labelText: 'Return Amount',
//         border: OutlineInputBorder(),
//         prefixIcon: Icon(Icons.attach_money),
//         contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
//       ),
//       keyboardType: TextInputType.numberWithOptions(decimal: true),
//       validator: (value) {
//         if (value == null || value.isEmpty) {
//           return 'Please enter return amount';
//         }
//         final amount = double.tryParse(value);
//         if (amount == null) {
//           return 'Please enter a valid number';
//         }
//         if (amount <= 0) {
//           return 'Amount must be greater than 0';
//         }
//         return null;
//       },
//     );
//   }

//   Widget _buildMemoField() {
//     return TextFormField(
//       controller: _memoController,
//       decoration: const InputDecoration(
//         labelText: 'Memo (Optional)',
//         border: OutlineInputBorder(),
//         prefixIcon: Icon(Icons.note),
//         contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
//       ),
//       maxLines: 3,
//       textInputAction: TextInputAction.done,
//     );
//   }

//   Widget _buildSaveButton() {
//     return ElevatedButton(
//       style: ElevatedButton.styleFrom(
//         backgroundColor: Colors.green,
//         padding: const EdgeInsets.symmetric(vertical: 16),
//         minimumSize: const Size(double.infinity, 50),
//         foregroundColor: Colors.white,
//       ),
//       onPressed: _isSaving ? null : _saveReturnData,
//       child: _isSaving
//           ? const Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 SizedBox(
//                   width: 20,
//                   height: 20,
//                   child: CircularProgressIndicator(
//                     strokeWidth: 2,
//                     valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//                   ),
//                 ),
//                 SizedBox(width: 10),
//                 Text('Saving...'),
//               ],
//             )
//           : const Text(
//               'Save Return Data',
//               style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//             ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text(
//           'Return Value',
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
//         elevation: 5,
//       ),
//       body: SingleChildScrollView(
//         child: Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: Form(
//             key: _formKey,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const SizedBox(height: 20),

//                 // Header
//                 const Center(
//                   child: Text(
//                     'Enter Return Value',
//                     style: TextStyle(
//                       fontSize: 24,
//                       fontWeight: FontWeight.bold,
//                       color: Colors.blueGrey,
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 30),

//                 // Customer Dropdown with Search
//                 _buildCustomerDropdown(),
//                 const SizedBox(height: 20),

//                 // Return Amount Field
//                 _buildReturnAmountField(),
//                 const SizedBox(height: 20),

//                 // Memo Field
//                 _buildMemoField(),
//                 const SizedBox(height: 30),

//                 // Save Button
//                 _buildSaveButton(),
//                 const SizedBox(height: 20),

//                 // Information Text
//                 Container(
//                   padding: const EdgeInsets.all(12),
//                   decoration: BoxDecoration(
//                     color: Colors.blue.shade50,
//                     borderRadius: BorderRadius.circular(8),
//                     border: Border.all(color: Colors.blue.shade100),
//                   ),
//                   child: const Row(
//                     children: [
//                       Icon(Icons.info, color: Colors.blue, size: 20),
//                       SizedBox(width: 10),
//                       Expanded(
//                         child: Text(
//                           'Click the dropdown to open customer list with search. Type to filter customers and select one.',
//                           style: TextStyle(color: Colors.blue, fontSize: 14),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class ReturnValue extends StatefulWidget {
  const ReturnValue({super.key});

  @override
  State<ReturnValue> createState() => _ReturnValueState();
}

class _ReturnValueState extends State<ReturnValue> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _returnAmountController = TextEditingController();
  final TextEditingController _memoController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();

  final storage = const FlutterSecureStorage();

  List<String> customerList = [];
  List<String> filteredCustomerList = [];
  String? selectedCustomer;
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _fetchCustomers();
    _searchController.addListener(_filterCustomers);
  }

  @override
  void dispose() {
    _returnAmountController.dispose();
    _memoController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  // Filter customers based on search query
  void _filterCustomers() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        filteredCustomerList = List.from(customerList);
      } else {
        filteredCustomerList = customerList.where((customer) {
          return customer.toLowerCase().contains(query);
        }).toList();
      }
    });
  }

  // Fetch customers from the API
  Future<void> _fetchCustomers() async {
    final token1 = await storage.read(key: 'token1');
    final token2 = await storage.read(key: 'token2');

    if (token1 == null || token2 == null) {
      _showErrorSnackBar('Authentication error. Please log in again.');
      setState(() => _isLoading = false);
      return;
    }

    try {
      final response = await http.post(
        Uri.parse('https://208.117.85.251/main_api/Api/createLoadingSheets'),
        headers: {'Content-Type': 'application/json', 'api-key': token2},
        body: jsonEncode({'tokenX': token1}),
      );

      print("Customers API Response: ${response.body}");

      if (response.statusCode == 200) {
        final decodedResponse = jsonDecode(response.body);

        if (decodedResponse['result'] == 'success' &&
            decodedResponse['LoadingSheets'] != null &&
            decodedResponse['LoadingSheets']['invoiceList'] != null) {
          final invoiceList =
              decodedResponse['LoadingSheets']['invoiceList'] as List;

          // Extract unique customer names
          final Set<String> uniqueCustomers = {};
          for (var invoice in invoiceList) {
            final customerName = invoice['cusName']?.toString();
            if (customerName != null && customerName.isNotEmpty) {
              uniqueCustomers.add(customerName);
            }
          }

          setState(() {
            customerList = uniqueCustomers.toList()..sort();
            filteredCustomerList = List.from(customerList);
            _isLoading = false;
          });

          print("Loaded ${customerList.length} customers");
        } else {
          _showErrorSnackBar('Failed to load customer data from API');
          setState(() => _isLoading = false);
        }
      } else {
        _showErrorSnackBar('Failed to fetch customers: ${response.statusCode}');
        setState(() => _isLoading = false);
      }
    } catch (e) {
      print("Error fetching customers: $e");
      _showErrorSnackBar('Error loading customers: $e');
      setState(() => _isLoading = false);
    }
  }

  // Save return data to the API
  Future<void> _saveReturnData() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (selectedCustomer == null || selectedCustomer!.isEmpty) {
      _showErrorSnackBar('Please select a customer');
      return;
    }

    setState(() => _isSaving = true);

    final token1 = await storage.read(key: 'token1');
    final token2 = await storage.read(key: 'token2');

    if (token1 == null || token2 == null) {
      _showErrorSnackBar('Authentication error. Please log in again.');
      setState(() => _isSaving = false);
      return;
    }

    try {
      final payload = {
        "tokenX": token1,
        "returndata": [
          {
            "customerName": selectedCustomer,
            "returnAmount": _returnAmountController.text,
            "memo": _memoController.text.isEmpty ? "" : _memoController.text,
          },
        ],
      };

      print("Saving payload: ${jsonEncode(payload)}");

      final response = await http.post(
        Uri.parse('https://208.117.85.251/main_api/Api/saveCustomerReturndata'),
        headers: {'Content-Type': 'application/json', 'api-key': token2},
        body: jsonEncode(payload),
      );

      print("Save API Response: ${response.statusCode} - ${response.body}");

      if (response.statusCode == 200) {
        final decodedResponse = jsonDecode(response.body);

        if (decodedResponse['result'] == 'success') {
          _showSuccessSnackBar('Return data saved successfully!');

          // Clear form after successful save
          _formKey.currentState!.reset();
          setState(() {
            selectedCustomer = null;
            _returnAmountController.clear();
            _memoController.clear();
            _searchController.clear();
            filteredCustomerList = List.from(customerList);
          });
        } else {
          _showErrorSnackBar(
            decodedResponse['message'] ?? 'Failed to save return data',
          );
        }
      } else {
        _showErrorSnackBar(
          'Failed to save return data: ${response.statusCode}',
        );
      }
    } catch (e) {
      print("Error saving return data: $e");
      _showErrorSnackBar('Error saving return data: $e');
    } finally {
      setState(() => _isSaving = false);
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Widget _buildCustomerDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Customer',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 8),

        // Search Bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Row(
            children: [
              const Icon(Icons.search, color: Colors.grey, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    hintText: 'Search customers...',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 4),
                    isDense: true,
                  ),
                  style: const TextStyle(fontSize: 14),
                  onChanged: (value) {
                    // Real-time filtering happens automatically due to the listener
                  },
                ),
              ),
              if (_searchController.text.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.clear, size: 16),
                  onPressed: () {
                    setState(() {
                      _searchController.clear();
                      filteredCustomerList = List.from(customerList);
                    });
                  },
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Customer Dropdown
        _isLoading
            ? const Center(child: CircularProgressIndicator())
            : DropdownButtonFormField<String>(
                value: selectedCustomer,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 16,
                  ),
                ),
                isExpanded: true,
                hint: Text(
                  filteredCustomerList.isEmpty
                      ? 'No customers found'
                      : 'Select Customer',
                ),
                items: filteredCustomerList.map((String customer) {
                  return DropdownMenuItem<String>(
                    value: customer,
                    child: Text(
                      customer,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 16),
                    ),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    selectedCustomer = newValue;
                  });
                },
              ),

        // Show search results count
        if (_searchController.text.isNotEmpty &&
            filteredCustomerList.length != customerList.length)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Text(
              '${filteredCustomerList.length} customer(s) found',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildReturnAmountField() {
    return TextFormField(
      controller: _returnAmountController,
      decoration: const InputDecoration(
        labelText: 'Return Amount',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.attach_money),
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      ),
      keyboardType: TextInputType.numberWithOptions(decimal: true),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter return amount';
        }
        final amount = double.tryParse(value);
        if (amount == null) {
          return 'Please enter a valid number';
        }
        if (amount <= 0) {
          return 'Amount must be greater than 0';
        }
        return null;
      },
    );
  }

  Widget _buildMemoField() {
    return TextFormField(
      controller: _memoController,
      decoration: const InputDecoration(
        labelText: 'Memo (Optional)',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.note),
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      ),
      maxLines: 3,
      textInputAction: TextInputAction.done,
    );
  }

  Widget _buildSaveButton() {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.green,
        padding: const EdgeInsets.symmetric(vertical: 16),
        minimumSize: const Size(double.infinity, 50),
        foregroundColor: Colors.white,
      ),
      onPressed: _isSaving ? null : _saveReturnData,
      child: _isSaving
          ? const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
                SizedBox(width: 10),
                Text('Saving...'),
              ],
            )
          : const Text(
              'Save Return Data',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Return Value',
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
        elevation: 5,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),

                // Header
                const Center(
                  child: Text(
                    'Enter Return Value',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.blueGrey,
                    ),
                  ),
                ),
                const SizedBox(height: 30),

                // Customer Dropdown with Search
                _buildCustomerDropdown(),
                const SizedBox(height: 20),

                // Return Amount Field
                _buildReturnAmountField(),
                const SizedBox(height: 20),

                // Memo Field
                _buildMemoField(),
                const SizedBox(height: 30),

                // Save Button
                _buildSaveButton(),
                const SizedBox(height: 20),

                // Information Text
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue.shade100),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info, color: Colors.blue, size: 20),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Type in the search field to filter customers. The dropdown will show only matching customers as you type.',
                          style: TextStyle(color: Colors.blue, fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
