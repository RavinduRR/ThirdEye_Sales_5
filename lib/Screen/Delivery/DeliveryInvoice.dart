import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class DeliveryInvoice extends StatefulWidget {
  final Map<String, dynamic> loadingSheet;

  const DeliveryInvoice({Key? key, required this.loadingSheet})
    : super(key: key);

  @override
  _DeliveryInvoiceState createState() => _DeliveryInvoiceState();
}

class _DeliveryInvoiceState extends State<DeliveryInvoice> {
  int? _selectedInvoiceIndex;
  Map<int, bool> _invoiceConfirmed = {};
  Map<int, Map<String, dynamic>> _invoiceDetails = {};
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  bool _isSubmitting = false;

  void _toggleInvoiceExpansion(int index) {
    setState(() {
      if (_selectedInvoiceIndex == index) {
        _selectedInvoiceIndex = null;
      } else {
        _selectedInvoiceIndex = index;
      }
    });
  }

  void _showConfirmationDialog(int index) {
    final invoice = widget.loadingSheet['invoices'][index];
    final currentDetails =
        _invoiceDetails[index] ??
        {'deliveryDate': DateTime.now(), 'status': 'Delivered', 'message': ''};

    showDialog(
      context: context,
      builder: (BuildContext context) {
        DateTime selectedDate = currentDetails['deliveryDate'];
        String selectedStatus = currentDetails['status'];
        String message = currentDetails['message'];

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text(
                'Confirm Invoice Delivery',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Invoice: ${invoice['invSerial'] ?? 'N/A'}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Delivery Date
                    const Text(
                      'Delivery Date:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () async {
                        final DateTime? picked = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime(2000),
                          lastDate: DateTime.now(),
                        );
                        if (picked != null && picked != selectedDate) {
                          setDialogState(() {
                            selectedDate = picked;
                          });
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              DateFormat('yyyy-MM-dd').format(selectedDate),
                              style: const TextStyle(fontSize: 16),
                            ),
                            const Icon(Icons.calendar_today, size: 20),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Status Dropdown
                    const Text(
                      'Delivery Status:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: DropdownButton<String>(
                        value: selectedStatus,
                        isExpanded: true,
                        underline: const SizedBox(),
                        items: const [
                          DropdownMenuItem(
                            value: 'Delivered',
                            child: Text('Delivered'),
                          ),
                          DropdownMenuItem(
                            value: 'Half Return',
                            child: Text('Half Return'),
                          ),
                          DropdownMenuItem(
                            value: 'Full Return',
                            child: Text('Full Return'),
                          ),
                        ],
                        onChanged: (String? newValue) {
                          setDialogState(() {
                            selectedStatus = newValue!;
                          });
                        },
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Message Text Field
                    const Text(
                      'Message (Optional):',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: 'Enter any additional notes...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                        contentPadding: const EdgeInsets.all(12),
                      ),
                      onChanged: (value) {
                        message = value;
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    Navigator.of(context).pop();
                    await _saveInvoiceDetailsAndConfirm(
                      index,
                      selectedDate,
                      selectedStatus,
                      message,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Confirm'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _saveInvoiceDetailsAndConfirm(
    int index,
    DateTime date,
    String status,
    String message,
  ) async {
    setState(() {
      _isSubmitting = true;
    });

    try {
      // Save details locally
      setState(() {
        _invoiceDetails[index] = {
          'deliveryDate': date,
          'status': status,
          'message': message,
        };
        _invoiceConfirmed[index] = true;
      });

      // Prepare data for API
      final invoice = widget.loadingSheet['invoices'][index];
      final apiData = {
        "tokenX": await _secureStorage.read(key: 'token1') ?? '',
        "deliveredInvoices": [
          {
            "invoiceNo": invoice['invSerial'] ?? '',
            "loadingStatus": status,
            "returnDate": status != 'Delivered'
                ? DateFormat('yyyy-MM-dd').format(date)
                : "",
            "currentDate": DateFormat('yyyy-MM-dd').format(DateTime.now()),
            "returnReason": message,
          },
        ],
      };

      // Call API to save data
      final bool apiSuccess = await _saveToDatabase(apiData);

      if (apiSuccess) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Invoice ${invoice['invSerial'] ?? 'N/A'} confirmed and saved successfully!',
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );
      } else {
        // If API fails, unconfirm the invoice
        setState(() {
          _invoiceConfirmed[index] = false;
          _invoiceDetails.remove(index);
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to save invoice. Please try again.'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      // If any error occurs, unconfirm the invoice
      setState(() {
        _invoiceConfirmed[index] = false;
        _invoiceDetails.remove(index);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    } finally {
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  Future<bool> _saveToDatabase(Map<String, dynamic> data) async {
    try {
      final token2 = await _secureStorage.read(key: 'token2');

      final response = await http.post(
        Uri.parse('https://208.117.85.251/main_api/Api/saveLoadingSheet'),
        headers: {'api-key': token2 ?? '', 'Content-Type': 'application/json'},
        body: jsonEncode(data),
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return responseData['result'] == 'success';
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  void _viewInvoiceDetails(int index) {
    final invoice = widget.loadingSheet['invoices'][index];
    final details = _invoiceDetails[index];

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            'Invoice Details',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Invoice: ${invoice['invSerial'] ?? 'N/A'}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 12),
                if (details != null) ...[
                  _buildDetailRow(
                    'Delivery Date:',
                    DateFormat('yyyy-MM-dd').format(details['deliveryDate']),
                  ),
                  _buildDetailRow('Status:', details['status']),
                  if (details['message'] != null &&
                      details['message'].isNotEmpty)
                    _buildDetailRow('Message:', details['message']),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(width: 8),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    List<dynamic> invoices = widget.loadingSheet['invoices'] ?? [];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Loading Sheet: ${widget.loadingSheet['serialNo'] ?? 'N/A'}',
          style: const TextStyle(color: Colors.white),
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
      ),
      body: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Information
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Customer: ${widget.loadingSheet['cusName'] ?? 'N/A'}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('Date: ${widget.loadingSheet['invDate'] ?? 'N/A'}'),
                    Text(
                      'Bags: ${widget.loadingSheet['bags'] ?? '0'}, Boxes: ${widget.loadingSheet['boxes'] ?? '0'}',
                    ),
                  ],
                ),
              ),

              // Invoices Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Invoices:',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (_invoiceConfirmed.values.any((confirmed) => confirmed))
                      Text(
                        '${_invoiceConfirmed.values.where((confirmed) => confirmed).length}/${invoices.length} confirmed',
                        style: const TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              // Invoices List
              Expanded(
                child: invoices.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.receipt, size: 50, color: Colors.grey),
                            SizedBox(height: 16),
                            Text(
                              'No invoices found',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: invoices.length,
                        itemBuilder: (context, index) {
                          final invoice = invoices[index];
                          List<dynamic> items = invoice['items'] ?? [];
                          bool isExpanded = _selectedInvoiceIndex == index;
                          bool isConfirmed = _invoiceConfirmed[index] == true;
                          final details = _invoiceDetails[index];

                          return Card(
                            margin: const EdgeInsets.all(8),
                            elevation: 2,
                            child: Column(
                              children: [
                                // Invoice Header
                                ListTile(
                                  leading: Icon(
                                    Icons.receipt,
                                    color: isConfirmed
                                        ? Colors.green
                                        : Colors.blue,
                                  ),
                                  title: Text(
                                    'Invoice: ${invoice['invSerial'] ?? 'N/A'}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: isConfirmed
                                          ? Colors.green
                                          : Colors.black,
                                    ),
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text('Items: ${items.length}'),
                                      if (isConfirmed && details != null)
                                        Text(
                                          'Status: ${details['status']}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Colors.blue,
                                          ),
                                        ),
                                    ],
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (isConfirmed)
                                        IconButton(
                                          icon: const Icon(
                                            Icons.info,
                                            size: 20,
                                          ),
                                          onPressed: () =>
                                              _viewInvoiceDetails(index),
                                          color: Colors.blue,
                                        ),
                                      if (isConfirmed)
                                        const Icon(
                                          Icons.check_circle,
                                          color: Colors.green,
                                        ),
                                      Icon(
                                        isExpanded
                                            ? Icons.expand_less
                                            : Icons.expand_more,
                                        color: isConfirmed
                                            ? Colors.green
                                            : Colors.grey,
                                      ),
                                    ],
                                  ),
                                  onTap: () => _toggleInvoiceExpansion(index),
                                ),

                                // Expanded Items List - Only show confirm button if not confirmed
                                if (isExpanded && !isConfirmed)
                                  Padding(
                                    padding: const EdgeInsets.all(16.0),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        // Items List
                                        const Text(
                                          'Items:',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                        const SizedBox(height: 8),

                                        ...items.map(
                                          (item) => Card(
                                            margin: const EdgeInsets.symmetric(
                                              vertical: 4,
                                            ),
                                            color: Colors.grey[50],
                                            child: ListTile(
                                              dense: true,
                                              leading: const Icon(
                                                Icons.remove,
                                                size: 20,
                                                color: Color.fromARGB(
                                                  255,
                                                  0,
                                                  0,
                                                  0,
                                                ),
                                              ),
                                              title: Text(
                                                item['itemDes'] ?? 'N/A',
                                                style: const TextStyle(
                                                  color: Colors.black,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              subtitle: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    'Code: ${item['item'] ?? 'N/A'}',
                                                  ),
                                                  Text(
                                                    'Qty: ${item['itemQty'] ?? '0'}',
                                                  ),
                                                ],
                                              ),
                                              trailing: Text(
                                                '${item['case_txt'] != '0' ? 'Cases: ${item['case_txt']}' : 'Units: ${item['unit_txt']}'}',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),

                                        const SizedBox(height: 16),

                                        // Confirm Button (only show if not confirmed)
                                        SizedBox(
                                          width: double.infinity,
                                          child: ElevatedButton.icon(
                                            onPressed: _isSubmitting
                                                ? null
                                                : () => _showConfirmationDialog(
                                                    index,
                                                  ),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.green,
                                              foregroundColor: Colors.white,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    vertical: 12,
                                                  ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                            ),
                                            icon: const Icon(
                                              Icons.check_circle,
                                            ),
                                            label: _isSubmitting
                                                ? const SizedBox(
                                                    width: 20,
                                                    height: 20,
                                                    child: CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                      valueColor:
                                                          AlwaysStoppedAnimation<
                                                            Color
                                                          >(Colors.white),
                                                    ),
                                                  )
                                                : const Text(
                                                    'Confirm Invoice',
                                                    style: TextStyle(
                                                      fontSize: 16,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),

          // Loading Overlay
          if (_isSubmitting)
            Container(
              color: Colors.black54,
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }
}
