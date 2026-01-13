import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // For input formatters
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class CustomerMoreDetails extends StatefulWidget {
  final String customerName;

  const CustomerMoreDetails({super.key, required this.customerName});

  @override
  _CustomerMoreDetailsState createState() => _CustomerMoreDetailsState();
}

class _CustomerMoreDetailsState extends State<CustomerMoreDetails> {
  bool _isLoading = true;
  List<Map<String, String>> invoices = [];
  int? selectedInvoice;
  String _selectedPaymentMethod = 'Cash'; // Default payment method
  final TextEditingController _paymentController = TextEditingController();
  final TextEditingController _referenceController = TextEditingController();
  final TextEditingController _memoController = TextEditingController();

  @override
  void initState() {
    super.initState();
    print('Name: ${widget.customerName}');
    _loadCustomerOutstanding();
  }

  Future<void> _loadCustomerOutstanding() async {
    const storage = FlutterSecureStorage();
    final token1 = await storage.read(key: 'token1');
    final token2 = await storage.read(key: 'token2');

    if (token1 == null || token2 == null) {
      setState(() {
        _isLoading = false;
      });
      throw Exception('Token not found');
    }

    try {
      final response = await http.post(
        Uri.parse(
          'http://208.117.85.251/main_api/Api/get_customersoutstanding',
        ),
        headers: {'Content-Type': 'application/json', 'api-key': token2},
        body: jsonEncode({
          "customerName": widget.customerName,
          "tokenX": token1,
        }),
      );

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);

        if (jsonResponse['result'] == 'success') {
          // Convert each item in outstandinglist to Map<String, String>
          List<Map<String, String>> invoiceList = [];
          for (var item in jsonResponse['outstandinglist']) {
            // Inside the loop where you process outstandinglist
            if (item['DueAmount'] > 0) {
              // Only add invoices with due amounts
              invoiceList.add({
                'cusName': item['cusName'] ?? '',
                'invDate': item['invDate'] ?? '',
                'invNo': item['invNo'] ?? '',
                'DueAmount': item['DueAmount'].toString(),
                'invAmount': item['invAmount']?.toString() ?? '',
              });
            }
          }

          setState(() {
            invoices = invoiceList;
            _isLoading = false;
          });
        } else {
          setState(() {
            _isLoading = false;
          });
          throw Exception('API returned unsuccessful result');
        }
      } else {
        setState(() {
          _isLoading = false;
        });
        throw Exception('Failed to load data: ${response.body}');
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error loading data: $e")));
    }
  }

  List<Map<String, String>> _extractJson(String responseBody) {
    try {
      RegExp regExp = RegExp(
        r"\[\s*(\d+)\s*\]\s*=>\s*Array\s*\((.*?)\)",
        multiLine: true,
        dotAll: true,
      );

      List<Map<String, String>> extractedData = [];

      for (var match in regExp.allMatches(responseBody)) {
        String invoiceData = match.group(2)!;
        RegExp keyValueRegExp = RegExp(
          r"\[\s*([\w\d]+)\s*\]\s*=>\s*([^,\)\]\n]+)",
        );

        Map<String, String> invoice = {};
        for (var keyValueMatch in keyValueRegExp.allMatches(invoiceData)) {
          String key = keyValueMatch.group(1)!.trim();
          String value = keyValueMatch.group(2)!.trim().replaceAll("'", "");
          invoice[key] = value;
        }

        extractedData.add(invoice);
      }
      return extractedData;
    } catch (e) {
      return [];
    }
  }

  double _calculateDueAmount() {
    if (selectedInvoice == null) return 0;
    return double.tryParse(invoices[selectedInvoice!]['DueAmount'] ?? '0') ?? 0;
  }

  void _savePayment() async {
    String paymentAmount = _paymentController.text.trim();
    String referenceNo = _referenceController.text.trim();
    String memo = _memoController.text.trim();

    if (paymentAmount.isEmpty || double.tryParse(paymentAmount) == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a valid payment amount")),
      );
      return;
    }

    if (selectedInvoice == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please select an invoice")));
      return;
    }

    double dueAmount = _calculateDueAmount();
    double enteredAmount = double.tryParse(paymentAmount) ?? 0;

    // Check if the entered amount exceeds the due amount
    if (enteredAmount > dueAmount) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Payment amount cannot exceed the due amount of ${dueAmount.toStringAsFixed(2)}",
          ),
        ),
      );
      return;
    }

    const storage = FlutterSecureStorage();
    final token1 = await storage.read(key: 'token1');
    final token2 = await storage.read(key: 'token2');

    if (token1 == null || token2 == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Authentication tokens not found")),
      );
      return;
    }

    Map<String, String> selectedInvoiceData = invoices[selectedInvoice!];

    // Format the data according to the API's requirements
    Map<String, dynamic> paymentData = {
      "tokenX": token1,
      "cusPayment": [
        {
          "cusName": widget.customerName,
          "invNo": selectedInvoiceData['invNo'] ?? '0000',
          "invDate": selectedInvoiceData['invDate'] ?? '00/00/00',
          "invVal": selectedInvoiceData['invAmount'] ?? '0.00',
          "dueVal": selectedInvoiceData['DueAmount'] ?? '0.00',
          "Amount": paymentAmount,
          "date": DateTime.now().toIso8601String().split(
            'T',
          )[0], // Current date in YYYY-MM-DD format
          "pmtmethod": _selectedPaymentMethod,
          "memo": memo.isNotEmpty
              ? memo
              : "Payment via $_selectedPaymentMethod", // Use custom memo if provided
          //"rep": referenceNo, // Replace with actual rep if available
          "refno": referenceNo, // Include reference number
        },
      ],
    };

    try {
      print(
        "Sending payment data to API: ${jsonEncode(paymentData)}",
      ); // Log the payment data being sent

      final response = await http.post(
        Uri.parse('https://208.117.85.251/main_api/Api/saveCusPayment'),
        headers: {'Content-Type': 'application/json', 'api-key': token2},
        body: jsonEncode(paymentData),
      );

      print(
        "API Response Status Code: ${response.statusCode}",
      ); // Log the status code
      print("API Response Body: ${response.body}"); // Log the response body

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Payment of $paymentAmount via $_selectedPaymentMethod submitted successfully.",
            ),
          ),
        );
        // Optionally, you can refresh the invoice list or close the dialog
        Navigator.of(context).pop();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to submit payment: ${response.body}")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("An error occurred: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Customer Details'),
      content: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : invoices.isEmpty
          ? const Text("No invoices found")
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Customer: ${widget.customerName}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: invoices.asMap().entries.map((entry) {
                        int index = entry.key;
                        Map<String, String> invoice = entry.value;
                        bool isSelected = selectedInvoice == index;
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedInvoice = isSelected ? null : index;
                            });
                          },
                          child: Container(
                            constraints: BoxConstraints(
                              minWidth:
                                  MediaQuery.of(context).size.width *
                                  0.8, // Minimum 80% of screen width
                              maxWidth:
                                  MediaQuery.of(context).size.width *
                                  0.9, // Maximum 90% of screen width
                            ),
                            padding: const EdgeInsets.all(
                              12,
                            ), // Increased padding for better spacing
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Colors.lightGreen.withOpacity(0.2)
                                  : Colors.transparent,
                              border: Border.all(
                                color: isSelected
                                    ? Colors.lightGreen
                                    : Colors.grey,
                                width: 1.5, // Slightly thicker border
                              ),
                              borderRadius: BorderRadius.circular(
                                10,
                              ), // Slightly larger radius
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment
                                  .start, // Align items at the top
                              children: [
                                Expanded(
                                  // Makes the left column take available space
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Invoice No: ${invoice['invNo'] ?? '0000'}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ), // Bold invoice number
                                      ),
                                      const SizedBox(
                                        height: 4,
                                      ), // Added spacing between lines
                                      Text(
                                        'Date: ${invoice['invDate'] ?? '00/00/00'}',
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Total: ${invoice['invAmount'] ?? '0.00'}',
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Due: ${invoice['DueAmount'] ?? '0.00'}',
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  isSelected
                                      ? Icons.radio_button_checked
                                      : Icons.radio_button_unchecked,
                                  color: isSelected
                                      ? Colors.lightGreen
                                      : Colors.grey,
                                  size: 24, // Slightly larger icon
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                if (selectedInvoice != null)
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Due Amount: ${_calculateDueAmount().toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 10),

                          // Payment Method Selection (Radio Buttons)
                          Row(
                            children: [
                              Radio(
                                value: 'Cash',
                                groupValue: _selectedPaymentMethod,
                                onChanged: (value) {
                                  setState(() {
                                    _selectedPaymentMethod = value.toString();
                                  });
                                },
                              ),
                              const Text('Cash'),
                              Radio(
                                value: 'Cheque',
                                groupValue: _selectedPaymentMethod,
                                onChanged: (value) {
                                  setState(() {
                                    _selectedPaymentMethod = value.toString();
                                  });
                                },
                              ),
                              const Text('Cheque'),
                            ],
                          ),
                          const SizedBox(height: 10),

                          // Payment Form inside a Scrollable Container
                          SingleChildScrollView(
                            child: Column(
                              children: [
                                TextField(
                                  controller: _paymentController,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                  ], // Allow only numbers
                                  decoration: const InputDecoration(
                                    labelText: "Enter Payment Amount",
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                TextField(
                                  controller: _referenceController,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                  ], // Allow only numbers
                                  decoration: const InputDecoration(
                                    labelText: "Enter Reference No",
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                TextField(
                                  controller: _memoController,
                                  decoration: const InputDecoration(
                                    labelText: "Memo",
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('CANCEL'),
        ),
        TextButton(
          style: TextButton.styleFrom(
            foregroundColor: const Color.fromARGB(255, 3, 122, 39),
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 20),
          ),
          onPressed: _savePayment,
          child: const Text('PAYMENT'),
        ),
      ],
    );
  }
}

// import 'dart:convert';

// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart'; // For input formatters
// import 'package:flutter_secure_storage/flutter_secure_storage.dart';
// import 'package:http/http.dart' as http;

// class CustomerMoreDetails extends StatefulWidget {
//   const CustomerMoreDetails({Key? key}) : super(key: key);

//   @override
//   _CustomerMoreDetailsState createState() => _CustomerMoreDetailsState();
// }

// class _CustomerMoreDetailsState extends State<CustomerMoreDetails> {
//   bool _isLoading = false;
//   List<Map<String, String>> invoices = [];
//   int? selectedInvoice;
//   String _selectedPaymentMethod = 'Cash'; // Default payment method
//   final TextEditingController _paymentController = TextEditingController();
//   final TextEditingController _referenceController = TextEditingController();
//   final TextEditingController _memoController = TextEditingController();
//   final TextEditingController _searchController = TextEditingController(); // Controller for the search bar

//   @override
//   void dispose() {
//     _searchController.dispose();
//     super.dispose();
//   }

//   Future<void> _loadCustomerOutstanding(String customerName) async {
//     setState(() {
//       _isLoading = true;
//     });

//     final storage = const FlutterSecureStorage();
//     final token1 = await storage.read(key: 'token1');
//     final token2 = await storage.read(key: 'token2');

//     if (token1 == null || token2 == null) {
//       setState(() {
//         _isLoading = false;
//       });
//       throw Exception('Token not found');
//     }

//     try {
//       final response = await http.post(
//         Uri.parse('http://www.cloudaccountz.com/main_api/Api/get_customersoutstanding'),
//         headers: {
//           'Content-Type': 'application/json',
//           'api-key': token2,
//         },
//         body: jsonEncode({
//           "customerName": customerName,
//           "tokenX": token1,
//         }),
//       );

//       if (response.statusCode == 200) {
//         final cleanedResponse = _extractJson(response.body);

//         setState(() {
//           invoices = cleanedResponse;
//           _isLoading = false;
//         });
//       } else {
//         setState(() {
//           _isLoading = false;
//         });
//         throw Exception('Failed to load data: ${response.body}');
//       }
//     } catch (e) {
//       setState(() {
//         _isLoading = false;
//       });
//     }
//   }

//   List<Map<String, String>> _extractJson(String responseBody) {
//     try {
//       RegExp regExp = RegExp(
//         r"\[\s*(\d+)\s*\]\s*=>\s*Array\s*\((.*?)\)",
//         multiLine: true,
//         dotAll: true,
//       );

//       List<Map<String, String>> extractedData = [];

//       for (var match in regExp.allMatches(responseBody)) {
//         String invoiceData = match.group(2)!;
//         RegExp keyValueRegExp = RegExp(r"\[\s*([\w\d]+)\s*\]\s*=>\s*([^,\)\]\n]+)");

//         Map<String, String> invoice = {};
//         for (var keyValueMatch in keyValueRegExp.allMatches(invoiceData)) {
//           String key = keyValueMatch.group(1)!.trim();
//           String value = keyValueMatch.group(2)!.trim().replaceAll("'", "");
//           invoice[key] = value;
//         }

//         extractedData.add(invoice);
//       }
//       return extractedData;
//     } catch (e) {
//       return [];
//     }
//   }

//   double _calculateDueAmount() {
//     if (selectedInvoice == null) return 0;
//     return double.tryParse(invoices[selectedInvoice!]['DueAmount'] ?? '0') ?? 0;
//   }

//   void _savePayment() async {
//     String paymentAmount = _paymentController.text.trim();
//     String referenceNo = _referenceController.text.trim();
//     String memo = _memoController.text.trim();

//     if (paymentAmount.isEmpty || double.tryParse(paymentAmount) == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Please enter a valid payment amount")),
//       );
//       return;
//     }

//     if (selectedInvoice == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Please select an invoice")),
//       );
//       return;
//     }

//     double dueAmount = _calculateDueAmount();
//     double enteredAmount = double.tryParse(paymentAmount) ?? 0;

//     // Check if the entered amount exceeds the due amount
//     if (enteredAmount > dueAmount) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Payment amount cannot exceed the due amount of ${dueAmount.toStringAsFixed(2)}")),
//       );
//       return;
//     }

//     final storage = const FlutterSecureStorage();
//     final token1 = await storage.read(key: 'token1');
//     final token2 = await storage.read(key: 'token2');

//     if (token1 == null || token2 == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Authentication tokens not found")),
//       );
//       return;
//     }

//     Map<String, String> selectedInvoiceData = invoices[selectedInvoice!];

//     // Format the data according to the API's requirements
//     Map<String, dynamic> paymentData = {
//       "tokenX": token1,
//       "cusPayment": [
//         {
//           "cusName": _searchController.text.trim(), // Use the searched customer name
//           "invNo": selectedInvoiceData['invNo'] ?? '0000',
//           "invDate": selectedInvoiceData['invDate'] ?? '00/00/00',
//           "invVal": selectedInvoiceData['invAmount'] ?? '0.00',
//           "dueVal": selectedInvoiceData['DueAmount'] ?? '0.00',
//           "Amount": paymentAmount,
//           "date": DateTime.now().toIso8601String().split('T')[0], // Current date in YYYY-MM-DD format
//           "pmtmethod": _selectedPaymentMethod,
//           "memo": memo.isNotEmpty ? memo : "Payment via $_selectedPaymentMethod", // Use custom memo if provided
//           "refno": referenceNo, // Include reference number
//         }
//       ]
//     };

//     try {
//       print("Sending payment data to API: ${jsonEncode(paymentData)}"); // Log the payment data being sent

//       final response = await http.post(
//         Uri.parse('https://www.cloudaccountz.com/main_api/Api/saveCusPayment'),
//         headers: {
//           'Content-Type': 'application/json',
//           'api-key': token2,
//         },
//         body: jsonEncode(paymentData),
//       );

//       print("API Response Status Code: ${response.statusCode}"); // Log the status code
//       print("API Response Body: ${response.body}"); // Log the response body

//       if (response.statusCode == 200) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text("Payment of $paymentAmount via $_selectedPaymentMethod submitted successfully.")),
//         );
//         // Optionally, you can refresh the invoice list or close the dialog
//         Navigator.of(context).pop();
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text("Failed to submit payment: ${response.body}")),
//         );
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("An error occurred: $e")),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return AlertDialog(
//       title: Text('Customer Details'),
//       content: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           // Search Bar
//           TextField(
//             controller: _searchController,
//             decoration: InputDecoration(
//               labelText: 'Enter Customer Name',
//               border: OutlineInputBorder(),
//               suffixIcon: IconButton(
//                 icon: Icon(Icons.search),
//                 onPressed: () {
//                   final customerName = _searchController.text.trim();
//                   if (customerName.isNotEmpty) {
//                     _loadCustomerOutstanding(customerName);
//                   } else {
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       SnackBar(content: Text("Please enter a customer name")),
//                     );
//                   }
//                 },
//               ),
//             ),
//           ),
//           SizedBox(height: 16),
//           _isLoading
//               ? Center(child: CircularProgressIndicator())
//               : invoices.isEmpty
//                   ? Text("No invoices found")
//                   : Expanded(
//                       child: SingleChildScrollView(
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               'Customer: ${_searchController.text.trim()}',
//                               style: TextStyle(fontWeight: FontWeight.bold),
//                             ),
//                             SizedBox(height: 8),
//                             Column(
//                               children: invoices.asMap().entries.map((entry) {
//                                 int index = entry.key;
//                                 Map<String, String> invoice = entry.value;
//                                 bool isSelected = selectedInvoice == index;
//                                 return GestureDetector(
//                                   onTap: () {
//                                     setState(() {
//                                       selectedInvoice = isSelected ? null : index;
//                                     });
//                                   },
//                                   child: Container(
//                                     padding: EdgeInsets.all(8),
//                                     margin: EdgeInsets.symmetric(vertical: 4),
//                                     decoration: BoxDecoration(
//                                       color: isSelected ? Colors.lightGreen.withOpacity(0.2) : Colors.transparent,
//                                       border: Border.all(color: isSelected ? Colors.lightGreen : Colors.grey),
//                                       borderRadius: BorderRadius.circular(8),
//                                     ),
//                                     child: Row(
//                                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                       children: [
//                                         Column(
//                                           crossAxisAlignment: CrossAxisAlignment.start,
//                                           children: [
//                                             Text('Invoice No: ${invoice['invNo'] ?? '0000'}'),
//                                             Text('Invoice Date: ${invoice['invDate'] ?? '00/00/00'}'),
//                                             Text('Total Amount: ${invoice['invAmount'] ?? '0.00'}'),
//                                             Text('Total Due Amount: ${invoice['DueAmount'] ?? '0.00'}'),
//                                           ],
//                                         ),
//                                         Icon(
//                                           isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
//                                           color: isSelected ? Colors.lightGreen : Colors.grey,
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 );
//                               }).toList(),
//                             ),
//                             if (selectedInvoice != null)
//                               Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Text(
//                                     'Due Amount: ${_calculateDueAmount().toStringAsFixed(2)}',
//                                     style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
//                                   ),
//                                   SizedBox(height: 10),
//                                   // Payment Method Selection (Radio Buttons)
//                                   Row(
//                                     children: [
//                                       Radio(
//                                         value: 'Cash',
//                                         groupValue: _selectedPaymentMethod,
//                                         onChanged: (value) {
//                                           setState(() {
//                                             _selectedPaymentMethod = value.toString();
//                                           });
//                                         },
//                                       ),
//                                       Text('Cash'),
//                                       Radio(
//                                         value: 'Cheque',
//                                         groupValue: _selectedPaymentMethod,
//                                         onChanged: (value) {
//                                           setState(() {
//                                             _selectedPaymentMethod = value.toString();
//                                           });
//                                         },
//                                       ),
//                                       Text('Cheque'),
//                                     ],
//                                   ),
//                                   SizedBox(height: 10),
//                                   // Payment Form
//                                   TextField(
//                                     controller: _paymentController,
//                                     keyboardType: TextInputType.number,
//                                     inputFormatters: [FilteringTextInputFormatter.digitsOnly], // Allow only numbers
//                                     decoration: InputDecoration(
//                                       labelText: "Enter Payment Amount",
//                                       border: OutlineInputBorder(),
//                                     ),
//                                   ),
//                                   SizedBox(height: 10),
//                                   TextField(
//                                     controller: _referenceController,
//                                     keyboardType: TextInputType.number,
//                                     inputFormatters: [FilteringTextInputFormatter.digitsOnly], // Allow only numbers
//                                     decoration: InputDecoration(
//                                       labelText: "Enter Reference No",
//                                       border: OutlineInputBorder(),
//                                     ),
//                                   ),
//                                   SizedBox(height: 10),
//                                   TextField(
//                                     controller: _memoController,
//                                     decoration: InputDecoration(
//                                       labelText: "Memo",
//                                       border: OutlineInputBorder(),
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                           ],
//                         ),
//                       ),
//                     ),
//         ],
//       ),
//       actions: [
//         TextButton(
//           style: TextButton.styleFrom(
//             primary: Color.fromARGB(255, 3, 122, 39),
//             padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 20),
//           ),
//           onPressed: _savePayment,
//           child: const Text('PAYMENT'),
//         ),
//         TextButton(
//           onPressed: () => Navigator.of(context).pop(),
//           child: Text('CANCEL'),
//         ),
//       ],
//     );
//   }
// }
