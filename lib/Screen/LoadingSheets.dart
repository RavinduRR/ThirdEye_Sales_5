import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class LoadingSheetsPage extends StatefulWidget {
  const LoadingSheetsPage({super.key});

  @override
  _LoadingSheetsPageState createState() => _LoadingSheetsPageState();
}

class _LoadingSheetsPageState extends State<LoadingSheetsPage>
    with SingleTickerProviderStateMixin {
  final storage = const FlutterSecureStorage();
  late TabController _tabController;

  // For Create Tab
  List<dynamic> _repList = [];
  List<dynamic> _invoiceList = [];
  List<String> _selectedReps = [];
  List<String> _selectedInvoices = [];
  bool _isLoading = true;
  bool _isCreating = false;
  String? _errorMessage;
  String _loadingSheetNo = '';

  // Search Controllers
  final TextEditingController _repSearchController = TextEditingController();
  final TextEditingController _invoiceSearchController =
      TextEditingController();

  // For Created Sheets Tab
  List<dynamic> _createdSheets = [];
  bool _isLoadingCreatedSheets = false;
  String? _createdSheetsError;
  final TextEditingController _createdSheetsSearchController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadLoadingSheetData();

    // Add listeners for search controllers
    _repSearchController.addListener(() => setState(() {}));
    _invoiceSearchController.addListener(() => setState(() {}));
    _createdSheetsSearchController.addListener(() => setState(() {}));

    // Add tab listener to load created sheets when tab is selected
    _tabController.addListener(_handleTabChange);
  }

  void _handleTabChange() {
    if (_tabController.index == 1 && _createdSheets.isEmpty) {
      _loadCreatedSheets();
    }
  }

  @override
  void dispose() {
    _repSearchController.dispose();
    _invoiceSearchController.dispose();
    _createdSheetsSearchController.dispose();
    _tabController.removeListener(_handleTabChange);
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadLoadingSheetData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final token1 = await storage.read(key: 'token1');
      final token2 = await storage.read(key: 'token2');

      if (token1 == null || token2 == null) {
        throw Exception('Tokens not found. Please log in.');
      }

      final response = await http.post(
        Uri.parse('https://208.117.85.251/main_api/Api/createLoadingSheets'),
        headers: {'api-key': token2, 'Content-Type': 'application/json'},
        body: jsonEncode({'tokenX': token1}),
      );

      if (response.statusCode == 200) {
        final decodedResponse = jsonDecode(response.body);

        if (decodedResponse is Map<String, dynamic> &&
            decodedResponse['result'] == 'success') {
          final loadingSheets = decodedResponse['LoadingSheets'];

          setState(() {
            _loadingSheetNo = loadingSheets['LoadingSheetNo'] ?? '';
            _repList = loadingSheets['repList'] ?? [];
            _invoiceList = loadingSheets['invoiceList'] ?? [];
            _isLoading = false;
          });
        } else {
          throw Exception(
            'Failed to load loading sheet data: ${decodedResponse['message']}',
          );
        }
      } else {
        throw Exception(
          'Failed to load data. Status code: ${response.statusCode}',
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Failed to load data: ${e.toString()}';
      });
    }
  }

  Future<void> _loadCreatedSheets() async {
    setState(() {
      _isLoadingCreatedSheets = true;
      _createdSheetsError = null;
    });

    try {
      final token1 = await storage.read(key: 'token1');
      final token2 = await storage.read(key: 'token2');

      if (token1 == null || token2 == null) {
        throw Exception('Tokens not found. Please log in.');
      }

      final response = await http.post(
        Uri.parse('https://208.117.85.251/main_api/Api/viewLoadingSheets'),
        headers: {'api-key': token2, 'Content-Type': 'application/json'},
        body: jsonEncode({'tokenX': token1}),
      );

      if (response.statusCode == 200) {
        final decodedResponse = jsonDecode(response.body);

        if (decodedResponse is Map<String, dynamic> &&
            decodedResponse['result'] == 'success') {
          setState(() {
            _createdSheets = decodedResponse['LoadingSheets'] ?? [];
            _isLoadingCreatedSheets = false;
          });
        } else {
          throw Exception(
            'Failed to load created sheets: ${decodedResponse['message']}',
          );
        }
      } else {
        throw Exception(
          'Failed to load created sheets. Status code: ${response.statusCode}',
        );
      }
    } catch (e) {
      setState(() {
        _isLoadingCreatedSheets = false;
        _createdSheetsError = 'Failed to load created sheets: ${e.toString()}';
      });
    }
  }

  void _toggleRepSelection(String repName) {
    setState(() {
      if (_selectedReps.contains(repName)) {
        _selectedReps.remove(repName);
      } else {
        _selectedReps.add(repName);
      }
    });
  }

  void _toggleInvoiceSelection(String serialNo) {
    setState(() {
      if (_selectedInvoices.contains(serialNo)) {
        _selectedInvoices.remove(serialNo);
      } else {
        _selectedInvoices.add(serialNo);
      }
    });
  }

  void _selectAllInvoices() {
    setState(() {
      _selectedInvoices = _invoiceList
          .map((invoice) => invoice['serialNo'].toString())
          .toList();
    });
  }

  void _clearAllInvoices() {
    setState(() {
      _selectedInvoices.clear();
    });
  }

  Future<void> _createLoadingSheet() async {
    if (_selectedReps.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one representative'),
        ),
      );
      return;
    }

    if (_selectedInvoices.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one invoice')),
      );
      return;
    }

    setState(() {
      _isCreating = true;
    });

    try {
      final token1 = await storage.read(key: 'token1');
      final token2 = await storage.read(key: 'token2');

      if (token1 == null || token2 == null) {
        throw Exception('Tokens not found. Please log in.');
      }

      // Calculate totals
      int totalBags = 0;
      int totalBoxes = 0;
      final List<Map<String, dynamic>> invCheck = [];

      for (final serialNo in _selectedInvoices) {
        final invoice = _invoiceList.firstWhere(
          (inv) => inv['serialNo']?.toString() == serialNo,
          orElse: () => {},
        );

        if (invoice.isNotEmpty) {
          final bags =
              int.tryParse(invoice['bags_count']?.toString() ?? '0') ?? 0;
          final boxes =
              int.tryParse(invoice['boxes_count']?.toString() ?? '0') ?? 0;

          totalBags += bags;
          totalBoxes += boxes;

          invCheck.add({
            "invDate": invoice['date']?.toString() ?? '',
            "invSerial": serialNo,
            "cusName": invoice['cusName']?.toString() ?? '',
            "bags": bags.toStringAsFixed(2),
            "boxes": boxes.toStringAsFixed(2),
          });
        }
      }

      // Prepare the data for API
      final currentDate = DateTime.now().toIso8601String().split('T')[0];

      final requestData = {
        "tokenX": token1,
        "loadingSheetData": [
          {
            "date": currentDate,
            "totBags": totalBags.toString(),
            "totBoxes": totalBoxes.toString(),
            "totInvoices": _selectedInvoices.length.toString(),
            "collectionOfficer": _selectedReps,
            "currentDate": currentDate,
            "invCheck": invCheck,
          },
        ],
      };

      // Print the data to terminal
      print('=== SENDING DATA TO API ===');
      print(jsonEncode(requestData));
      print('==========================');

      final response = await http.post(
        Uri.parse('https://208.117.85.251/main_api/Api/saveCretedLoadingSheet'),
        headers: {'api-key': token2, 'Content-Type': 'application/json'},
        body: jsonEncode(requestData),
      );

      // Print API response
      print('=== API RESPONSE ===');
      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      print('===================');

      if (response.statusCode == 200) {
        final decodedResponse = jsonDecode(response.body);

        if (decodedResponse is Map<String, dynamic> &&
            decodedResponse['result'] == 'success') {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                decodedResponse['message'] ??
                    'Loading sheet created successfully!',
              ),
              backgroundColor: Colors.green,
            ),
          );

          // Reset selections after successful creation
          setState(() {
            _selectedReps.clear();
            _selectedInvoices.clear();
          });

          // Reload data to get updated information
          await _loadLoadingSheetData();
          // Also reload created sheets to show the new one
          await _loadCreatedSheets();
        } else {
          throw Exception(
            decodedResponse['message'] ?? 'Failed to create loading sheet',
          );
        }
      } else {
        throw Exception(
          'Failed to create loading sheet. Status code: ${response.statusCode}',
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to create loading sheet: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isCreating = false;
      });
    }
  }

  Widget _buildCreateTab() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: Colors.red),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadLoadingSheetData,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    // Filtered lists for search
    final filteredRepList = _repList.where((rep) {
      final repName = rep['repName']?.toString().toLowerCase() ?? '';
      final searchQuery = _repSearchController.text.toLowerCase();
      return repName.contains(searchQuery);
    }).toList();

    final filteredInvoiceList = _invoiceList.where((invoice) {
      final customerName = invoice['cusName']?.toString().toLowerCase() ?? '';
      final invoiceNo = invoice['serialNo']?.toString().toLowerCase() ?? '';
      final searchQuery = _invoiceSearchController.text.toLowerCase();
      return customerName.contains(searchQuery) ||
          invoiceNo.contains(searchQuery);
    }).toList();

    return Stack(
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Loading Sheet Info
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Loading Sheet No: $_loadingSheetNo',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text('Available Representatives: ${_repList.length}'),
                      Text('Available Invoices: ${_invoiceList.length}'),
                      if (_selectedReps.isNotEmpty ||
                          _selectedInvoices.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Selected: ${_selectedReps.length} reps, ${_selectedInvoices.length} invoices',
                          style: const TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Representatives Selection - Custom Expandable List
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Select Representatives',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Selected: ${_selectedReps.length}',
                        style: const TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 12),

                      // Search Bar for Representatives
                      TextField(
                        controller: _repSearchController,
                        decoration: InputDecoration(
                          hintText: 'Search representatives...',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _repSearchController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    _repSearchController.clear();
                                    setState(() {});
                                  },
                                )
                              : null,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 12,
                            horizontal: 16,
                          ),
                        ),
                        onChanged: (value) => setState(() {}),
                      ),
                      const SizedBox(height: 12),

                      // Search results info
                      if (_repSearchController.text.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${filteredRepList.length} representative(s) found',
                                style: const TextStyle(
                                  color: Colors.blue,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  _repSearchController.clear();
                                  setState(() {});
                                },
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  minimumSize: Size.zero,
                                ),
                                child: const Text(
                                  'Clear search',
                                  style: TextStyle(
                                    color: Colors.blue,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                      // Expandable Representatives List
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: ExpansionTile(
                          title: const Text(
                            'Tap to view representatives',
                            style: TextStyle(fontSize: 14),
                          ),
                          initiallyExpanded: true,
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              child: Column(
                                children: [
                                  // Representatives List
                                  Container(
                                    constraints: const BoxConstraints(
                                      maxHeight: 200,
                                    ),
                                    child: filteredRepList.isEmpty
                                        ? const Padding(
                                            padding: EdgeInsets.all(16),
                                            child: Text(
                                              'No representatives found',
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                color: Colors.grey,
                                              ),
                                            ),
                                          )
                                        : ListView.builder(
                                            shrinkWrap: true,
                                            itemCount: filteredRepList.length,
                                            itemBuilder: (context, index) {
                                              final rep =
                                                  filteredRepList[index];
                                              final repName =
                                                  rep['repName']?.toString() ??
                                                  'Unknown';
                                              final isSelected = _selectedReps
                                                  .contains(repName);

                                              return Container(
                                                margin: const EdgeInsets.only(
                                                  bottom: 4,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: isSelected
                                                      ? Colors.blue.withOpacity(
                                                          0.1,
                                                        )
                                                      : Colors.transparent,
                                                  borderRadius:
                                                      BorderRadius.circular(4),
                                                ),
                                                child: ListTile(
                                                  dense: true,
                                                  leading: Checkbox(
                                                    value: isSelected,
                                                    onChanged: (value) =>
                                                        _toggleRepSelection(
                                                          repName,
                                                        ),
                                                  ),
                                                  title: Text(
                                                    repName.isEmpty
                                                        ? 'Empty'
                                                        : repName,
                                                    style: TextStyle(
                                                      color: isSelected
                                                          ? Colors.blue
                                                          : Colors.black,
                                                      fontWeight: isSelected
                                                          ? FontWeight.bold
                                                          : FontWeight.normal,
                                                    ),
                                                  ),
                                                  onTap: () =>
                                                      _toggleRepSelection(
                                                        repName,
                                                      ),
                                                ),
                                              );
                                            },
                                          ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 8),

                      // Selected Reps Chips - Always visible
                      if (_selectedReps.isNotEmpty) ...[
                        const Text(
                          'Selected Representatives:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _selectedReps.map((repName) {
                            return Chip(
                              label: Text(repName),
                              onDeleted: () => _toggleRepSelection(repName),
                              backgroundColor: Colors.blue.withOpacity(0.1),
                              deleteIconColor: Colors.blue,
                            );
                          }).toList(),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Invoices Selection
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            'Select Invoices',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            'Selected: ${_selectedInvoices.length}',
                            style: const TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Search Bar for Invoices
                      TextField(
                        controller: _invoiceSearchController,
                        decoration: InputDecoration(
                          hintText: 'Search by customer name or invoice no...',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _invoiceSearchController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    _invoiceSearchController.clear();
                                    setState(() {});
                                  },
                                )
                              : null,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 12,
                            horizontal: 16,
                          ),
                        ),
                        onChanged: (value) => setState(() {}),
                      ),
                      const SizedBox(height: 12),

                      // Search results info
                      if (_invoiceSearchController.text.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${filteredInvoiceList.length} invoice(s) found',
                                style: const TextStyle(
                                  color: Colors.blue,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  _invoiceSearchController.clear();
                                  setState(() {});
                                },
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  minimumSize: Size.zero,
                                ),
                                child: const Text(
                                  'Clear search',
                                  style: TextStyle(
                                    color: Colors.blue,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                      // Invoices List
                      const Text(
                        'Available Invoices:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),

              // Invoices List (outside the card for better scrolling)
              filteredInvoiceList.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'No invoices found',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey, fontSize: 16),
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filteredInvoiceList.length,
                      itemBuilder: (context, index) {
                        final invoice = filteredInvoiceList[index];
                        final serialNo = invoice['serialNo']?.toString() ?? '';
                        final isSelected = _selectedInvoices.contains(serialNo);

                        return Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 0,
                            vertical: 4,
                          ),
                          color: isSelected
                              ? Colors.blue.withOpacity(0.1)
                              : null,
                          child: InkWell(
                            onTap: () => _toggleInvoiceSelection(serialNo),
                            child: ListTile(
                              leading: Checkbox(
                                value: isSelected,
                                onChanged: (value) =>
                                    _toggleInvoiceSelection(serialNo),
                              ),
                              title: Text(
                                invoice['cusName']?.toString() ??
                                    'Unknown Customer',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Serial: $serialNo'),
                                  Text('Date: ${invoice['date'] ?? ''}'),
                                  Text('Route: ${invoice['route'] ?? ''}'),
                                  Text('Buyer: ${invoice['buyer'] ?? ''}'),
                                  Text(
                                    'Amount: LKR ${invoice['totalAmount4'] ?? ''}',
                                  ),
                                  Text(
                                    'Bags: ${invoice['bags_count'] ?? '0'}, Boxes: ${invoice['boxes_count'] ?? '0'}',
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),

              // Extra space at bottom for the fixed button
              const SizedBox(height: 80),
            ],
          ),
        ),

        // Fixed Bottom Button
        Positioned(
          left: 16,
          right: 16,
          bottom: 16,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: ElevatedButton(
              onPressed: _isCreating ? null : _createLoadingSheet,
              style: ElevatedButton.styleFrom(
                backgroundColor: _isCreating ? Colors.grey : Colors.green,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: _isCreating
                  ? const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        ),
                        SizedBox(width: 12),
                        Text(
                          'CREATING...',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    )
                  : const Text(
                      'CREATE LOADING SHEET',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCreatedSheetsTab() {
    // Filter created sheets based on search
    final filteredSheets = _createdSheets.where((sheet) {
      final searchQuery = _createdSheetsSearchController.text.toLowerCase();
      if (searchQuery.isEmpty) return true;

      final serialNo = sheet['serialNo']?.toString().toLowerCase() ?? '';
      final invoices = sheet['invoices'] as List<dynamic>? ?? [];

      // Search in serial number or any customer name in invoices
      if (serialNo.contains(searchQuery)) return true;

      for (final invoice in invoices) {
        final customerName = invoice['cusName']?.toString().toLowerCase() ?? '';
        if (customerName.contains(searchQuery)) return true;
      }

      return false;
    }).toList();

    return Column(
      children: [
        // Search Bar
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _createdSheetsSearchController,
            decoration: InputDecoration(
              hintText: 'Search by loading sheet no or customer name...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _createdSheetsSearchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _createdSheetsSearchController.clear();
                        setState(() {});
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              contentPadding: const EdgeInsets.symmetric(
                vertical: 12,
                horizontal: 16,
              ),
            ),
            onChanged: (value) => setState(() {}),
          ),
        ),

        // Search results info
        if (_createdSheetsSearchController.text.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${filteredSheets.length} loading sheet(s) found',
                  style: const TextStyle(
                    color: Colors.blue,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    _createdSheetsSearchController.clear();
                    setState(() {});
                  },
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                  ),
                  child: const Text(
                    'Clear search',
                    style: TextStyle(color: Colors.blue, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),

        // Loading Indicator or Error Message
        if (_isLoadingCreatedSheets)
          const Expanded(child: Center(child: CircularProgressIndicator()))
        else if (_createdSheetsError != null)
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _createdSheetsError!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16, color: Colors.red),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadCreatedSheets,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          )
        else if (filteredSheets.isEmpty)
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.receipt_long, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(
                    _createdSheetsSearchController.text.isEmpty
                        ? 'No loading sheets created yet'
                        : 'No loading sheets found',
                    style: const TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  if (_createdSheetsSearchController.text.isEmpty)
                    const Text(
                      'Create your first loading sheet in the "Create Sheet" tab',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                ],
              ),
            ),
          )
        else
          // Loading Sheets List
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadCreatedSheets,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: filteredSheets.length,
                itemBuilder: (context, index) {
                  final sheet = filteredSheets[index];
                  final serialNo = sheet['serialNo']?.toString() ?? 'N/A';
                  final bags = sheet['bags']?.toString() ?? '0';
                  final boxes = sheet['boxes']?.toString() ?? '0';
                  final invoices = sheet['invoices'] as List<dynamic>? ?? [];
                  final totalInvoices = invoices.length;

                  return Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    elevation: 2,
                    child: ExpansionTile(
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.receipt_long,
                          color: Colors.blue.shade700,
                        ),
                      ),
                      title: Text(
                        serialNo,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(
                            '$totalInvoices invoice(s)',
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              _buildCountChip('$bags Bags', Icons.inventory),
                              const SizedBox(width: 8),
                              _buildCountChip('$boxes Boxes', Icons.add_box),
                            ],
                          ),
                        ],
                      ),
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Invoices in this loading sheet:',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: Colors.blue,
                                ),
                              ),
                              const SizedBox(height: 12),
                              ...invoices.map((invoice) {
                                final invSerial =
                                    invoice['invSerial']?.toString() ?? 'N/A';
                                final cusName =
                                    invoice['cusName']?.toString() ?? 'N/A';
                                final invDate =
                                    invoice['invDate']?.toString() ?? 'N/A';
                                final marketingOffice =
                                    invoice['marketing_office']?.toString();
                                final invAmount =
                                    invoice['invAmount']?.toString() ?? '0.00';
                                final items =
                                    invoice['items'] as List<dynamic>? ?? [];

                                return Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: Colors.grey.shade300,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      // Invoice Header
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              cusName,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 15,
                                              ),
                                            ),
                                          ),
                                          Text(
                                            'LKR $invAmount',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: Colors.green,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Invoice: $invSerial',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                      Text(
                                        'Date: $invDate • Rep: ${marketingOffice ?? 'N/A'}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                      const SizedBox(height: 8),

                                      // Items List
                                      if (items.isNotEmpty) ...[
                                        const Text(
                                          'Items:',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        ...items.map((item) {
                                          final itemDes =
                                              item['itemDes']?.toString() ?? '';
                                          final itemQty =
                                              item['itemQty']?.toString() ??
                                              '0';
                                          final rate =
                                              item['rate']?.toString() ??
                                              '0.00';
                                          final itemValue =
                                              item['itemValue']?.toString() ??
                                              '0.00';
                                          final batchNo =
                                              item['batchNo']?.toString() ?? '';

                                          return Padding(
                                            padding: const EdgeInsets.only(
                                              bottom: 4,
                                            ),
                                            child: Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    itemDes,
                                                    style: const TextStyle(
                                                      fontSize: 12,
                                                    ),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                                Text(
                                                  'Qty: $itemQty',
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.grey,
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                Text(
                                                  'LKR $itemValue',
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        }).toList(),
                                      ],
                                    ],
                                  ),
                                );
                              }).toList(),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildCountChip(String text, IconData icon) {
    return Chip(
      label: Text(text, style: const TextStyle(fontSize: 12)),
      avatar: Icon(icon, size: 16),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Loading Sheets',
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
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          if (_tabController.index == 1)
            IconButton(
              icon: const Icon(Icons.refresh, color: Colors.white),
              onPressed: _loadCreatedSheets,
            ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.add), text: 'Create Sheet'),
            Tab(icon: Icon(Icons.list), text: 'Created Sheets'),
          ],
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildCreateTab(), _buildCreatedSheetsTab()],
      ),
    );
  }
}
