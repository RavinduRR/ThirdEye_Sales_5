import 'package:flutter/material.dart';
import 'package:sales_5/Screen/InvoicePages/InvoiceItemSummery.dart';
import 'package:sales_5/Screen/InvoicePages/InvoiceSummery.dart';
import 'package:sales_5/Screen/SalesOrderPages/JobOrderItemSummary.dart';
import 'package:sales_5/Screen/SalesOrderPages/JobOrderSummary.dart';

class ReportPage extends StatelessWidget {
  const ReportPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Sample report data - replace with your actual data
    final List<Map<String, dynamic>> reports = [
      {'title': 'Invoice Summary'},
      {'title': 'Invoice Item Summary', 'date': '2023-10-07', 'type': 'Weekly'},
      {'title': 'Job Order Summary'},
      {'title': 'Job Order Item Summary'},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports', style: TextStyle(color: Colors.white)),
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
      body: ListView.builder(
        itemCount: reports.length,
        itemBuilder: (context, index) {
          final report = reports[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ListTile(
              leading: const Icon(
                Icons.description,
                size: 30,
                color: Color(0xFF0077b6),
              ),
              title: Text(report['title']),
              onTap: () {
                if (report['title'] == 'Invoice Item Summary') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const InvoiceItemSummery(),
                    ),
                  );
                }
                if (report['title'] == 'Invoice Summary') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const InvoiceSummery(),
                    ),
                  );
                }
                if (report['title'] == 'Job Order Summary') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const JobOrderSummary(),
                    ),
                  );
                }
                if (report['title'] == 'Job Order Item Summary') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const JobOrderItemSummary(),
                    ),
                  );
                }
              },
            ),
          );
        },
      ),
    );
  }
}
