import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:sales_5/Screen/InvoicePages/Invoice.dart';

class InvoiceHistoryPage extends StatefulWidget {
  final String? customerName;

  const InvoiceHistoryPage({super.key, this.customerName});

  @override
  _InvoiceHistoryPageState createState() => _InvoiceHistoryPageState();
}

class _InvoiceHistoryPageState extends State<InvoiceHistoryPage> {
  List<dynamic> invoices = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchInvoices();
  }

  Future<void> _fetchInvoices() async {
    try {
      final token1 = await const FlutterSecureStorage().read(key: 'token1');
      final token2 = await const FlutterSecureStorage().read(key: 'token2');

      if (token1 == null || token2 == null) {
        setState(() {
          isLoading = false;
          errorMessage = 'Authentication tokens not found';
        });
        return;
      }

      final response = await http.post(
        Uri.parse('https://208.117.85.251/main_api/Api/get_InvoiceList'),
        headers: {
          'api-key': token2,
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token1',
        },
        body: jsonEncode({'tokenX': token1, 'cusname': widget.customerName}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['result'] == 'success') {
          setState(() {
            invoices = data['invoiceList'] ?? [];
            isLoading = false;
          });
        } else {
          setState(() {
            isLoading = false;
            errorMessage = data['message'] ?? 'Failed to load invoices';
          });
        }
      } else {
        setState(() {
          isLoading = false;
          errorMessage = 'No invoices found';
          // errorMessage = 'Failed to load invoices: ${response.statusCode}';
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
        errorMessage = 'Error: ${e.toString()}';
      });
    }
  }

  void _viewInvoiceDetails(Map<String, dynamic> invoice) {
    // Convert API items to the format expected by Invoice screen
    List<Map<String, dynamic>> addedItems = [];
    if (invoice['itemDate'] != null) {
      for (var item in invoice['itemDate']) {
        addedItems.add({
          'itemCode': item['item'] ?? '',
          'itemName': item['itemName'] ?? '',
          'itemRate': double.tryParse(item['rate']?.toString() ?? '0') ?? 0.0,
          'quantity':
              double.tryParse(item['itemQty']?.toString() ?? '0') ?? 0.0,
          'totalPrice':
              double.tryParse(item['itemTotalAmount']?.toString() ?? '0') ??
              0.0,
          'Discount':
              double.tryParse(item['discount']?.toString() ?? '0') ?? 0.0,
        });
      }
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Invoice(
          addedItems: addedItems,
          returnedItems: const [],
          freeIssue: const [],
          cash: 0.0,
          cheque: 0.0,
          balance:
              double.tryParse(invoice['fullAmount']?.toString() ?? '0') ?? 0.0,
          totalPrice: calculateItemTotal(addedItems),
          totalReturn: 0.0,
          totalDiscount: calculateDiscountTotal(addedItems),
          total:
              double.tryParse(invoice['fullAmount']?.toString() ?? '0') ?? 0.0,
          route: invoice['serialNo']?.toString() ?? '',
          name: invoice['cusName']?.toString() ?? 'Unknown Customer',
          address: '',
          chequeNo: '',
          chequeDate: '',
          chequeBank: '',
          chequeBranch: '',
          location: '',
        ),
      ),
    );
  }

  double calculateItemTotal(List<Map<String, dynamic>> addedItems) {
    return addedItems.fold(
      0.0,
      (sum, item) => sum + (item['totalPrice'] ?? 0.0),
    );
  }

  double calculateDiscountTotal(List<Map<String, dynamic>> addedItems) {
    return addedItems.fold(0.0, (sum, item) => sum + (item['Discount'] ?? 0.0));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.customerName != null
              ? 'Invoices for ${widget.customerName}'
              : 'All Invoices',
        ),
        backgroundColor: const Color.fromARGB(255, 178, 252, 176),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
          ? Center(child: Text(errorMessage!))
          : invoices.isEmpty
          ? const Center(child: Text('No invoices found'))
          : RefreshIndicator(
              onRefresh: _fetchInvoices,
              child: ListView.builder(
                itemCount: invoices.length,
                itemBuilder: (context, index) {
                  final invoice = invoices[index];
                  return Card(
                    margin: const EdgeInsets.all(8),
                    child: ListTile(
                      title: Text(
                        'Invoice #${invoice['serialNo']}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Customer: ${invoice['cusName']}'),
                          Text('Date: ${invoice['date']}'),
                          Text(
                            'Total: LKR ${double.tryParse(invoice['fullAmount']?.toString() ?? '0')?.toStringAsFixed(2) ?? '0.00'}',
                          ),
                          Text('Items: ${invoice['totQty']}'),
                        ],
                      ),
                      trailing: ElevatedButton(
                        onPressed: () => _viewInvoiceDetails(invoice),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromARGB(
                            255,
                            52,
                            89,
                            252,
                          ),
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Receipt'),
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
