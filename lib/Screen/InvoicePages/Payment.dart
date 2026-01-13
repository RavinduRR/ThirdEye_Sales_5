import 'package:flutter/material.dart';

class Payment extends StatefulWidget {
  final double totalPrice;
  final double totalReturn;
  final double totalDiscount;
  final double total;

  const Payment({
    super.key,
    required this.totalPrice,
    required this.totalReturn,
    required this.totalDiscount,
    required this.total,
  });

  @override
  _PaymentState createState() => _PaymentState();
}

class _PaymentState extends State<Payment> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _cashController;
  late TextEditingController _chequeController;
  late TextEditingController _chequeNoController;
  late TextEditingController _chequeDateController;
  late TextEditingController _chequeBankController;
  late TextEditingController _chequeBranchController;

  double _cash = 0.0; // Store cash entered by user
  double _cheque = 0.0; // Store cheque entered by user
  String _chequeNo = ''; // Store cheque number
  String _chequeDate = ''; // Store cheque date
  String _chequeBank = ''; // Store bank name
  String _chequeBranch = ''; // Store branch name

  @override
  void initState() {
    super.initState();
    _cashController = TextEditingController();
    _chequeController = TextEditingController();
    _chequeNoController = TextEditingController();
    _chequeDateController = TextEditingController();
    _chequeBankController = TextEditingController();
    _chequeBranchController = TextEditingController();
  }

  @override
  void dispose() {
    _cashController.dispose();
    _chequeController.dispose();
    _chequeNoController.dispose();
    _chequeDateController.dispose();
    _chequeBankController.dispose();
    _chequeBranchController.dispose();
    super.dispose();
  }

  double calculateFinalTotal() {
    return (widget.totalPrice - widget.totalReturn);
  }

  double calculateBalance() {
    double finalTotal = calculateFinalTotal();
    return finalTotal - _cash - _cheque;
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() {
        _chequeDate =
            "${picked.toLocal()}".split(' ')[0]; // Format as YYYY-MM-DD
        _chequeDateController.text = _chequeDate; // Update the TextFormField
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: AlertDialog(
        title: const Text('Payment'),
        content: Form(
          key: _formKey, // Wrap the fields in a Form widget for validation
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 20),

              // Display Total Price (after discount)
              buildSummaryRow('Total Price(-Discount):', widget.totalPrice),

              const SizedBox(height: 10),

              // Display Total Return
              buildSummaryRow('Total Return:', -widget.totalReturn),

              const SizedBox(height: 20),

              // Display Final Total after discount and return
              buildSummaryRow('Final Total:', calculateFinalTotal()),

              const SizedBox(height: 20),

              // Cash Input Field
              TextFormField(
                controller: _cashController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Cash',
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  setState(() {
                    _cash = double.tryParse(value) ?? 0.0;
                  });
                },
              ),

              const SizedBox(height: 10),

              // Cheque Input Field
              TextFormField(
                controller: _chequeController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Cheque',
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  setState(() {
                    _cheque = double.tryParse(value) ?? 0.0;
                  });
                },
              ),

              // Conditionally show cheque-related fields if cheque is entered
              Visibility(
                visible: _cheque > 0.0, // Show only if cheque is entered
                child: Column(
                  children: [
                    const SizedBox(height: 10),
                    // Cheque no Input Field
                    TextFormField(
                      controller: _chequeNoController,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: 'Cheque Number',
                      ),
                      keyboardType: TextInputType.number,
                      onChanged: (value) {
                        setState(() {
                          _chequeNo = value;
                        });
                      },
                    ),

                    const SizedBox(height: 10),
                    // Cheque date Input Field (read-only, only selectable via calendar)
                    TextFormField(
                      controller: _chequeDateController,
                      decoration: InputDecoration(
                        border: const OutlineInputBorder(),
                        labelText: 'Cheque Date',
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.calendar_today),
                          onPressed: () => _selectDate(context),
                        ),
                      ),
                      readOnly: true, // Disable manual typing
                      onTap: () => _selectDate(context), // Open calendar on tap
                    ),

                    const SizedBox(height: 10),
                    // Cheque bank Input Field
                    TextFormField(
                      controller: _chequeBankController,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: 'Bank',
                      ),
                      keyboardType: TextInputType.text,
                      onChanged: (value) {
                        setState(() {
                          _chequeBank = value;
                        });
                      },
                    ),

                    const SizedBox(height: 10),
                    // Cheque branch Input Field
                    TextFormField(
                      controller: _chequeBranchController,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: 'Branch',
                      ),
                      keyboardType: TextInputType.text,
                      onChanged: (value) {
                        setState(() {
                          _chequeBranch = value;
                        });
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              // Display Balance
              buildSummaryRow('Balance:', calculateBalance()),
            ],
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (_cash == 0.0 && _cheque == 0.0) {
                // Check if both cash and cheque are not entered
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Please enter either cash or cheque')),
                );
              } else if (_cheque > 0.0 &&
                  (_chequeNo.isEmpty ||
                      _chequeDate.isEmpty ||
                      _chequeBank.isEmpty ||
                      _chequeBranch.isEmpty)) {
                // Check if cheque is entered but cheque details are incomplete
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Please fill all cheque details')),
                );
              } else {
                // Pop the payment data
                Navigator.of(context).pop({
                  'cash': _cash,
                  'cheque': _cheque,
                  'chequeNo': _chequeNo,
                  'chequeDate': _chequeDate,
                  'chequeBank': _chequeBank,
                  'chequeBranch': _chequeBranch,
                  'balance': calculateBalance(),
                });
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  // Helper method to display the total values (Total Price/Total Return/Final Total/Balance)
  Widget buildSummaryRow(String label, double value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        Text(
          value.toStringAsFixed(2),
        ),
      ],
    );
  }
}
