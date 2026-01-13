// import 'dart:convert';

// import 'package:http/http.dart' as http;

// class _InvoiceState extends State<Invoice> {
//   BlueThermalPrinter printer = BlueThermalPrinter.instance;
//   List<BluetoothDevice> devices = [];
//   BluetoothDevice? selectedDevice;

//   String companyName = '';
//   String companyAddress = '';
//   String companyPhone = '';

//   // Replace these with your actual tokens
//   final String token1 = 'your_token1_here'; // Replace with your actual token1
//   final String token2 = 'your_token2_here'; // Replace with your actual token2

//   @override
//   void initState() {
//     super.initState();
//     _getAvailablePrinters();
//     _fetchInvoiceSerial(); // Fetch the invoice serial data
//   }

//   Future<void> _fetchInvoiceSerial() async {
//     // Prepare the invoice data as needed
//     var invoiceData = {
//       // Add your invoice data here
//       // For example:
//       'invoiceId': widget.route,
//       'customerName': widget.name,
//       // Add other necessary fields
//     };

//     try {
//       final response = await http.post(
//         Uri.parse('http://www.cloudaccountz.com/main_api/Api/invSerial'),
//         headers: {
//           'api-key': token2,
//           'Content-Type': 'application/json',
//         },
//         body: jsonEncode({
//           'tokenX': token1,
//           'invoiceData': invoiceData,
//         }),
//       );

//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         if (data['result'] == 'success' && data['invSerial'].isNotEmpty) {
//           setState(() {
//             companyName = data['invSerial'][0]['companyName'];
//             companyAddress = data['invSerial'][0]['address'];
//             companyPhone = data['invSerial'][0]['phone'];
//           });
//         }
//       } else {
//         // Handle error
//         print('Failed to load invoice serial data: ${response.statusCode}');
//       }
//     } catch (e) {
//       // Handle exceptions
//       print('Error fetching invoice serial data: $e');
//     }
//   }

//   // Modify the _generateInvoiceText method to include the fetched company details
//   String _generateInvoiceText() {
//     StringBuffer sb = StringBuffer();

//     // Header
//     sb.writeln('$companyName');
//     sb.writeln('$companyAddress');
//     sb.writeln('$companyPhone');
//     sb.writeln('------------------------');
    
//     // Customer Info
//     sb.writeln('Invoice No: ${widget.route}');
//     sb.writeln('Customer: ${widget.name}');
//     sb.writeln('Address: ${widget.address}');
//     sb.writeln('------------------------');

//     // Added Items
//     sb.writeln('.....ADDED ITEMS.....');
//     sb.writeln('${_formatText('Name', 18)}${_formatText('Rate', 8)}${_formatText('Qty', 8)}${_formatText('Price', 8)}');
//     for (var item in widget.addedItems) {
//       sb.writeln('${_formatText(item['itemName'], 40)}');
//       sb.writeln('${_formatText('', 20)}${_formatText(item['itemRate'].toStringAsFixed(2), 8)}${_formatText(item['quantity'].toString(), 8)}${_formatText(item['totalPrice'].toStringAsFixed(2), 8)}');
//     }
//     sb.writeln('------------------------');
//     sb.writeln('Total Item Price: \t\t${widget.totalPrice.toStringAsFixed(2)}');
//     sb.writeln('------------------------');

//     // Returned Items
//     if (widget.returnedItems.isNotEmpty) {
//       sb.writeln('.....RETURNED ITEMS.....');
//       sb.writeln('${_formatText('Name', 18)}\t${_formatText('Qty', 8)}\t${_formatText('Price', 8)}');
//       for (var item in widget.returnedItems) {
//         sb.writeln('${_formatText(item['itemName'], 40)}');
//         sb.writeln('${_formatText('', 20)}\t${_formatText(item['quantity'].toString(), 8)}${_formatText(item['totalReturns'].toStringAsFixed(2), 8)}');
//       }
//       sb.writeln('------------------------');
//       sb.writeln('Total Returns: \t\t-${widget.totalReturn.toStringAsFixed(2)}');
//       sb.writeln('------------------------');
//     }

//     // Free Issues
//     if (widget.freeIssue.isNotEmpty) {
//       sb.writeln('.....FREE ITEMS.....');
//       sb.writeln('\t\t\t\tQty');
//       for (var item in widget.freeIssue) {
//         sb.writeln('${item['itemName']}\t${item['quantity']}');
//       }
//     }
//     sb.writeln('------------------------');

//     // Payment Details
//     sb.writeln('PAYMENT DETAILS:');
//     sb.writeln('Total Amount:\t\t${widget.total.toStringAsFixed(2)}');
//     sb.writeln('Cash:\t\t\t${(widget.cash ?? 0.0).toStringAsFixed(2)}');
//     sb.writeln('Cheque:\t\t\t${(widget.cheque ?? 0.0).toStringAsFixed(2)}');
//     sb.writeln('Balance:\t\t${(widget.balance ?? 0.0).toStringAsFixed(2)}');
//     sb.writeln('------------------------');

//     // Footer
//     sb.writeln('Thank you for shopping with us');
//     sb.writeln('Any Inquiry: $companyPhone');

//     return sb.toString();
//   }

//   // ... rest of your code remains unchanged
// }