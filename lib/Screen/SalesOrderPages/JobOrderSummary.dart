import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class JobOrderSummary extends StatefulWidget {
  const JobOrderSummary({super.key});

  @override
  _JobOrderSummaryState createState() => _JobOrderSummaryState();
}

class _JobOrderSummaryState extends State<JobOrderSummary> {
  bool _isLoading = false;
  List<dynamic> joSummery = [];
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
    _fetchInvoiceSummery(_dateController.text);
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
      _fetchInvoiceSummery(_dateController.text);
    }
  }

  Future<void> _fetchInvoiceSummery(String dateValue) async {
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
        Uri.parse('https://208.117.85.251/main_api/Api/get_joSummery'),
        headers: {'api-key': token2},
        body: jsonEncode({'tokenX': token1, 'dateValue': dateValue}),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);

        if (data['result'] == 'success') {
          setState(() {
            joSummery = data['joSummery'] ?? [];
            _isLoading = false;
          });
        } else {
          throw Exception(
            'Failed to load job order summary: ${data['result']}',
          );
        }
      } else if (response.statusCode == 204) {
        setState(() {
          _isLoading = false;
          joSummery = [];
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No job order summary available for selected date'),
          ),
        );
      } else {
        throw Exception(
          'Failed to load job order summary: ${response.statusCode}',
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      debugPrint('Error fetching invoice summary: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
    }
  }

  // Function to calculate total amount
  double _calculateTotalAmount() {
    return joSummery.fold(0, (sum, item) {
      return sum + (double.tryParse(item['Amount'].toString()) ?? 0);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Job Order Summary',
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
                    _fetchInvoiceSummery(_dateController.text);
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
                : joSummery.isEmpty
                ? const Center(child: Text('No details found'))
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
                              'Serial No',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              'Name',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              'Amount',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                        rows: [
                          ...joSummery.map(
                            (invoice) => DataRow(
                              cells: [
                                DataCell(Text(invoice['serialNo'].toString())),
                                DataCell(Text(invoice['Name'].toString())),
                                DataCell(
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: Text(
                                      NumberFormat('#,##0.00').format(
                                        double.tryParse(
                                              invoice['Amount'].toString(),
                                            ) ??
                                            0,
                                      ),
                                      // invoice['Amount'].toString(),
                                      textAlign: TextAlign.right,
                                    ),
                                  ),
                                ),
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
                              const DataCell(Text('')),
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
