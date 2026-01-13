import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class Myexpencev extends StatefulWidget {
  const Myexpencev({super.key});

  @override
  State<Myexpencev> createState() => _MyexpencevState();
}

class _MyexpencevState extends State<Myexpencev> {
  final FlutterSecureStorage storage = const FlutterSecureStorage();
  List<String> expenseAccounts = [];
  String? selectedAccount;
  bool isLoading = true;
  bool isSaving = false;
  String errorMessage = '';
  DateTime selectedDate = DateTime.now(); // Add date field

  // Form fields
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _memoController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _fetchExpenseAccounts();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _memoController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  Future<void> _fetchExpenseAccounts() async {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      final token2 = await storage.read(key: 'token2');
      final token1 = await storage.read(key: 'token1');

      if (token2 == null || token1 == null) {
        throw Exception('Tokens not found. Please log in.');
      }

      final response = await http.post(
        Uri.parse("https://208.117.85.251/main_api/Api/sendAppexpensesAcc"),
        headers: {"Content-Type": "application/json", "api-key": token2},
        body: jsonEncode({'tokenX': token1}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data["result"] == "success" && data["expensesAccount"] != null) {
          setState(() {
            expenseAccounts = List<String>.from(
              data["expensesAccount"].map((account) => account["subName2"]),
            );
          });
        } else {
          setState(() {
            errorMessage = "No expense accounts available";
          });
        }
      } else {
        setState(() {
          errorMessage = "Failed to load expense accounts";
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = "Error: $e";
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _saveExpense() async {
    if (_formKey.currentState!.validate()) {
      if (selectedAccount == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select an expense account')),
        );
        return;
      }

      setState(() {
        isSaving = true;
      });

      try {
        final token2 = await storage.read(key: 'token2');
        final token1 = await storage.read(key: 'token1');

        if (token2 == null || token1 == null) {
          throw Exception('Tokens not found. Please log in.');
        }

        // Format selected date in yyyy-MM-dd format
        final formattedDate =
            "${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}";

        // Prepare request body
        final requestBody = {
          "date": formattedDate,
          "amount": _amountController.text,
          "memo": _memoController.text,
          "account": selectedAccount,
          "tokenX": token1,
        };

        print("Saving expense with data: $requestBody");

        final response = await http.post(
          Uri.parse("https://208.117.85.251/main_api/Api/saveAppExpenses"),
          headers: {"Content-Type": "application/json", "api-key": token2},
          body: jsonEncode(requestBody),
        );

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);

          if (data["result"] == "success") {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Expense saved successfully')),
            );

            // Navigate to home page after successful save
            Navigator.pop(context);
          } else {
            throw Exception(
              "Failed to save expense: ${data["message"] ?? "Unknown error"}",
            );
          }
        } else {
          throw Exception("Server error: ${response.statusCode}");
        }
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error saving expense: $e')));
      } finally {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Expense Account',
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
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Select Expense Account:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),

              if (isLoading) const Center(child: CircularProgressIndicator()),

              if (!isLoading && errorMessage.isNotEmpty)
                Center(
                  child: Column(
                    children: [
                      Text(
                        errorMessage,
                        style: const TextStyle(color: Colors.red, fontSize: 16),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _fetchExpenseAccounts,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),

              if (!isLoading && expenseAccounts.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: selectedAccount,
                    hint: const Text('Select an expense account'),
                    underline: const SizedBox(), // Remove default underline
                    items: expenseAccounts.map((String account) {
                      return DropdownMenuItem<String>(
                        value: account,
                        child: Text(account),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        selectedAccount = newValue;
                      });
                    },
                  ),
                ),

              if (!isLoading && expenseAccounts.isEmpty && errorMessage.isEmpty)
                const Center(child: Text('No expense accounts available')),

              const SizedBox(height: 20),

              // Date Selection Field
              const Text(
                'Select Date:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: () => _selectDate(context),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}",
                        style: const TextStyle(fontSize: 16),
                      ),
                      const Icon(Icons.calendar_today, color: Colors.grey),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Amount Field
              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Amount',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  prefixText: 'Rs. ',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter an amount';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Memo Field (multiline)
              TextFormField(
                controller: _memoController,
                decoration: InputDecoration(
                  labelText: 'Memo',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignLabelWithHint: true,
                ),
                maxLines: 2,
                minLines: 2,
                textInputAction: TextInputAction.newline,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a memo';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Display selected account if any
              if (selectedAccount != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    'Selected Account: $selectedAccount',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isSaving ? null : _saveExpense,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: const Color(0xFF2a9d8f),
                  ),
                  child: isSaving
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          'Save Expense',
                          style: TextStyle(fontSize: 16, color: Colors.white),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _fetchExpenseAccounts,
        backgroundColor: const Color(0xFF2a9d8f),
        child: const Icon(Icons.refresh),
      ),
    );
  }
}
