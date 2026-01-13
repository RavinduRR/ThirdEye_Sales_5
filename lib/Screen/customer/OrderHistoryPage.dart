import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:sales_5/Screen/SalesOrderPages/SalesOrder.dart';

class OrderHistoryPage extends StatefulWidget {
  final String? customerName;

  const OrderHistoryPage({super.key, this.customerName});

  @override
  _OrderHistoryPageState createState() => _OrderHistoryPageState();
}

class _OrderHistoryPageState extends State<OrderHistoryPage> {
  List<dynamic> orders = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchOrders();
  }

  Future<void> _fetchOrders() async {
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
        Uri.parse('https://208.117.85.251/main_api/Api/get_JoList'),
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
            orders = data['jobOrderList'] ?? [];
            isLoading = false;
          });
        } else {
          setState(() {
            isLoading = false;
            errorMessage = data['message'] ?? 'Failed to load orders';
          });
        }
      } else {
        setState(() {
          isLoading = false;
          // errorMessage = 'Failed to load orders: ${response.statusCode}';
          errorMessage = 'No invoices found';
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
        errorMessage = 'Error: ${e.toString()}';
      });
    }
  }

  void _viewOrderDetails(Map<String, dynamic> order) {
    // Convert API items to the format expected by SalesOrder screen
    List<Map<String, dynamic>> addedItems = [];
    if (order['itemDate'] != null) {
      for (var item in order['itemDate']) {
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
        builder: (context) => SalesOrder(
          addedItems: addedItems,
          returnedItems: const [],
          freeIssue: const [],
          cash: 0.0,
          cheque: 0.0,
          balance:
              double.tryParse(order['fullAmount']?.toString() ?? '0') ?? 0.0,
          totalPrice: calculateItemTotal(addedItems),
          totalReturn: 0.0,
          totalDiscount: calculateDiscountTotal(addedItems),
          total: double.tryParse(order['fullAmount']?.toString() ?? '0') ?? 0.0,
          route: order['serialNo']?.toString() ?? '',
          name: order['cusName']?.toString() ?? 'Unknown Customer',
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
              ? 'Orders for ${widget.customerName}'
              : 'All Orders',
        ),
        backgroundColor: const Color.fromARGB(255, 178, 252, 176),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
          ? Center(child: Text(errorMessage!))
          : orders.isEmpty
          ? const Center(child: Text('No orders found'))
          : RefreshIndicator(
              onRefresh: _fetchOrders,
              child: ListView.builder(
                itemCount: orders.length,
                itemBuilder: (context, index) {
                  final order = orders[index];
                  return Card(
                    margin: const EdgeInsets.all(8),
                    child: ListTile(
                      title: Text(
                        'Order #${order['serialNo']}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Customer: ${order['cusName']}'),
                          Text('Date: ${order['date']}'),
                          Text(
                            'Total: LKR ${double.tryParse(order['fullAmount']?.toString() ?? '0')?.toStringAsFixed(2) ?? '0.00'}',
                          ),
                          Text('Items: ${order['totQty']}'),
                        ],
                      ),
                      trailing: ElevatedButton(
                        onPressed: () => _viewOrderDetails(order),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromARGB(
                            255,
                            52,
                            89,
                            252,
                          ),
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Print'),
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
