import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class InvoiceItemSummery extends StatefulWidget {
  const InvoiceItemSummery({super.key});

  @override
  _InvoiceItemSummeryState createState() => _InvoiceItemSummeryState();
}

class _InvoiceItemSummeryState extends State<InvoiceItemSummery> {
  bool _isLoading = false;
  List<dynamic> invoiceItemSummery = [];
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  final TextEditingController _dateController = TextEditingController();
  DateTime _selectedDate = DateTime.now();

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  @override
  void initState() {
    super.initState();
    _dateController.text = _formatDate(_selectedDate);
    _fetchInvoiceItemSummery(_dateController.text);
  }

  @override
  void dispose() {
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _dateController.text = _formatDate(picked);
      });
      _fetchInvoiceItemSummery(_dateController.text);
    }
  }

  Future<void> _fetchInvoiceItemSummery(String dateValue) async {
    setState(() {
      _isLoading = true;
    });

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
        Uri.parse('http://208.117.85.251/main_api/Api/get_invItemSummery'),
        headers: {'api-key': token2},
        body: jsonEncode({'tokenX': token1, 'dateValue': dateValue}),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);

        if (data['result'] == 'success') {
          setState(() {
            invoiceItemSummery = data['invoiceItemSummery'] ?? [];
            _isLoading = false;
          });
        } else {
          throw Exception(
            'Failed to load invoice item summary: ${data['result']}',
          );
        }
      } else if (response.statusCode == 204) {
        setState(() {
          _isLoading = false;
          invoiceItemSummery = [];
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'No invoice item summary available for selected date',
            ),
          ),
        );
      } else {
        throw Exception(
          'Failed to load invoice item summary: ${response.statusCode}',
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      debugPrint('Error fetching invoice item summary: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
    }
  }

  // Function to calculate total amount
  double _calculateTotalItemAmount() {
    return invoiceItemSummery.fold(0.0, (sum, item) {
      return sum + (double.tryParse(item['qtyVal'].toString()) ?? 0.0);
    });
  }

  // Function to calculate total amount
  double _calculateTotalAmount() {
    return invoiceItemSummery.fold(0.0, (sum, item) {
      return sum + (double.tryParse(item['fullAmountVal'].toString()) ?? 0.0);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Invoice Item Summary',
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
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextFormField(
              controller: _dateController,
              decoration: InputDecoration(
                labelText: 'Select Date',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.calendar_today),
                  onPressed: () => _selectDate(context),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
              ),
              readOnly: true,
              onTap: () => _selectDate(context),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (_dateController.text.isNotEmpty) {
                    _fetchInvoiceItemSummery(_dateController.text);
                  }
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                ),
                child: const Text('Search'),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : invoiceItemSummery.isEmpty
                ? const Center(child: Text('No payment details found'))
                : SingleChildScrollView(
                    scrollDirection:
                        Axis.horizontal, // Enable horizontal scrolling
                    child: SingleChildScrollView(
                      scrollDirection:
                          Axis.vertical, // Enable vertical scrolling
                      child: DataTable(
                        border: TableBorder.all(color: Colors.black),
                        columns: const [
                          DataColumn(
                            label: Text(
                              'Item Name',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              'Qyt',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              'Full Amount',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                        rows: [
                          ...invoiceItemSummery.map(
                            (invoice) => DataRow(
                              cells: [
                                DataCell(
                                  Text(invoice['ItemCode'].toString()),
                                ), // Serial No
                                DataCell(
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: Text(
                                      invoice['qtyVal'].toString(),
                                      textAlign: TextAlign.right,
                                    ),
                                  ),
                                ), // Name
                                DataCell(
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: Text(
                                      NumberFormat('#,##0.00').format(
                                        double.tryParse(
                                              invoice['fullAmountVal']
                                                  .toString(),
                                            ) ??
                                            0,
                                      ),
                                      textAlign: TextAlign.right,
                                    ),
                                  ),
                                ), // Amount
                              ],
                            ),
                          ),
                          // Total Row at the Bottom
                          DataRow(
                            color: WidgetStateProperty.all(
                              const Color.fromARGB(255, 224, 224, 224),
                            ),
                            cells: [
                              const DataCell(
                                Text(
                                  'Total',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                              DataCell(
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: Text(
                                    _calculateTotalItemAmount().toStringAsFixed(
                                      0,
                                    ),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                    textAlign: TextAlign.right,
                                  ),
                                ),
                              ),
                              DataCell(
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: Text(
                                    NumberFormat(
                                      '#,##0.00',
                                    ).format(_calculateTotalAmount()),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                    textAlign: TextAlign.right,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
