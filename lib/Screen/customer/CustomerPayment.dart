import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class CustomerPayment extends StatefulWidget {
  const CustomerPayment({super.key});

  @override
  _CustomerPaymentState createState() => _CustomerPaymentState();
}

class _CustomerPaymentState extends State<CustomerPayment> {
  bool _isLoading = true;
  List<dynamic> paymentDetails = [];
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  @override
  void initState() {
    super.initState();
    _fetchPaymentDetails();
  }

  Future<void> _fetchPaymentDetails() async {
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
        Uri.parse('https://208.117.85.251/main_api/Api/get_paymentDetails'),
        headers: {'Content-Type': 'application/json', 'api-key': token2},
        body: jsonEncode({
          "tokenX": token1,
          // Add any other required parameters for the API here
          // Example: "customerName": "Hansi Stores"
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);

        if (data['result'] == 'success') {
          setState(() {
            paymentDetails = data['receivedPayments'];
            _isLoading = false;
          });
        } else {
          throw Exception('Failed to load payment details: ${data['result']}');
        }
      } else {
        throw Exception(
          'Failed to load payment details: ${response.statusCode}',
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Customer Payment',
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
        elevation: 5, // Remove shadow to make the rounded corners visible
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : paymentDetails.isEmpty
          ? const Center(child: Text('No payment details found'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: paymentDetails.length,
              itemBuilder: (context, index) {
                final payment = paymentDetails[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Customer: ${payment['cusname']}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text('Invoice Number: ${payment['Invoice_number']}'),
                        Text('Amount: ${payment['amount']}'),
                        Text('Payment Method: ${payment['pmtmethod']}'),
                        Text('Date: ${payment['date']}'),
                        Text('Original Payment: ${payment['orig_payment']}'),
                        Text('Due Payment: ${payment['due_payment']}'),
                        Text('Credit: ${payment['credit']}'),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
