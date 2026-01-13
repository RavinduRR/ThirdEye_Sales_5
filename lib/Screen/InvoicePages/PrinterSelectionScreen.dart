// // import 'package:esc_pos_utils/esc_pos_utils.dart';
// // import 'package:flutter/material.dart';
// // import 'package:flutter_bluetooth_printer/flutter_bluetooth_printer.dart'; // Ensure you have the correct import

// // class PrinterSelectionScreen extends StatefulWidget {
// //   final String route;
// //   final String name;
// //   final String address;
// //   final List<Map<String, dynamic>> addedItems;
// //   final List<Map<String, dynamic>> returnedItems;
// //   final List<Map<String, dynamic>> freeIssue;
// //   final double totalPrice;
// //   final double totalReturn;
// //   final double? cash;
// //   final double? cheque;
// //   final double? balance;
// //   final double total;

// //   PrinterSelectionScreen({
// //     required this.route,
// //     required this.name,
// //     required this.address,
// //     required this.addedItems,
// //     required this.returnedItems,
// //     required this.freeIssue,
// //     required this.totalPrice,
// //     required this.totalReturn,
// //     required this.cash,
// //     required this.cheque,
// //     required this.balance,
// //     required this.total,
// //   });

// //   @override
// //   _PrinterSelectionScreenState createState() => _PrinterSelectionScreenState();
// // }

// // class _PrinterSelectionScreenState extends State<PrinterSelectionScreen> {
// //   List<BluetoothDevice> _devices = [];
// //   BluetoothDevice? _selectedDevice;
// //   bool _isLoading = false;

// //   @override
// //   void initState() {
// //     super.initState();
// //     // _loadPrinters();
// //   }

// // //   Future<void> _loadPrinters() async {
// // //   setState(() => _isLoading = true);
// // //   try {
// // //     // Fetch bonded devices
// // //     _devices = await FlutterBluetoothPrinter.getBondedDevices();
// // //   } catch (e) {
// // //     ScaffoldMessenger.of(context).showSnackBar(
// // //       SnackBar(content: Text('Error loading printers: $e')),
// // //     );
// // //   } finally {
// // //     setState(() => _isLoading = false);
// // //   }
// // // }

// //   Future<void> _printInvoice() async {
// //     if (_selectedDevice == null) {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         SnackBar(content: Text('Please select a printer')),
// //       );
// //       return;
// //     }

// //     setState(() => _isLoading = true);
// //     try {
// //       final profile = await CapabilityProfile.load();
// //       final generator = Generator(PaperSize.mm58, profile);
// //       List<int> bytes = [];

// //       // Add header
// //       bytes += generator.text('THIRD EYE ERP DISTRIBUTION',
// //           styles: PosStyles(align: PosAlign.center, bold: true));
// //       bytes += generator.text('KOTTAWA 077xxxxxxx',
// //           styles: PosStyles(align: PosAlign.center));
// //       bytes += generator.hr();

// //       // Add customer info
// //       bytes += generator.text('Route: ${widget.route}');
// //       bytes += generator.text('Customer: ${widget.name}');
// //       bytes += generator.text('Address: ${widget.address}');
// //       bytes += generator.hr();

// //       // Add items
// //       bytes += generator.text('Added Items',
// //           styles: PosStyles(bold: true));
// //       for (var item in widget.addedItems) {
// //         bytes += generator.row([
// //           PosColumn(text: item['itemName'], width: 4),
// //           PosColumn(text: item['quantity'].toString(), width: 2),
// //           PosColumn(
// //               text: item['totalPrice'].toStringAsFixed(2), width: 6),
// //         ]);
// //       }
// //       bytes += generator.hr();
// //       bytes += generator.row([
// //         PosColumn(text: 'Total Price:', width: 6),
// //         PosColumn(
// //             text: widget.totalPrice.toStringAsFixed(2), width: 6),
// //       ]);

// //       // Add returned items if any
// //       if (widget.returnedItems.isNotEmpty) {
// //         bytes += generator.hr();
// //         bytes += generator.text('Returned Items',
// //             styles: PosStyles(bold: true));
// //         for (var item in widget.returnedItems) {
// //           bytes += generator.row([
// //             PosColumn(text : item['itemName'], width: 4),
// //             PosColumn(text: item['quantity'].toString(), width: 2),
// //             PosColumn(
// //                 text: item['totalReturns'].toStringAsFixed(2), width: 6),
// //           ]);
// //         }
// //         bytes += generator.hr();
// //         bytes += generator.row([
// //           PosColumn(text: 'Total Returns:', width: 6),
// //           PosColumn(
// //               text: widget.totalReturn.toStringAsFixed(2), width: 6),
// //         ]);
// //       }

// //       // Add free issues if any
// //       if (widget.freeIssue.isNotEmpty) {
// //         bytes += generator.hr();
// //         bytes += generator.text('Free Issues',
// //             styles: PosStyles(bold: true));
// //         for (var item in widget.freeIssue) {
// //           bytes += generator.row([
// //             PosColumn(text: item['itemName'], width: 8),
// //             PosColumn(text: item['quantity'].toString(), width: 4),
// //           ]);
// //         }
// //       }

// //       // Add payment details
// //       bytes += generator.hr();
// //       bytes += generator.text('Payment Details',
// //           styles: PosStyles(bold: true));
// //       bytes += generator.row([
// //         PosColumn(text: 'Cash:', width: 6),
// //         PosColumn(
// //             text: (widget.cash ?? 0.0).toStringAsFixed(2), width: 6),
// //       ]);
// //       bytes += generator.row([
// //         PosColumn(text: 'Cheque:', width: 6),
// //         PosColumn(
// //             text: (widget.cheque ?? 0.0).toStringAsFixed(2), width: 6),
// //       ]);
// //       bytes += generator.row([
// //         PosColumn(text: 'Balance:', width: 6),
// //         PosColumn(
// //             text: (widget.balance ?? 0.0).toStringAsFixed(2), width: 6),
// //       ]);

// //       // Add footer
// //       bytes += generator.hr();
// //       bytes += generator.text('Thank you for shopping with us.',
// //           styles: PosStyles(align: PosAlign.center));
// //       bytes += generator.text('Any Inquiry: 011 xxxxxxx',
// //           styles: PosStyles(align: PosAlign.center));
// //       bytes += generator.cut();

// //       // Print the receipt
// //       // await FlutterBluetoothPrinter.printBytes(_selectedDevice!.address, bytes);
      
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         SnackBar(content: Text('Print job sent successfully')),
// //       );
// //     } catch (e) {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         SnackBar(content: Text('Error printing: $e')),
// //       );
// //     }
// //     setState(() => _isLoading = false);
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       appBar: AppBar(
// //         title: Text('Select Printer'),
// //         // actions: [
// //         //   IconButton(
// //         //     icon: Icon(Icons.refresh),
// //         //     onPressed: _loadPrinters,
// //         //   ),
// //         // ],
// //       ),
// //       body: _isLoading
// //           ? Center(child: CircularProgressIndicator())
// //           : Column(
// //               children: [
// //                 Expanded(
// //                   child: ListView.builder(
// //                     itemCount: _devices.length,
// //                     itemBuilder: (context, index) {
// //                       final device = _devices[index];
// //                       return ListTile(
// //                         leading: Icon(Icons.print),
// //                         title: Text(device.name ?? 'Unknown Device'),
// //                         subtitle: Text(device.address),
// //                         selected: _selectedDevice?.address == device.address,
// //                         onTap: () {
// //                           setState(() => _selectedDevice = device);
// //                         },
// //                       );
// //                     },
// //                   ),
// //                 ),
// //                 Padding(
// //                   padding: const EdgeInsets.all(16.0),
// //                   child: ElevatedButton(
// //                     onPressed: _selectedDevice != null ? _printInvoice : null,
// //                     child: Text('Print Invoice'),
// //                     style: ElevatedButton.styleFrom(
// //                       minimumSize: Size(double.infinity, 50),
// //                     ),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //     );
// //   }
// // }



// import 'package:blue_thermal_printer/blue_thermal_printer.dart';
// import 'package:flutter/material.dart';


// class PrinterSelectionScreen extends StatefulWidget {
//   final String route;
//   final String name;
//   final String address;
//   final List<Map<String, dynamic>> addedItems;
//   final List<Map<String, dynamic>> returnedItems;
//   final List<Map<String, dynamic>> freeIssue;
//   final double totalPrice;
//   final double totalReturn;
//   final double? cash;
//   final double? cheque;
//   final double? balance;
//   final double total;

//   const PrinterSelectionScreen({
//     required this.route,
//     required this.name,
//     required this.address,
//     required this.addedItems,
//     required this.returnedItems,
//     required this.freeIssue,
//     required this.totalPrice,
//     required this.totalReturn,
//     required this.cash,
//     required this.cheque,
//     required this.balance,
//     required this.total,
//   });

//   @override
//   _PrinterSelectionScreenState createState() => _PrinterSelectionScreenState();
// }

// class _PrinterSelectionScreenState extends State<PrinterSelectionScreen> {
//   BlueThermalPrinter printer = BlueThermalPrinter.instance;
//   List<BluetoothDevice> devices = [];
//   BluetoothDevice? selectedDevice;

//     @override
//   void initState() {
//     super.initState();
//     _getDevices();
//   }

//   Future<void> _getDevices() async {
//     List<BluetoothDevice> devicesList = await printer.getBondedDevices();
//     setState(() {
//       devices = devicesList;
//     });
//   }

//   Future<void> _printInvoice() async {
//     if (selectedDevice != null) {
//       try {
//         await printer.connect(selectedDevice!);
//         bool? isConnected = await printer.isConnected;
//         if (isConnected == true) {
//           try {
//             // Set alignment for the entire print
//             await printer.printNewLine();
//             await printer.printCustom("THIRD EYE ERP", 2, 1);
//             await printer.printCustom("DISTRIBUTION", 2, 1);
//             await printer.printCustom("KOTTAWA", 1, 1);
//             await printer.printCustom("077xxxxxxx", 1, 1);
//             await printer.printNewLine();
            
//             // Print divider
//             await printer.printCustom("================================", 0, 1);

//             // Print customer info
//             await printer.printLeftRight("Route:", widget.route, 0);
//             await printer.printLeftRight("Customer:", widget.name, 0);
//             await printer.printLeftRight("Address:", widget.address, 0);
//             await printer.printCustom("================================", 0, 1);
            
//             // Print items header
//             await printer.printCustom("ITEMS", 1, 1);
//             await printer.printCustom("--------------------------------", 0, 1);
            
//             // Print added items
//             for (var item in widget.addedItems) {
//               await printer.printCustom("${item['itemName']}", 0, 0);
//               await printer.printLeftRight(
//                 "Qty: ${item['quantity']}", 
//                 "Rs.${item['totalPrice'].toStringAsFixed(2)}", 
//                 0
//               );
//             }

//             await printer.printCustom("--------------------------------", 0, 1);
//             await printer.printLeftRight(
//               "Total Price:", 
//               "Rs.${widget.totalPrice.toStringAsFixed(2)}", 
//               0
//             );
            
//             // Print returned items if any
//             if (widget.returnedItems.isNotEmpty) {
//               await printer.printNewLine();
//               await printer.printCustom("RETURNED ITEMS", 1, 1);
//               await printer.printCustom("--------------------------------", 0, 1);
              
//               for (var item in widget.returnedItems) {
//                 await printer.printCustom("${item['itemName']}", 0, 0);
//                 await printer.printLeftRight(
//                   "Qty: ${item['quantity']}", 
//                   "Rs.${item['totalReturns'].toStringAsFixed(2)}", 
//                   0
//                 );
//               }

//                await printer.printCustom("--------------------------------", 0, 1);
//               await printer.printLeftRight(
//                 "Total Returns:", 
//                 "Rs.${widget.totalReturn.toStringAsFixed(2)}", 
//                 0
//               );
//             }
            
//             // Print free items if any
//             if (widget.freeIssue.isNotEmpty) {
//               await printer.printNewLine();
//               await printer.printCustom("FREE ITEMS", 1, 1);
//               await printer.printCustom("--------------------------------", 0, 1);
              
//               for (var item in widget.freeIssue) {
//                 await printer.printCustom("${item['itemName']}", 0, 0);
//                 await printer.printLeftRight("Qty:", "${item['quantity']}", 0);
//               }
//               await printer.printCustom("--------------------------------", 0, 1);
//             }

//             // Print payment details
//             await printer.printNewLine();
//             await printer.printCustom("PAYMENT DETAILS", 1, 1);
//             await printer.printCustom("--------------------------------", 0, 1);
//             await printer.printLeftRight(
//               "Cash:", 
//               "Rs.${(widget.cash ?? 0.0).toStringAsFixed(2)}", 
//               0
//             );
//             await printer.printLeftRight(
//               "Cheque:", 
//               "Rs.${(widget.cheque ?? 0.0).toStringAsFixed(2)}", 
//               0
//             );
//             await printer.printLeftRight(
//               "Balance:", 
//               "Rs.${(widget.balance ?? 0.0).toStringAsFixed(2)}", 
//               0
//             );
            
//             // Print final total
//             await printer.printCustom("================================", 0, 1);
//             await printer.printLeftRight(
//               "TOTAL:", 
//               "Rs.${widget.total.toStringAsFixed(2)}", 
//               1
//             );

//              // Print footer
//             await printer.printNewLine();
//             await printer.printCustom("Thank you for shopping with us!", 0, 1);
//             await printer.printCustom("Any Inquiry: 011 214 4737", 0, 1);
//             await printer.printNewLine();
//             await printer.printNewLine();
            
//             // Cut paper if supported
//             await printer.paperCut();
            
//             ScaffoldMessenger.of(context).showSnackBar(
//               SnackBar(content: Text('Print completed successfully')),
//             );
            
//           } catch (e) {
//             print('Error during printing: $e');
//             ScaffoldMessenger.of(context).showSnackBar(
//               SnackBar(content: Text('Error during printing: $e')),
//             );
//           }
//         } else {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(content: Text('Failed to connect to printer')),
//           );
//         }
//         await printer.disconnect();
//         Navigator.pop(context);
//       } catch (e) {
//         print('Error connecting to printer: $e');
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Error connecting to printer: $e')),
//         );
//       }
//     } else {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Please select a printer')),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Select Printer'),
//       ),
//       body: Column(
//         children: [
//           Expanded(
//             child: ListView.builder(
//               itemCount: devices.length,
//               itemBuilder: (context, index) {
//                 return ListTile(
//                   title: Text(devices[index].name ?? 'Unknown'),
//                   subtitle: Text(devices[index].address ?? 'Unknown'),
//                   onTap: () {
//                     setState(() {
//                       selectedDevice = devices[index];
//                     });
//                   },
//                   selected: selectedDevice == devices[index],
//                 );
//               },
//             ),
//           ),
//           Padding(
//             padding: const EdgeInsets.all(16.0),
//             child: ElevatedButton(
//               onPressed: _printInvoice,
//               child: Text('Print Invoice'),
//               style: ElevatedButton.styleFrom(
//                 minimumSize: Size(double.infinity, 50),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// import 'dart:convert';
// import 'package:blue_thermal_printer/blue_thermal_printer.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart' show Uint8List, rootBundle;
// import 'package:flutter_secure_storage/flutter_secure_storage.dart';
// import 'package:http/http.dart' as http;
// import 'package:pdf/widgets.dart' as pw;

// class Invoice extends StatefulWidget {
//   final List<Map<String, dynamic>> addedItems;
//   final List<Map<String, dynamic>> returnedItems;
//   final List<Map<String, dynamic>> freeIssue;
//   final double? cash;
//   final double? cheque;
//   final double? balance;
//   final double totalPrice;
//   final double totalReturn;
//   final double totalDiscount;
//   final double total;
//   final String route;
//   final String name;
//   final String address;

//   Invoice({
//     required this.addedItems,
//     required this.returnedItems,
//     required this.freeIssue,
//     required this.cash,
//     required this.cheque,
//     required this.balance,
//     required this.totalPrice,
//     required this.totalReturn,
//     required this.totalDiscount,
//     required this.total,
//     required this.route,
//     required this.name,
//     required this.address,
//   });

//   @override
//   _InvoiceState createState() => _InvoiceState();
// }

// class _InvoiceState extends State<Invoice> {
//   BlueThermalPrinter printer = BlueThermalPrinter.instance;
//   List<BluetoothDevice> devices = [];
//   BluetoothDevice? selectedDevice;

//   String companyName = '';
//   String companyAddress = '';
//   String companyPhone = '';

//   @override
//   void initState() {
//     super.initState();
//     _getAvailablePrinters();
//     _fetchCompanyDetails(); // Fetch company details from API
//   }

//   Future<void> _fetchCompanyDetails() async {
//     final storage = const FlutterSecureStorage();
//     final token1 = await storage.read(key: 'token1');
//     final token2 = await storage.read(key: 'token2');

//     if (token1 == null || token2 == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Tokens not found')),
//       );
//       return;
//     }

//     try {
//       final response = await http.post(
//         Uri.parse('http://www.cloudaccountz.com/main_api/Api/invSerial'),
//         headers: {
//           'api-key': token2,
//           'Content-Type': 'application/json',
//         },
//         body: jsonEncode({
//           'tokenX': token1,
//           'invoiceData': {
//             // Add any necessary invoice data here if required
//           },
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
//         } else {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(content: Text('Failed to fetch company details.')),
//           );
//         }
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Failed to load company details: ${response.statusCode}')),
//         );
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Error fetching company details: $e')),
//       );
//     }
//   }

//   Future<void> _getAvailablePrinters() async {
//     List<BluetoothDevice> devices = await printer.getBondedDevices();
//     setState(() {
//       this.devices = devices;
//     });
//   }

//   Future<void> _printInvoice() async {
//     if (selectedDevice != null) {
//       try {
//         await printer.connect(selectedDevice!);
        
//         // Test printing a simple line first
//         await printer.printCustom('', 1, 1);
        
//         // Get the invoice text
//         String invoiceText = _generateInvoiceText();
        
//         // Split the text into lines and print each line
//         List<String> lines = invoiceText.split('\n');
//         for (String line in lines) {
//           await printer.printCustom(line, 1, 1);
//         }
        
//         // Add some space at the end
//         await printer.printNewLine();
//         await printer.printNewLine();
        
//         await printer.disconnect();
        
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Printed successfully!')),
//         );
//       } catch (e) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Error printing: $e')),
//         );
//       }
//     } else {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Please select a printer first.')),
//       );
//     }
//   }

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

//   // ... (rest of your PDF generation and UI code remains unchanged)

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Invoice'),
//         actions: [
//           IconButton(
//             icon: Icon(Icons.print),
//             onPressed: () {
//               _showPrinterSelectionDialog();
//             },
//           ),
//         ],
//       ),
//       body: SingleChildScrollView(
//         child: Padding(
//           padding: const EdgeInsets.all(20.0),
//           child: Container(
//             decoration: BoxDecoration(
//               border: Border.all(color: Colors.black, width: 2.0),
//             ),
//             child: Padding(
//               padding: const EdgeInsets.all(14.0),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   // Header
//                   Center(
//                     child: Column(
//                       children: [
//                         Text(companyName, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
//                         SizedBox(height: 8),
//                         Text(companyAddress),
//                         SizedBox(height: 8),
//                         Text(companyPhone),
//                         SizedBox(height: 8),
//                       ],
//                     ),
//                   ),
//                   Divider(),
//                   // Invoice Info
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text('Cashier: '),
//                           Text('Invoice No: ${widget.route}'),
//                           Text('Customer Name: ${widget.name}'),
//                           Text('Address: ${widget.address}'),
//                         ],
//                       ),
//                     ],
//                   ),
//                   SizedBox(height: 16),
//                   Divider(),
//                   // Add item
//                   Text('Item'),
//                   SizedBox(height: 5),
//                   // Items List
//                   widget.addedItems.isNotEmpty
//                       ? Column(
//                           crossAxisAlignment: CrossAxisAlignment.stretch,
//                           children: [
//                             buildTableHeader(['Item Name', 'Qty', 'Rate', 'Total']),
//                             SizedBox(height: 8),
//                             ...widget.addedItems.asMap().entries.map((entry) {
//                               Map<String, dynamic> item = entry.value;
//                               return buildTableRowAdd(
//                                 item['itemName'],
//                                 item['quantity'].toString(),
//                                 item['itemRate'].toStringAsFixed(2),
//                                 item['totalPrice'].toStringAsFixed(2),
//                               );
//                             }).toList(),
//                             Divider(),
//                             // Display total price
//                             Padding(
//                               padding: const EdgeInsets.only(top: 1.0),
//                               child: Row(
//                                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                 children: [
//                                   const Text('Total Item Price:', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
//                                   Text('\ ${widget.totalPrice.toStringAsFixed(2)}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
//                                 ],
//                               ),
//                             ),
//                           ],
//                         )
//                       : const Center(child: Text('No items')),
//                   Divider(),
//                   // Return item
//                   Text('Return Items'),
//                   SizedBox(height: 5),
//                   widget.returnedItems.isNotEmpty
//                       ? Column(
//                           crossAxisAlignment: CrossAxisAlignment.stretch,
//                           children: [
//                             buildTableHeader(['Item Name', 'Quantity', 'Total Returns']),
//                             SizedBox(height: 8),
//                             ...widget.returnedItems.asMap().entries.map((entry) {
//                               Map<String, dynamic> item = entry.value;
//                               return buildTableRowReturn(
//                                 item['itemName'] ?? 'Unknown',
//                                 item['quantity'].toString(),
//                                 item['totalReturns'].toStringAsFixed(2),
//                               );
//                             }).toList(),
//                             Divider(),
//                             // Display total return price
//                             Padding(
//                               padding: const EdgeInsets.only(top: 1.0),
//                               child: Row(
//                                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                 children: [
//                                   const Text('Total Return Price:', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
//                                   Text('\ -${widget.totalReturn.toStringAsFixed(2)}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
//                                 ],
//                               ),
//                             ),
//                           ],
//                         )
//                       : const Center(child: Text('No return items')),
//                   // Free Issues
//                   Divider(),
//                   Text('Free Issue'),
//                   SizedBox(height: 5),
//                   widget.freeIssue.isNotEmpty
//                       ? Column(
//                           crossAxisAlignment: CrossAxisAlignment.stretch,
//                           children: [
//                             buildTableHeader(['Item Name', 'Quantity']),
//                             ...widget.freeIssue.asMap().entries.map((entry) {
//                               Map<String, dynamic> item = entry.value;
//                               return buildTableRowFree(
//                                 item['itemName'] ?? 'Unknown',
//                                 item['quantity'].toString(),
//                               );
//                             }).toList(),
//                           ],
//                         )
//                       : const Center(child: Text('No free issues')),
//                   Divider(),
//                   // Display total price
//                   Padding(
//                     padding: const EdgeInsets.only(top: 1.0),
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         const Text('Total Amount:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//                         Text('\ ${widget.total.toStringAsFixed(2)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//                       ],
//                     ),
//                   ),
//                   Divider(),
//                   // Payment
//                   Text('Payment'),
//                   SizedBox(height: 5),
//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.stretch,
//                     children: [
//                       buildSummaryRow('Cash:', widget.cash ?? 0.0),
//                       buildSummaryRow('Cheque:', widget.cheque ?? 0.0),
//                       Divider(),
//                       buildSummaryRow('Balance:', widget.balance ?? 0.0),
//                     ],
//                   ),
//                   Divider(),
//                   // Footer
//                   const Center(
//                     child: Column(
//                       children: [
//                         Text('Thank you for shopping with us.'),
//                         Text('Any Inquiry: 011 214 4737'),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   // ... (rest of your helper methods remain unchanged)
// }