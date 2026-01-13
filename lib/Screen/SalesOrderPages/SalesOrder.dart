import 'dart:convert';

import 'package:blue_thermal_printer/blue_thermal_printer.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show ByteData, Uint8List, rootBundle;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart';
import 'package:intl/intl.dart';
import 'package:pdf/widgets.dart' as pw;

class SalesOrder extends StatefulWidget {
  final List<Map<String, dynamic>> addedItems;
  final List<Map<String, dynamic>> returnedItems;
  final List<Map<String, dynamic>> freeIssue;
  final double? cash;
  final double? cheque;
  final double? balance;
  final double totalPrice;
  final double totalReturn;
  final double totalDiscount;
  final double total;
  final String route;
  final String name;
  final String address;
  final String chequeNo;
  final String chequeDate;
  final String chequeBank;
  final String chequeBranch;

  const SalesOrder({
    super.key,
    required this.addedItems,
    required this.returnedItems,
    required this.freeIssue,
    required this.cash,
    required this.cheque,
    required this.balance,
    required this.totalPrice,
    required this.totalReturn,
    required this.totalDiscount,
    required this.total,
    required this.route,
    required this.name,
    required this.address,
    required this.chequeNo,
    required this.chequeDate,
    required this.chequeBank,
    required this.chequeBranch,
    required String location,
  });

  @override
  _SalesOrderState createState() => _SalesOrderState();
}

class _SalesOrderState extends State<SalesOrder> {
  BlueThermalPrinter printer = BlueThermalPrinter.instance;
  List<BluetoothDevice> devices = [];
  BluetoothDevice? selectedDevice;

  String companyName = '';
  String companyAddress = '';
  String companyPhone = '';
  String companyEmail = '';
  String companyFax = '';

  final String formattedDateTime = DateFormat(
    'yyyy-MM-dd HH:mm:ss',
  ).format(DateTime.now());

  @override
  void initState() {
    super.initState();
    _getAvailablePrinters();
    _fetchCompanyDetails(); // Fetch company details from API
  }

  Future<void> _fetchCompanyDetails() async {
    const storage = FlutterSecureStorage();
    final token1 = await storage.read(key: 'token1');
    final token2 = await storage.read(key: 'token2');

    if (token1 == null || token2 == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Tokens not found')));
      return;
    }

    try {
      final response = await http.post(
        Uri.parse('http://208.117.85.251/main_api/Api/invSerial2'),
        headers: {'api-key': token2, 'Content-Type': 'application/json'},
        body: jsonEncode({'tokenX': token1, 'invoiceData': {}}),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['result'] == 'success' && data['invSerial'].isNotEmpty) {
          setState(() {
            companyName = data['invSerial'][0]['companyName'];
            companyAddress = data['invSerial'][0]['address'];
            companyPhone = data['invSerial'][0]['phone'];
            companyEmail = data['invSerial'][0]['email'];
            companyFax = data['invSerial'][0]['fax'];
          });
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to fetch company details.')),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Failed to load company details: ${response.statusCode}',
            ),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error fetching company details: $e')),
      );
    }
  }

  Future<void> _getAvailablePrinters() async {
    List<BluetoothDevice> devices = await printer.getBondedDevices();
    setState(() {
      this.devices = devices;
    });
  }

  Future<Uint8List> _resizeImage(Uint8List imageBytes, int width) async {
    final image = decodeImage(imageBytes);
    if (image == null) {
      throw Exception('Failed to decode image');
    }

    final resizedImage = copyResize(image, width: width);
    return Uint8List.fromList(encodeJpg(resizedImage));
  }

  Future<void> _printInvoice() async {
    if (selectedDevice != null) {
      try {
        // Check if the printer is already connected
        bool isConnected =
            await printer.isConnected ?? false; // Handle nullable boolean
        if (!isConnected) {
          // Connect to the printer if not already connected
          await printer.connect(selectedDevice!);
        }

        // Load the image from assets
        final ByteData imageData = await rootBundle.load('assets/Panda.jpg');
        final Uint8List imageBytes = imageData.buffer.asUint8List();

        // Resize the image to fit the printer width (e.g., 384 pixels for 58mm paper)
        final resizedImageBytes = await _resizeImage(imageBytes, 384);

        // Print the logo
        // await printer.printImageBytes(resizedImageBytes); // Print the resized image

        // Get the invoice text
        String invoiceText = await _generateInvoiceText();

        // Split the text into lines and print each line
        List<String> lines = invoiceText.split('\n');
        for (String line in lines) {
          await printer.printCustom(line, 1, 1);
        }

        // Add some space at the end
        await printer.printNewLine();
        await printer.printNewLine();

        // Disconnect the printer after printing
        await printer.disconnect();

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Printed successfully!')));
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Error printing:')));
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a printer first.')),
      );
    }
  }

  //..............................print

  Future<String> _generateInvoiceText() async {
    StringBuffer sb = StringBuffer();

    sb.writeln(companyName);
    sb.writeln(companyAddress);
    sb.writeln(companyPhone);
    sb.writeln(companyEmail);
    sb.writeln('------------------------');

    // Customer Info
    sb.writeln('Sales No: ${widget.route}');
    sb.writeln('Customer: ${widget.name}');
    sb.writeln('Address: ${widget.address}');
    sb.writeln('------------------------');
    sb.writeln('Date/Time: $formattedDateTime');
    sb.writeln('------------------------');

    // Added Items
    sb.writeln('.....ADDED ITEMS.....');
    sb.writeln(
      '${_formatText('Name', 18)}${_formatText('Rate', 8)}${_formatText('Qty', 8)}${_formatText('Price', 8)}',
    );
    for (var item in widget.addedItems) {
      sb.writeln(_formatText(item['itemName'], 40));
      sb.writeln(
        '${_formatText('', 20)}${_formatText(item['itemRate'].toStringAsFixed(2), 8)}${_formatText(item['quantity'].toString(), 8)}${_formatText(item['totalPrice'].toStringAsFixed(2), 8)}',
      );
    }
    sb.writeln('------------------------');
    sb.writeln('Total Item Price: \t\t${widget.totalPrice.toStringAsFixed(2)}');
    sb.writeln('------------------------');

    // Returned Items
    if (widget.returnedItems.isNotEmpty) {
      sb.writeln('.....RETURNED ITEMS.....');
      sb.writeln(
        '${_formatText('Name', 18)}\t${_formatText('Qty', 8)}\t${_formatText('Price', 8)}',
      );
      for (var item in widget.returnedItems) {
        sb.writeln(_formatText(item['itemName'], 40));
        sb.writeln(
          '${_formatText('', 20)}\t${_formatText(item['quantity'].toString(), 8)}${_formatText(item['totalReturns'].toStringAsFixed(2), 8)}',
        );
      }
      sb.writeln('------------------------');
      sb.writeln(
        'Total Returns: \t\t-${widget.totalReturn.toStringAsFixed(2)}',
      );
      sb.writeln('------------------------');
    }

    // Free Issues
    if (widget.freeIssue.isNotEmpty) {
      sb.writeln('.....FREE ITEMS.....');
      sb.writeln('\t\t\tQty');
      for (var item in widget.freeIssue) {
        sb.writeln('${item['itemName']}\t${item['quantity']}');
      }
      sb.writeln('------------------------');
    }

    // Payment Details
    if (widget.cash! > 0 || widget.cheque! > 0) {
      sb.writeln('.....PAYMENT DETAILS.....');
      sb.writeln('Total Amount:\t\t${widget.total.toStringAsFixed(2)}');
      sb.writeln('Cash:\t\t\t${(widget.cash ?? 0.0).toStringAsFixed(2)}');
      sb.writeln('Cheque:\t\t\t${(widget.cheque ?? 0.0).toStringAsFixed(2)}');
      sb.writeln('------------------------');

      // Conditionally display cheque details if cheque amount is greater than 0.0
      if (widget.cheque != null && widget.cheque! > 0.0) {
        sb.writeln('Cheque No:\t\t\t${widget.chequeNo ?? ''}');
        sb.writeln('Cheque Date:\t\t\t${widget.chequeDate ?? ''}');
        sb.writeln('Bank:\t\t\t${widget.chequeBank ?? ''}');
        sb.writeln('Branch:\t\t\t${widget.chequeBranch ?? ''}');
      }
      sb.writeln('------------------------');

      sb.writeln('Balance:\t\t${(widget.balance ?? 0.0).toStringAsFixed(2)}');
      sb.writeln('------------------------');
    }

    // Footer
    sb.writeln('Thank you for shopping with us');
    sb.writeln(companyFax);
    // sb.writeln('Any Inquiry: 076 9465122');

    return sb.toString();
  }

  //   String _generateInvoiceText() {
  //   StringBuffer sb = StringBuffer();

  //   // Header
  //   sb.writeln('Panda Consumer Products (Pvt) Ltd');
  //   sb.writeln('No 114, Imbulowita, Thunthota, Kegalle');
  //   sb.writeln('076 9465122');
  //   sb.writeln('------------------------');

  //   // Customer Info
  //   sb.writeln('Invoice No: ${widget.route}');
  //   sb.writeln('Customer: ${widget.name}');
  //   sb.writeln('Address: ${widget.address}');
  //   sb.writeln('------------------------');

  //   // Added Items
  //   sb.writeln('ADDED ITEMS:');
  //   sb.writeln('Name\tRate\tQty\t\tPrice');
  //   for (var item in widget.addedItems) {
  //     sb.writeln('${item['itemName']}');
  //     sb.writeln('\t${item['quantity']}\t${item['itemRate'].toStringAsFixed(2)}\t\t${item['totalPrice'].toStringAsFixed(2)}');
  //   }
  //   sb.writeln('------------------------');
  //   sb.writeln('Total Item Price: \t\t\t${widget.totalPrice.toStringAsFixed(2)}');
  //   sb.writeln('------------------------');

  //   // Returned Items
  //   if (widget.returnedItems.isNotEmpty) {
  //     sb.writeln('RETURNED ITEMS:');
  //     sb.writeln('Name\t\tQty\t\tTotal');
  //     for (var item in widget.returnedItems) {
  //       sb.writeln('${item['itemName']}');
  //       sb.writeln('${item['quantity']}\t\t${item['totalReturns'].toStringAsFixed(2)}');
  //     }
  //     sb.writeln('------------------------');
  //     sb.writeln('Total Returns: \t\t\t-${widget.totalReturn.toStringAsFixed(2)}');
  //     sb.writeln('------------------------');
  //   }

  //   // Free Issues
  //   if (widget.freeIssue.isNotEmpty) {
  //     sb.writeln('FREE ITEMS:');
  //     sb.writeln('\t\t\t\tQty');
  //     for (var item in widget.freeIssue) {
  //       sb.writeln('${item['itemName']}\t${item['quantity']}');
  //     }

  //   }//     sb.writeln('------------------------');

  //   // Payment Details
  //   sb.writeln('PAYMENT DETAILS:');
  //   sb.writeln('Total Amount:\t\t${widget.total.toStringAsFixed(2)}');
  //   sb.writeln('Cash:\t\t\t${(widget.cash ?? 0.0).toStringAsFixed(2)}');
  //   sb.writeln('Cheque:\t\t\t${(widget.cheque ?? 0.0).toStringAsFixed(2)}');
  //   sb.writeln('Balance:\t\t${(widget.balance ?? 0.0).toStringAsFixed(2)}');
  //   sb.writeln('------------------------');

  //   // Footer
  //   sb.writeln('Thank you for shopping with us');
  //   sb.writeln('Any Inquiry: 076 9465122');

  //   return sb.toString();
  // }

  //..............................pdf

  // Function to generate the PDF
  Future<Uint8List> _downloadInvoice() async {
    final bytes = (await rootBundle.load(
      'assets/Logo.png',
    )).buffer.asUint8List();
    final pdf = pw.Document();

    // Add content to the PDF
    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Center(
                child: pw.Text(
                  companyName,
                  style: pw.TextStyle(
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 8),
              pw.Center(child: pw.Text(companyAddress)),
              pw.SizedBox(height: 8),
              pw.Center(child: pw.Text(companyPhone)),
              pw.SizedBox(height: 8),
              pw.Center(
                child: pw.Image(pw.MemoryImage(bytes), width: 60, height: 60),
              ),
              pw.Divider(),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('Cashier: '),
                      pw.Text('Sales No: ${widget.route}'),
                      pw.Text('Customer Name: ${widget.name}'),
                      pw.Text('Address: ${widget.address}'),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 16),
              // Added Items Table
              pw.Text('Added Items'),
              pw.SizedBox(height: 10),
              _buildPdfAddTable(widget.addedItems, [
                'Item Name',
                'Qty',
                'Dis',
                'Total',
              ]),
              pw.Divider(),
              // Total Price
              _buildPdfSummaryRow('Total Item Price:', widget.totalPrice),
              pw.Divider(),

              // Return Items Table
              pw.Text('Returned Items'),
              pw.SizedBox(height: 10),
              _buildPdfReturnTable(widget.returnedItems, [
                'Item Name',
                'Qty',
                'Total Returns',
              ]),
              pw.Divider(),
              //Total Return
              _buildPdfSummaryRow('Total Return Price:', -widget.totalReturn),
              pw.Divider(),

              // Free Issue Table
              pw.Text('Free Issue'),
              pw.SizedBox(height: 10),
              _buildPdfFreeTable(widget.freeIssue, ['Item Name', 'Quantity']),
              pw.Divider(),

              //Final Total
              _buildPdfSummaryRow('Total Amount:', widget.total),
              pw.Divider(),

              // Payment Info
              pw.Text(
                'Payment',
                // style: pw.TextStyle(fontWeight: pw.FontWeight.bold)
              ),
              pw.SizedBox(height: 10),
              _buildPdfSummaryRow('Cash:', widget.cash ?? 0.0),
              _buildPdfSummaryRow('Cheque:', widget.cheque ?? 0.0),

              _buildPdfSummaryRow('Cheque No:', widget.cheque ?? 0.0),
              _buildPdfSummaryRow('Cheque Date:', widget.cheque ?? 0.0),
              _buildPdfSummaryRow('Bank Name:', widget.cheque ?? 0.0),
              _buildPdfSummaryRow('Branch Name:', widget.cheque ?? 0.0),
              pw.Divider(),
              _buildPdfSummaryRow('Balance:', widget.balance ?? 0.0),
              pw.Divider(),
              pw.Center(
                child: pw.Text(
                  'Thank you for shopping with us. Any Inquiry: 076 9465122',
                ),
              ),
            ],
          );
        },
      ),
    );

    // Trigger PDF download or sharing
    return await pdf.save(); // Return the PDF bytes instead of sharing
  }

  // Function to build the PDF table for add item
  pw.Widget _buildPdfAddTable(
    List<Map<String, dynamic>> items,
    List<String> headers,
  ) {
    return pw.Column(
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: headers
              .map(
                (header) => pw.Expanded(
                  child: pw.Text(
                    header,
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  ),
                ),
              )
              .toList(),
        ),
        pw.SizedBox(height: 8),
        ...items.map((item) {
          return pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Expanded(child: pw.Text(item['itemName'] ?? 'Unknown')),
              pw.Expanded(child: pw.Text(item['quantity'].toString())),
              if (item.containsKey('totalDiscount'))
                pw.Expanded(child: pw.Text(item['totalDiscount'].toString())),
              pw.Expanded(
                child: pw.Text(item['totalPrice']?.toStringAsFixed(2) ?? ''),
              ),
            ],
          );
        }),
      ],
    );
  }

  // Function to build the PDF table for return item
  pw.Widget _buildPdfReturnTable(
    List<Map<String, dynamic>> items,
    List<String> headers,
  ) {
    return pw.Column(
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: headers
              .map(
                (header) => pw.Expanded(
                  child: pw.Text(
                    header,
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  ),
                ),
              )
              .toList(),
        ),
        pw.SizedBox(height: 8),
        ...items.map((item) {
          return pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Expanded(child: pw.Text(item['itemName'] ?? 'Unknown')),
              pw.Expanded(child: pw.Text(item['quantity'].toString())),
              pw.Expanded(
                child: pw.Text(item['totalReturns'].toStringAsFixed(2) ?? ''),
              ),
            ],
          );
        }),
      ],
    );
  }

  // Function to build the PDF table for free issue item
  pw.Widget _buildPdfFreeTable(
    List<Map<String, dynamic>> items,
    List<String> headers,
  ) {
    return pw.Column(
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: headers
              .map(
                (header) => pw.Expanded(
                  child: pw.Text(
                    header,
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  ),
                ),
              )
              .toList(),
        ),
        pw.SizedBox(height: 8),
        ...items.map((item) {
          return pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Expanded(child: pw.Text(item['itemName'] ?? 'Unknown')),
              pw.Expanded(child: pw.Text(item['quantity'].toString())),
            ],
          );
        }),
      ],
    );
  }

  // Function to build PDF summary rows
  pw.Widget _buildPdfSummaryRow(String label, double value) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(label, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
        pw.Text(value.toStringAsFixed(2)),
      ],
    );
  }

  //........................show invoice

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // Navigate to home when back button is pressed
        Navigator.popUntil(context, (route) => route.isFirst);
        return false; // Prevent default back behavior
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Sales Order'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              // Navigate to home screen when back button is pressed
              Navigator.popUntil(context, (route) => route.isFirst);
            },
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.print),
              onPressed: _showPrinterSelectionDialog,
            ),
          ],
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(
                  color: Colors.black,
                  width: 2.0,
                ), // Black border added
              ),
              child: Padding(
                padding: const EdgeInsets.all(14.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Logo
                    // Center(
                    //   child: flutter.Image.asset('assets/Panda.jpg', height: 100) // Use flutter.Image
                    // ),
                    const SizedBox(height: 10),

                    // Header
                    Center(
                      child: Column(
                        children: [
                          Text(
                            companyName,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(companyAddress),
                          const SizedBox(height: 0.5),
                          Text(companyPhone),
                          const SizedBox(height: 1),
                          Text(companyEmail),
                          const SizedBox(height: 4),
                        ],
                      ),
                    ),
                    const Divider(),

                    // Invoice Info
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Sales No: ${widget.route}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Customer Name: ${widget.name}',
                            textAlign: TextAlign.center,
                          ),
                          if (widget.address.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              'Address: ${widget.address}',
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                          const SizedBox(height: 4),
                          Text(
                            'Date/Time: $formattedDateTime',
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 8),
                    const Divider(),

                    // Added Items Section - Only show if there are added items
                    if (widget.addedItems.isNotEmpty) ...[
                      const Text(
                        'Items',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          buildTableHeader(['Qty', 'Rate', 'Total']),
                          const SizedBox(height: 8),
                          ...widget.addedItems.map((item) {
                            return buildTableRowAdd(
                              item['itemName'],
                              item['quantity'].toString(),
                              item['itemRate'].toStringAsFixed(2),
                              item['totalPrice'].toStringAsFixed(2),
                            );
                          }),
                          const Divider(),
                          // Display total price
                          Padding(
                            padding: const EdgeInsets.only(top: 1.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Total Item Price:',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  ' ${widget.totalPrice.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Divider(),
                        ],
                      ),
                    ],

                    // Return Items Section - Only show if there are returned items
                    if (widget.returnedItems.isNotEmpty) ...[
                      const Text(
                        'Return Items',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          buildTableHeader(['', 'Qty', 'Total Returns']),
                          const SizedBox(height: 8),
                          ...widget.returnedItems.map((item) {
                            return buildTableRowReturn(
                              item['itemName'] ?? 'Unknown',
                              item['quantity'].toString(),
                              item['totalReturns'].toStringAsFixed(2),
                            );
                          }),
                          const Divider(),
                          // Display total return price
                          Padding(
                            padding: const EdgeInsets.only(top: 1.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Total Return Price:',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  ' -${widget.totalReturn.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Divider(),
                        ],
                      ),
                    ],

                    // Free Issues Section - Only show if there are free issues
                    if (widget.freeIssue.isNotEmpty) ...[
                      const Text(
                        'Free Issue',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          buildTableHeader(['', '', '', '', 'Quantity']),
                          ...widget.freeIssue.map((item) {
                            return buildTableRowFree(
                              item['itemName'] ?? 'Unknown',
                              item['quantity'].toString(),
                            );
                          }),
                          const Divider(),
                        ],
                      ),
                    ],

                    // Display total amount
                    Padding(
                      padding: const EdgeInsets.only(top: 1.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total Amount:',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            ' ${widget.total.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(),

                    // Payment Section - Only show if there are payments
                    if (widget.cash! > 0 || widget.cheque! > 0) ...[
                      const Divider(),
                      const Text(
                        'Payment',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (widget.cash! > 0)
                            buildSummaryRow('Cash:', widget.cash),
                          if (widget.cheque! > 0)
                            buildSummaryRow('Cheque:', widget.cheque),
                          if (widget.cheque! > 0) ...[
                            const Divider(),
                            if (widget.chequeNo.isNotEmpty)
                              buildSummaryRow('Cheque No:', widget.chequeNo),
                            if (widget.chequeDate.isNotEmpty)
                              buildSummaryRow(
                                'Cheque Date:',
                                widget.chequeDate,
                              ),
                            if (widget.chequeBank.isNotEmpty)
                              buildSummaryRow('Bank Name:', widget.chequeBank),
                            if (widget.chequeBranch.isNotEmpty)
                              buildSummaryRow(
                                'Branch Name:',
                                widget.chequeBranch,
                              ),
                          ],
                          const Divider(),
                          if (widget.balance! > 0)
                            buildSummaryRow('Balance:', widget.balance),
                        ],
                      ),
                    ],

                    const Divider(),
                    // Footer
                    const Center(
                      child: Column(
                        children: [Text('Thank you for shopping with us.')],
                      ),
                    ),
                    Center(
                      child: Column(
                        children: [Text(companyFax), const SizedBox(height: 4)],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildItemRow(
    String item,
    String bulk,
    String qty,
    String retailPrice,
    String price,
    String total,
  ) {
    return Row(
      children: [
        Expanded(child: Text(item)),
        Expanded(child: Text(bulk)),
        Expanded(child: Text(qty)),
        Expanded(child: Text(retailPrice)),
        Expanded(child: Text(price)),
        Expanded(child: Text(total)),
      ],
    );
  }

  Widget _buildTotalRow(String label, String amount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(amount, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget buildTableHeader(List<String> columns) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: columns
          .map(
            (col) => Expanded(
              child: Text(
                col,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  // Build row for added items
  Widget buildTableRowAdd(
    String itemName,
    String quantity,
    String discount,
    String total,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start, // Align text to the left
      children: [
        // First Row: Item Name
        Text(itemName),
        const SizedBox(height: 4), // Small gap between lines
        // Second Row: Quantity, Discount, Total
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(''),
            Text(quantity),
            Text(discount),
            Text(total),
          ],
        ),
      ],
    );
  }

  // Build row for returned items
  Widget buildTableRowReturn(String itemName, String quantity, String total) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start, // Align text to the left
      children: [
        // First Row: Item Name
        Text(itemName),
        const SizedBox(height: 4), // Small gap between lines
        // Second Row: Quantity, Discount, Total
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(''),
            const Text(''),
            Text(quantity),
            Text(total),
          ],
        ),
      ],
    );
  }

  // Build row for free issue items
  Widget buildTableRowFree(String itemName, String quantity) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start, // Align text to the left
      children: [
        // First Row: Item Name
        Text(itemName),
        const SizedBox(height: 4), // Small gap between lines
        // Second Row: Quantity, Discount, Total
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [const Text(''), const Text(''), Text(quantity)],
        ),
      ],
    );
  }
  // Widget buildTableRowFree(String itemName, String quantity) {
  //   return Row(
  //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //     children: [
  //       Expanded(child: Text(itemName, textAlign: TextAlign.center)),
  //       Expanded(child: Text(quantity, textAlign: TextAlign.center)),
  //     ],
  //   );
  // }

  // Helper method to display summary rows
  Widget buildSummaryRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value.toString()), // Convert value to string
        ],
      ),
    );
  }

  // Function to calculate total price
  double calculateItemTotal() {
    double total = 0;
    for (var item in widget.addedItems) {
      double totalPrice = item['totalPrice'] ?? 0;
      total += (totalPrice);
    }
    return total;
  }

  // Function to calculate total return
  double calculateReturnTotal() {
    double total = 0;
    for (var item in widget.returnedItems) {
      double totalReturn = item['totalReturns'] ?? 0;
      total += (totalReturn);
    }
    return total;
  }

  double calculateTotal() {
    double totalPrice = 0;
    double totalReturn = 0;

    // Calculate total price from added items
    for (var item in widget.addedItems) {
      double itemTotalPrice = item['totalPrice'] ?? 0;
      totalPrice += itemTotalPrice;
    }

    // Calculate total returns from returned items
    for (var item in widget.returnedItems) {
      double itemTotalReturn = item['totalReturns'] ?? 0;
      totalReturn += itemTotalReturn;
    }

    // Full total = totalPrice - totalReturn
    double fullTotal = totalPrice - totalReturn;

    return fullTotal;
  }

  void _showPrinterSelectionDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: AlertDialog(
            title: const Text('Select Bluetooth Printer'),
            content: Padding(
              padding: const EdgeInsets.all(4.0),
              child: SizedBox(
                width: double.maxFinite,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Expanded(
                      child: ListView.builder(
                        itemCount: devices.length,
                        itemBuilder: (context, index) {
                          final device = devices[index];
                          return ListTile(
                            title: Text(device.name ?? "Unknown"),
                            tileColor: selectedDevice == device
                                ? Colors.blue[100]
                                : null,
                            onTap: () {
                              setState(() {
                                selectedDevice =
                                    device; // Set the selected device
                              });
                              Navigator.pop(
                                context,
                              ); // Close the dialog after selection
                              _showPrinterSelectionDialog(); // Reopen the dialog to show the highlight
                            },
                          );
                        },
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context); // Close the dialog
                        _printInvoice(); // Call the print method
                      },
                      child: const Text('Print Invoice'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// Helper method to format text with fixed width
String _formatText(String text, int width) {
  if (text.length > width) {
    return text.substring(0, width); // Truncate if longer than width
  } else {
    return text.padRight(width); // Pad with spaces to align left
  }
}




// import 'dart:convert';

// import 'package:blue_thermal_printer/blue_thermal_printer.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart' show ByteData, Uint8List, rootBundle;
// import 'package:flutter_secure_storage/flutter_secure_storage.dart';
// import 'package:http/http.dart' as http;
// import 'package:image/image.dart';
// import 'package:pdf/widgets.dart' as pw;


// class SalesOrder extends StatefulWidget {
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
//   final String chequeNo;
//   final String chequeDate;
//   final String chequeBank;
//   final String chequeBranch;

//   SalesOrder({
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
//     required this.chequeNo,
//     required this.chequeDate,
//     required this.chequeBank,
//     required this.chequeBranch, required String location,
//   });

//   @override
//   _SalesOrderState createState() => _SalesOrderState();
// }



// class _SalesOrderState extends State<SalesOrder> {
//   BlueThermalPrinter printer = BlueThermalPrinter.instance;
//   List<BluetoothDevice> devices = [];
//   BluetoothDevice? selectedDevice;

//   String companyName = '';
//   String companyAddress = '';
//   String companyPhone = '';
//   String companyEmail = '';
//   String companyFax = '';


  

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
//             companyEmail = data['invSerial'][0]['email'];
//             companyFax = data['invSerial'][0]['fax'];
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


// Future<Uint8List> _resizeImage(Uint8List imageBytes, int width) async {
//   final image = decodeImage(imageBytes);
//   if (image == null) {
//     throw Exception('Failed to decode image');
//   }

//   final resizedImage = copyResize(image, width: width);
//   return Uint8List.fromList(encodeJpg(resizedImage));
// }

// Future<void> _printInvoice() async {
//   if (selectedDevice != null) {
//     try {
//       // Check if the printer is already connected
//       bool isConnected = await printer.isConnected ?? false; // Handle nullable boolean
//       if (!isConnected) {
//         // Connect to the printer if not already connected
//         await printer.connect(selectedDevice!);
//       }

//       // Load the image from assets
//       final ByteData imageData = await rootBundle.load('assets/Panda.jpg');
//       final Uint8List imageBytes = imageData.buffer.asUint8List();

//       // Resize the image to fit the printer width (e.g., 384 pixels for 58mm paper)
//       final resizedImageBytes = await _resizeImage(imageBytes, 384);

//       // Print the logo
//       // await printer.printImageBytes(resizedImageBytes); // Print the resized image

//       // Get the invoice text
//       String invoiceText = await _generateInvoiceText();

//       // Split the text into lines and print each line
//       List<String> lines = invoiceText.split('\n');
//       for (String line in lines) {
//         await printer.printCustom(line, 1, 1);
//       }

//       // Add some space at the end
//       await printer.printNewLine();
//       await printer.printNewLine();

//       // Disconnect the printer after printing
//       await printer.disconnect();

//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Printed successfully!')),
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Error printing:')),
//       );
//     }
//   } else {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(content: Text('Please select a printer first.')),
//     );
//   }
// }



// //..............................print




// Future<String> _generateInvoiceText() async {
//   StringBuffer sb = StringBuffer();
  
//   sb.writeln('$companyName');
//   sb.writeln('$companyAddress');
//   sb.writeln('$companyPhone');
//   sb.writeln('$companyEmail');
//   sb.writeln('------------------------');

//   // Customer Info
//   sb.writeln('Sales No: ${widget.route}');
//   sb.writeln('Customer: ${widget.name}');
//   sb.writeln('Address: ${widget.address}');
//   sb.writeln('------------------------');


//   // Added Items
//   sb.writeln('.....ADDED ITEMS.....');
//   sb.writeln('${_formatText('Name', 18)}${_formatText('Rate', 8)}${_formatText('Qty', 8)}${_formatText('Price', 8)}');
//   for (var item in widget.addedItems) {
//     sb.writeln('${_formatText(item['itemName'], 40)}');
//     sb.writeln('${_formatText('', 20)}${_formatText(item['itemRate'].toStringAsFixed(2), 8)}${_formatText(item['quantity'].toString(), 8)}${_formatText(item['totalPrice'].toStringAsFixed(2), 8)}');
//   }
//   sb.writeln('------------------------');
//   sb.writeln('Total Item Price: \t\t${widget.totalPrice.toStringAsFixed(2)}');
//   sb.writeln('------------------------');

//   // Returned Items
//   if (widget.returnedItems.isNotEmpty) {
//     sb.writeln('.....RETURNED ITEMS.....');
//     sb.writeln('${_formatText('Name', 18)}\t${_formatText('Qty', 8)}\t${_formatText('Price', 8)}');
//     for (var item in widget.returnedItems) {
//       sb.writeln('${_formatText(item['itemName'], 40)}');
//       sb.writeln('${_formatText('', 20)}\t${_formatText(item['quantity'].toString(), 8)}${_formatText(item['totalReturns'].toStringAsFixed(2), 8)}');
//     }
//     sb.writeln('------------------------');
//     sb.writeln('Total Returns: \t\t-${widget.totalReturn.toStringAsFixed(2)}');
//     sb.writeln('------------------------');
//   }

//   // Free Issues
//   if (widget.freeIssue.isNotEmpty) {
//     sb.writeln('.....FREE ITEMS.....');
//     sb.writeln('\t\t\tQty');
//     for (var item in widget.freeIssue) {
//       sb.writeln('${item['itemName']}\t${item['quantity']}');
//     }
//     sb.writeln('------------------------');
//   }

//   // Payment Details
//   sb.writeln('.....PAYMENT DETAILS.....');
//   sb.writeln('Total Amount:\t\t${widget.total.toStringAsFixed(2)}');
//   sb.writeln('Cash:\t\t\t${(widget.cash ?? 0.0).toStringAsFixed(2)}');
//   sb.writeln('Cheque:\t\t\t${(widget.cheque ?? 0.0).toStringAsFixed(2)}');
//   sb.writeln('------------------------');

//   // Conditionally display cheque details if cheque amount is greater than 0.0
//   if (widget.cheque != null && widget.cheque! > 0.0) {
//     sb.writeln('Cheque No:\t\t\t${widget.chequeNo ?? ''}');
//     sb.writeln('Cheque Date:\t\t\t${widget.chequeDate ?? ''}');
//     sb.writeln('Bank:\t\t\t${widget.chequeBank ?? ''}');
//     sb.writeln('Branch:\t\t\t${widget.chequeBranch ?? ''}');
//   }
//   sb.writeln('------------------------');

//   sb.writeln('Balance:\t\t${(widget.balance ?? 0.0).toStringAsFixed(2)}');
//   sb.writeln('------------------------');

//   // Footer
//   sb.writeln('Thank you for shopping with us');
//   sb.writeln('$companyFax');
//   // sb.writeln('Any Inquiry: 076 9465122');

//   return sb.toString();
// }


// //   String _generateInvoiceText() {
// //   StringBuffer sb = StringBuffer();

// //   // Header
// //   sb.writeln('Panda Consumer Products (Pvt) Ltd');
// //   sb.writeln('No 114, Imbulowita, Thunthota, Kegalle');
// //   sb.writeln('076 9465122');
// //   sb.writeln('------------------------');
  
// //   // Customer Info
// //   sb.writeln('Invoice No: ${widget.route}');
// //   sb.writeln('Customer: ${widget.name}');
// //   sb.writeln('Address: ${widget.address}');
// //   sb.writeln('------------------------');

// //   // Added Items
// //   sb.writeln('ADDED ITEMS:');
// //   sb.writeln('Name\tRate\tQty\t\tPrice');
// //   for (var item in widget.addedItems) {
// //     sb.writeln('${item['itemName']}');
// //     sb.writeln('\t${item['quantity']}\t${item['itemRate'].toStringAsFixed(2)}\t\t${item['totalPrice'].toStringAsFixed(2)}');
// //   }
// //   sb.writeln('------------------------');
// //   sb.writeln('Total Item Price: \t\t\t${widget.totalPrice.toStringAsFixed(2)}');
// //   sb.writeln('------------------------');

// //   // Returned Items
// //   if (widget.returnedItems.isNotEmpty) {
// //     sb.writeln('RETURNED ITEMS:');
// //     sb.writeln('Name\t\tQty\t\tTotal');
// //     for (var item in widget.returnedItems) {
// //       sb.writeln('${item['itemName']}');
// //       sb.writeln('${item['quantity']}\t\t${item['totalReturns'].toStringAsFixed(2)}');
// //     }
// //     sb.writeln('------------------------');
// //     sb.writeln('Total Returns: \t\t\t-${widget.totalReturn.toStringAsFixed(2)}');
// //     sb.writeln('------------------------');
// //   }

// //   // Free Issues
// //   if (widget.freeIssue.isNotEmpty) {
// //     sb.writeln('FREE ITEMS:');
// //     sb.writeln('\t\t\t\tQty');
// //     for (var item in widget.freeIssue) {
// //       sb.writeln('${item['itemName']}\t${item['quantity']}');
// //     }

// //   }//     sb.writeln('------------------------');

// //   // Payment Details
// //   sb.writeln('PAYMENT DETAILS:');
// //   sb.writeln('Total Amount:\t\t${widget.total.toStringAsFixed(2)}');
// //   sb.writeln('Cash:\t\t\t${(widget.cash ?? 0.0).toStringAsFixed(2)}');
// //   sb.writeln('Cheque:\t\t\t${(widget.cheque ?? 0.0).toStringAsFixed(2)}');
// //   sb.writeln('Balance:\t\t${(widget.balance ?? 0.0).toStringAsFixed(2)}');
// //   sb.writeln('------------------------');

// //   // Footer
// //   sb.writeln('Thank you for shopping with us');
// //   sb.writeln('Any Inquiry: 076 9465122');

// //   return sb.toString();
// // }







// //..............................pdf










//   // Function to generate the PDF
//   Future<Uint8List> _downloadInvoice() async {
//     final bytes =
//         (await rootBundle.load('assets/Logo.png')).buffer.asUint8List();
//     final pdf = pw.Document();

//     // Add content to the PDF
//     pdf.addPage(
//       pw.Page(
//         build: (pw.Context context) {
//           return pw.Column(
//             crossAxisAlignment: pw.CrossAxisAlignment.start,
//             children: [
//               pw.Center(
//                 child: pw.Text(companyName,
//                     style: pw.TextStyle(
//                         fontSize: 20, fontWeight: pw.FontWeight.bold)),
//               ),
//               pw.SizedBox(height: 8),
//               pw.Center(child: pw.Text('$companyAddress')),
//               pw.SizedBox(height: 8),
//               pw.Center(child: pw.Text('$companyPhone')),
//               pw.SizedBox(height: 8),
//               pw.Center(
//                 child: pw.Image(
//                   pw.MemoryImage(bytes),
//                   width: 60,
//                   height: 60,
//                 ),
//               ),
//               pw.Divider(),
//               pw.Row(
//                 mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
//                 children: [
//                   pw.Column(
//                     crossAxisAlignment: pw.CrossAxisAlignment.start,
//                     children: [
//                       pw.Text('Cashier: '),
//                       pw.Text('InvoiceNo: ${widget.route}'),
//                       pw.Text('Customer Name: ${widget.name}'),
//                       pw.Text('Address: ${widget.address}'),
//                     ],
//                   ),
//                 ],
//               ),
//               pw.SizedBox(height: 16),
//               // Added Items Table
//               pw.Text(
//                 'Added Items',
//               ),
//               pw.SizedBox(height: 10),
//               _buildPdfAddTable(
//                   widget.addedItems, ['Item Name', 'Qty', 'Dis', 'Total']),
//               pw.Divider(),
//               // Total Price
//               _buildPdfSummaryRow('Total Item Price:', widget.totalPrice),
//               pw.Divider(),

//               // Return Items Table
//               pw.Text(
//                 'Returned Items',
//               ),
//               pw.SizedBox(height: 10),
//               _buildPdfReturnTable(
//                   widget.returnedItems, ['Item Name', 'Qty', 'Total Returns']),
//               pw.Divider(),
//               //Total Return
//               _buildPdfSummaryRow('Total Return Price:', -widget.totalReturn),
//               pw.Divider(),

//               // Free Issue Table
//               pw.Text(
//                 'Free Issue',
//               ),
//               pw.SizedBox(height: 10),
//               _buildPdfFreeTable(widget.freeIssue, ['Item Name', 'Quantity']),
//               pw.Divider(),

//               //Final Total
//               _buildPdfSummaryRow('Total Amount:', widget.total),
//               pw.Divider(),

//               // Payment Info
//               pw.Text(
//                 'Payment',
//                 // style: pw.TextStyle(fontWeight: pw.FontWeight.bold)
//               ),
//               pw.SizedBox(height: 10),
//               _buildPdfSummaryRow('Cash:', widget.cash ?? 0.0),
//               _buildPdfSummaryRow('Cheque:', widget.cheque ?? 0.0),

//               _buildPdfSummaryRow('Cheque No:', widget.cheque ?? 0.0),
//               _buildPdfSummaryRow('Cheque Date:', widget.cheque ?? 0.0),
//               _buildPdfSummaryRow('Bank Name:', widget.cheque ?? 0.0),
//               _buildPdfSummaryRow('Branch Name:', widget.cheque ?? 0.0),
//               pw.Divider(),
//               _buildPdfSummaryRow('Balance:', widget.balance ?? 0.0),
//               pw.Divider(),
//               pw.Center(
//                 child: pw.Text(
//                     'Thank you for shopping with us. Any Inquiry: 076 9465122'),
//               ),
//             ],
//           );
//         },
//       ),
//     );
    
//     // Trigger PDF download or sharing
//     return await pdf.save(); // Return the PDF bytes instead of sharing
//   }














//   // Function to build the PDF table for add item
//   pw.Widget _buildPdfAddTable(
//       List<Map<String, dynamic>> items, List<String> headers) {
//     return pw.Column(
//       children: [
//         pw.Row(
//           mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
//           children: headers
//               .map((header) => pw.Expanded(
//                   child: pw.Text(header,
//                       style: pw.TextStyle(fontWeight: pw.FontWeight.bold))))
//               .toList(),
//         ),
//         pw.SizedBox(height: 8),
//         ...items.map((item) {
//           return pw.Row(
//             mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
//             children: [
//               pw.Expanded(child: pw.Text(item['itemName'] ?? 'Unknown')),
//               pw.Expanded(child: pw.Text(item['quantity'].toString())),
//               if (item.containsKey('totalDiscount'))
//                 pw.Expanded(child: pw.Text(item['totalDiscount'].toString())),
//               pw.Expanded(
//                   child: pw.Text(item['totalPrice']?.toStringAsFixed(2) ?? '')),
//             ],
//           );
//         }).toList(),
//       ],
//     );
//   }

//   // Function to build the PDF table for return item
//   pw.Widget _buildPdfReturnTable(
//       List<Map<String, dynamic>> items, List<String> headers) {
//     return pw.Column(
//       children: [
//         pw.Row(
//           mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
//           children: headers
//               .map((header) => pw.Expanded(
//                   child: pw.Text(header,
//                       style: pw.TextStyle(fontWeight: pw.FontWeight.bold))))
//               .toList(),
//         ),
//         pw.SizedBox(height: 8),
//         ...items.map((item) {
//           return pw.Row(
//             mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
//             children: [
//               pw.Expanded(child: pw.Text(item['itemName'] ?? 'Unknown')),
//               pw.Expanded(child: pw.Text(item['quantity'].toString())),
//               pw.Expanded(
//                   child:
//                       pw.Text(item['totalReturns'].toStringAsFixed(2) ?? '')),
//             ],
//           );
//         }).toList(),
//       ],
//     );
//   }

//   // Function to build the PDF table for free issue item
//   pw.Widget _buildPdfFreeTable(
//       List<Map<String, dynamic>> items, List<String> headers) {
//     return pw.Column(
//       children: [
//         pw.Row(
//           mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
//           children: headers
//               .map((header) => pw.Expanded(
//                   child: pw.Text(header,
//                       style: pw.TextStyle(fontWeight: pw.FontWeight.bold))))
//               .toList(),
//         ),
//         pw.SizedBox(height: 8),
//         ...items.map((item) {
//           return pw.Row(
//             mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
//             children: [
//               pw.Expanded(child: pw.Text(item['itemName'] ?? 'Unknown')),
//               pw.Expanded(child: pw.Text(item['quantity'].toString())),
//             ],
//           );
//         }).toList(),
//       ],
//     );
//   }

//   // Function to build PDF summary rows
//   pw.Widget _buildPdfSummaryRow(String label, double value) {
//     return pw.Row(
//       mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
//       children: [
//         pw.Text(label, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
//         pw.Text(value.toStringAsFixed(2)),
//       ],
//     );
//   }






// //........................show invoice










// @override
// Widget build(BuildContext context) {
//   return Scaffold(
//     appBar: AppBar(
//       title: Text('Sales Order'),
//       actions: [
//         IconButton(
//           icon: Icon(Icons.print),
//           onPressed: () {
//             _showPrinterSelectionDialog();
//           },
//         ),
//       ],
//     ),
//     body: SingleChildScrollView(
//       child: Padding(
//         padding: const EdgeInsets.all(20.0),
//         child: Container(
//           decoration: BoxDecoration(
//             border: Border.all(
//                 color: Colors.black, width: 2.0), // Black border added
//           ),
//           child: Padding(
//             padding: const EdgeInsets.all(14.0),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // Logo
//                 // Center(
//                 //   child: flutter.Image.asset('assets/Panda.jpg', height: 100) // Use flutter.Image
//                 // ),
//                 SizedBox(height: 10),

//                 // Header
//                 Center(
//                   child: Column(
//                     children: [
//                       Text(companyName, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
//                       SizedBox(height: 1),
//                       Text(companyAddress),
//                       SizedBox(height: 0.5),
//                       Text(companyPhone,),
//                       SizedBox(height: 1),
//                       Text(companyEmail),
//                       SizedBox(height: 4),
//                     ],
//                   ),
//                 ),
//                 Divider(),
//                 // Invoice Info
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         //Text('Cashier: '),
//                         Text('Sales No: ${widget.route}'),
//                         Text('Customer Name: ${widget.name}'),
//                         Text('Address: ${widget.address}'),
//                       ],
//                     ),
//                   ],
//                 ),
//                 SizedBox(height: 8),
//                 Divider(),

//                 //add item
//                 Text('Item'),
//                 SizedBox(
//                   height: 5,
//                 ),
//                 // Items List
//                 widget.addedItems.isNotEmpty
//                     ? Column(
//                         crossAxisAlignment: CrossAxisAlignment.stretch,
//                         children: [
//                           buildTableHeader(
//                               ['Item Name', 'Qty', 'Rate', 'Total']),
//                           SizedBox(height: 8),
//                           ...widget.addedItems.asMap().entries.map((entry) {
//                             Map<String, dynamic> item = entry.value;
//                             return buildTableRowAdd(
//                               item['itemName'],
//                               item['quantity'].toString(),
//                               item['itemRate'].toStringAsFixed(2),
//                               item['totalPrice'].toStringAsFixed(2),
//                             );
//                           }).toList(),
//                           Divider(),

//                           // Display total price
//                           Padding(
//                             padding: const EdgeInsets.only(top: 1.0),
//                             child: Row(
//                               mainAxisAlignment:
//                                   MainAxisAlignment.spaceBetween,
//                               children: [
//                                 const Text(
//                                   'Total Item Price:',
//                                   style: TextStyle(
//                                     fontSize: 15,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                                 Spacer(), // Add space between text and price
//                                 Text(
//                                   '\ ${widget.totalPrice.toStringAsFixed(2)}',
//                                   style: const TextStyle(
//                                     fontSize: 15,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ],
//                       )
//                     : const Center(child: Text('No items')),

//                 Divider(),
//                 //Return item
//                 Text('Return Items'),
//                 SizedBox(
//                   height: 5,
//                 ),

//                 widget.returnedItems.isNotEmpty
//                     ? Column(
//                         crossAxisAlignment: CrossAxisAlignment.stretch,
//                         children: [
//                           buildTableHeader([
//                             'Item Name',
//                             'Quantity',
//                             'Total Returns',
//                           ]),
//                           SizedBox(height: 8),
//                           ...widget.returnedItems
//                               .asMap()
//                               .entries
//                               .map((entry) {
//                             Map<String, dynamic> item = entry.value;
//                             return buildTableRowReturn(
//                               item['itemName'] ?? 'Unknown',
//                               item['quantity'].toString(),
//                               item['totalReturns'].toStringAsFixed(2),
//                             );
//                           }).toList(),
//                           Divider(),

//                           // Display total return price
//                           Padding(
//                             padding: const EdgeInsets.only(top: 1.0),
//                             child: Row(
//                               mainAxisAlignment:
//                                   MainAxisAlignment.spaceBetween,
//                               children: [
//                                 const Text(
//                                   'Total Return Price:',
//                                   style: TextStyle(
//                                     fontSize: 15,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                                 Spacer(), // Add space between text and price
//                                 Text(
//                                   '\ -${widget.totalReturn.toStringAsFixed(2)}',
//                                   style: const TextStyle(
//                                     fontSize: 15,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ],
//                       )
//                     : const Center(
//                         child:
//                             Text('No return items')), // Return Items Section

//                 // Free Issues
//                 Divider(),
//                 Text('Free Issue'),
//                 SizedBox(
//                   height: 5,
//                 ),

//                 widget.freeIssue.isNotEmpty
//                     ? Column(
//                         crossAxisAlignment: CrossAxisAlignment.stretch,
//                         children: [
//                           buildTableHeader([
//                             'Item Name',
//                             'Quantity',
//                           ]),
//                           ...widget.freeIssue.asMap().entries.map((entry) {
//                             Map<String, dynamic> item = entry.value;
//                             return buildTableRowFree(
//                               item['itemName'] ?? 'Unknown',
//                               item['quantity'].toString(),
//                             );
//                           }).toList(),
//                         ],
//                       )
//                     : const Center(child: Text('No free issues')),
//                 Divider(),
//                 // Display total price
//                 Padding(
//                   padding: const EdgeInsets.only(top: 1.0),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       const Text(
//                         'Total Amount:',
//                         style: TextStyle(
//                           fontSize: 18,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       Spacer(), // Add space between text and price
//                       Text(
//                         '\ ${widget.total.toStringAsFixed(2)}',
//                         style: const TextStyle(
//                           fontSize: 18,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 Divider(),

//                 // Payment
//                 Text('Payment'),
//                 SizedBox(
//                   height: 5,
//                 ),
//                 Column(
//   crossAxisAlignment: CrossAxisAlignment.stretch,
//   children: [
//     buildSummaryRow('Cash:', widget.cash ?? 0.0), // Show 0.0 if null
//     buildSummaryRow('Cheque:', widget.cheque ?? 0.0), // Show 0.0 if null
//     Divider(),

//     if (widget.cheque != null && widget.cheque! > 0.0) ...[
//       buildSummaryRow('Cheque No:', widget.chequeNo ?? ''),
//       buildSummaryRow('Cheque Date:', widget.chequeDate ?? ''),
//       buildSummaryRow('Bank Name:', widget.chequeBank ?? ''),
//       buildSummaryRow('Branch Name:', widget.chequeBranch ?? ''),
//     ],

//     Divider(),
//     buildSummaryRow('Balance:', widget.balance ?? 0.0), // Show 0.0 if null
//   ],
// ),

//                 Divider(),
//                 // Footer
//                 const Center(
//                   child: Column(
//                     children: [
//                       Text('Thank you for shopping with us.'),
//                     ],
//                   ),
//                 ),
//                 Center(
//                   child: Column(
//                     children: [
//                       Text(companyFax),
//                       SizedBox(height: 4),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     ),
//   );
// }

//   Widget _buildItemRow(String item, String bulk, String qty, String retailPrice,
//       String price, String total) {
//     return Row(
//       children: [
//         Expanded(child: Text(item)),
//         Expanded(child: Text(bulk)),
//         Expanded(child: Text(qty)),
//         Expanded(child: Text(retailPrice)),
//         Expanded(child: Text(price)),
//         Expanded(child: Text(total)),
//       ],
//     );
//   }

//   Widget _buildTotalRow(String label, String amount) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Text(label, style: TextStyle(fontWeight: FontWeight.bold)),
//         Text(amount, style: TextStyle(fontWeight: FontWeight.bold)),
//       ],
//     );
//   }

//   Widget buildTableHeader(List<String> columns) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: columns
//           .map((col) => Expanded(
//                 child: Text(
//                   col,
//                   textAlign: TextAlign.center,
//                   style: const TextStyle(
//                       fontWeight: FontWeight.bold, fontSize: 12),
//                 ),
//               ))
//           .toList(),
//     );
//   }

//   // Build row for added items
//   Widget buildTableRowAdd(
//       String itemName, String quantity, String discount, String total) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Expanded(child: Text(itemName, textAlign: TextAlign.center)),
//         Expanded(child: Text(quantity, textAlign: TextAlign.center)),
//         Expanded(child: Text(discount, textAlign: TextAlign.center)),
//         Expanded(child: Text(total, textAlign: TextAlign.center)),
//       ],
//     );
//   }

//   // Build row for returned items
//   Widget buildTableRowReturn(String itemName, String quantity, String total) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Expanded(child: Text(itemName, textAlign: TextAlign.center)),
//         Expanded(child: Text(quantity, textAlign: TextAlign.center)),
//         Expanded(child: Text(total, textAlign: TextAlign.center)),
//       ],
//     );
//   }

//   // Build row for free issue items
//   Widget buildTableRowFree(String itemName, String quantity) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Expanded(child: Text(itemName, textAlign: TextAlign.center)),
//         Expanded(child: Text(quantity, textAlign: TextAlign.center)),
//       ],
//     );
//   }

//   // Helper method to display summary rows
//   Widget buildSummaryRow(String label, dynamic value) {
//   return Padding(
//     padding: const EdgeInsets.symmetric(vertical: 5.0),
//     child: Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
//         Text(value.toString()), // Convert value to string
//       ],
//     ),
//   );
// }

//   // Function to calculate total price
//   double calculateItemTotal() {
//     double total = 0;
//     for (var item in widget.addedItems) {
//       double totalPrice = item['totalPrice'] ?? 0;
//       total += (totalPrice);
//     }
//     return total;
//   }

//   // Function to calculate total return
//   double calculateReturnTotal() {
//     double total = 0;
//     for (var item in widget.returnedItems) {
//       double totalReturn = item['totalReturns'] ?? 0;
//       total += (totalReturn);
//     }
//     return total;
//   }

//   double calculateTotal() {
//     double totalPrice = 0;
//     double totalReturn = 0;

//     // Calculate total price from added items
//     for (var item in widget.addedItems) {
//       double itemTotalPrice = item['totalPrice'] ?? 0;
//       totalPrice += itemTotalPrice;
//     }

//     // Calculate total returns from returned items
//     for (var item in widget.returnedItems) {
//       double itemTotalReturn = item['totalReturns'] ?? 0;
//       totalReturn += itemTotalReturn;
//     }

//     // Full total = totalPrice - totalReturn
//     double fullTotal = totalPrice - totalReturn;

//     return fullTotal;
//   }

//   void _showPrinterSelectionDialog() {
//   showDialog(
//     context: context,
//     builder: (context) {
//       return Padding(
//         padding: const EdgeInsets.all(20.0),
//         child: AlertDialog(
//           title: Text('Select Bluetooth Printer'),
//           content: Padding(
//             padding: const EdgeInsets.all(4.0),
//             child: SizedBox(
//               width: double.maxFinite,
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Expanded(
//                     child: ListView.builder(
//                       itemCount: devices.length,
//                       itemBuilder: (context, index) {
//                         final device = devices[index];
//                         return ListTile(
//                           title: Text(device.name ?? "Unknown"),
//                           tileColor: selectedDevice == device ? Colors.blue[100] : null,
//                           onTap: () {
//                             setState(() {
//                               selectedDevice = device; // Set the selected device
//                             });
//                             Navigator.pop(context); // Close the dialog after selection
//                             _showPrinterSelectionDialog(); // Reopen the dialog to show the highlight
//                           },
//                         );
//                       },
//                     ),
//                   ),
//                   ElevatedButton(
//                     onPressed: () {
//                       Navigator.pop(context); // Close the dialog
//                       _printInvoice(); // Call the print method
//                     },
//                     child: Text('Print Invoice'),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       );
//     },
//   );
//   }
// }

// // Helper method to format text with fixed width
// String _formatText(String text, int width) {
//   if (text.length > width) {
//     return text.substring(0, width); // Truncate if longer than width
//   } else {
//     return text.padRight(width); // Pad with spaces to align left
//   }
// }
