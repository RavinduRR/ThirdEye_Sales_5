import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class SendInvoice extends StatefulWidget {
  const SendInvoice({super.key});

  @override
  _SendInvoiceState createState() => _SendInvoiceState();
}

class _SendInvoiceState extends State<SendInvoice> {
  bool _isLoading = true;
  List<dynamic> invList = []; // Changed to invList
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  @override
  void initState() {
    super.initState();
    _fetchSendInvoiceDetails(); // Fetch invoice details
  }

  Future<void> _fetchSendInvoiceDetails() async {
    final token1 = await _storage.read(key: 'token1');
    final token2 = await _storage.read(key: 'token2');

    if (token1 == null || token2 == null) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Tokens not found')));
      return;
    }

    try {
      final response = await http.post(
        Uri.parse('https://208.117.85.251/main_api/Api/send_invoicedData'),
        headers: {'api-key': token2},
        body: jsonEncode({'tokenX': token1}),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);

        if (data['result'] == 'success') {
          setState(() {
            invList = data['invList']; // Update to use invList
            _isLoading = false;
          });
        } else {
          throw Exception('Failed to load invoice details: ${data['result']}');
        }
      } else if (response.statusCode == 204) {
        // Handle 204 No Content
        setState(() {
          _isLoading = false;
          invList = []; // Set invList to empty
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No invoice details available')),
        );
      } else {
        throw Exception(
          'Failed to load invoice details: ${response.statusCode}',
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      print('Error fetching invoice details: $e'); // Log the error
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Customer Invoice'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : invList.isEmpty
          ? const Center(child: Text('No invoice details found'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: invList.length,
              itemBuilder: (context, index) {
                final invoice = invList[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Invoice Number: ${invoice['serialNo'] ?? 'N/A'}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text('Date: ${invoice['date'] ?? 'N/A'}'),
                        Text('Customer Name: ${invoice['cusName'] ?? 'N/A'}'),
                        Text('Address: ${invoice['Address'] ?? 'N/A'}'),
                        Text('Buyer: ${invoice['buyer'] ?? 'N/A'}'),
                        Text('Quantity: ${invoice['qty'] ?? 'N/A'}'),
                        Text(
                          'Total Amount: ${invoice['totalAmount4'] ?? 'N/A'}',
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Item List:',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        ...invoice['itemList'].map<Widget>((item) {
                          return Padding(
                            padding: const EdgeInsets.only(left: 16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Item ID: ${item['id'] ?? 'N/A '}'),
                                Text('Description: ${item['des1'] ?? 'N/A'}'),
                                Text('Quantity: ${item['qty2'] ?? 'N/A'}'),
                                Text('Rate: ${item['rate'] ?? 'N/A'}'),
                                Text('Amount: ${item['Amount'] ?? 'N/A'}'),
                                Text('Discount: ${item['discount'] ?? 'N/A'}'),
                                Text(
                                  'Total Amount: ${item['totalamount'] ?? 'N/A'}',
                                ),
                                const SizedBox(height: 8),
                              ],
                            ),
                          );
                        }).toList(),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
