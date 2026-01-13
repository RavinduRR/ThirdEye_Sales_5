import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:sales_5/Screen/CustomerPage.dart';
import 'package:sales_5/Screen/CustomerPaymentPage.dart';
import 'package:sales_5/Screen/Delivery(Return%20Item).dart';
import 'package:sales_5/Screen/ImportPage.dart';
import 'package:sales_5/Screen/InvoicePages/SavedInvoicesPage.dart';
import 'package:sales_5/Screen/LoadingSheets.dart';
import 'package:sales_5/Screen/LoginScreen.dart';
import 'package:sales_5/Screen/MyExpencev.dart';
import 'package:sales_5/Screen/ProductPage.dart';
import 'package:sales_5/Screen/ReportPage.dart';
import 'package:sales_5/Screen/ReturnValue.dart';
import 'package:sales_5/Screen/RoutePlan.dart';
import 'package:sales_5/Screen/SalesOrderPages/SavedSalesOrderPage.dart';
import 'package:sales_5/Screen/TransferNote.dart';
import 'package:sales_5/Screen/Unloading.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FlutterSecureStorage storage = const FlutterSecureStorage();
  String? username;

  @override
  void initState() {
    super.initState();
    _loadUserName();
  }

  Future<void> _loadUserName() async {
    String? storedUsername = await storage.read(key: 'username');
    setState(() {
      username = storedUsername ?? 'User';
    });
  }

  Future<void> _logout() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? savedInvoices = prefs.getString('savedInvoices');

    await prefs.clear();
    if (savedInvoices != null) {
      await prefs.setString('savedInvoices', savedInvoices);
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Logged out successfully')));

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  // Function to determine crossAxisCount based on screen width
  int _getCrossAxisCount(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600) {
      return 4; // Tablet/Desktop
    } else if (screenWidth > 400) {
      return 3; // Larger phones
    } else {
      return 2; // Small phones
    }
  }

  // Function to determine child aspect ratio based on screen size
  double _getChildAspectRatio(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600) {
      return 1.0; // Tablet/Desktop - square
    } else {
      return 1.2; // Phones - slightly rectangular
    }
  }

  @override
  Widget build(BuildContext context) {
    final crossAxisCount = _getCrossAxisCount(context);
    final childAspectRatio = _getChildAspectRatio(context);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF2a9d8f), Color(0xFF0077b6)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(20),
                    bottomRight: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 24,
                      backgroundColor: Colors.white,
                      child: Icon(Icons.person, color: Colors.black, size: 28),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Hi, ${username ?? 'User'} 👋',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return GridView.count(
                      crossAxisCount: crossAxisCount,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 15,
                      mainAxisSpacing: 15,
                      childAspectRatio: childAspectRatio,
                      children: [
                        _buildMenuItem(
                          Icons.import_export_rounded,
                          'Import',
                          const ImportPage(),
                          color: Colors.blue,
                          isImportant: true,
                        ),
                        _buildMenuItem(
                          Icons.compare_arrows_rounded,
                          'Transfer',
                          const TransferNote(),
                          color: Colors.orange,
                          isImportant: true,
                        ),
                        _buildMenuItem(
                          Icons.person_2,
                          'Customers',
                          const CustomerPage(),
                          color: Colors.purple,
                          isImportant: true,
                        ),
                        _buildMenuItem(
                          Icons.shopping_cart,
                          'Product',
                          const ProductPage(),
                          color: Colors.green,
                          isImportant: true,
                        ),
                        _buildMenuItem(
                          Icons.shopping_bag,
                          'Sales order',
                          const SavedSalesOrderPage(),
                          color: Colors.red,
                          isImportant: true,
                        ),
                        _buildMenuItem(
                          Icons.receipt_long,
                          'Invoice',
                          const SavedInvoicesPage(),
                          color: Colors.teal,
                          isImportant: true,
                        ),
                        _buildMenuItem(
                          Icons.abc,
                          'Loading Sheets',
                          const LoadingSheetsPage(),
                          color: Colors.amber,
                          isImportant: true,
                        ),
                        _buildMenuItem(
                          Icons.delivery_dining_outlined,
                          'Delivery',
                          DeliveryScreen(),
                          color: const Color.fromARGB(255, 75, 36, 4),
                          isImportant: true,
                        ),
                        _buildMenuItem(
                          Icons.repartition,
                          'Return Value',
                          const ReturnValue(),
                          color: const Color.fromARGB(255, 255, 68, 183),
                          isImportant: true,
                        ),
                        _buildMenuItem(
                          Icons.payments,
                          'Payment',
                          const CustomerPaymentPage(),
                          color: Colors.blueAccent,
                          isImportant: true,
                        ),
                        _buildMenuItem(
                          Icons.upload,
                          'Unloading',
                          const Unloading(),
                          color: Colors.brown,
                          isImportant: true,
                        ),
                        _buildMenuItem(
                          Icons.bar_chart,
                          'Report',
                          const ReportPage(),
                          color: const Color.fromARGB(255, 181, 63, 63),
                          isImportant: true,
                        ),
                        _buildMenuItem(
                          Icons.route,
                          'Route Plane',
                          const Routeplan(),
                          color: Colors.cyan,
                          isImportant: true,
                        ),
                        _buildMenuItem(
                          Icons.price_change,
                          'My Expencev',
                          const Myexpencev(),
                          color: Colors.amber,
                          isImportant: true,
                        ),
                        // _buildMenuItem(
                        //   Icons.person_add_alt_sharp,
                        //   ' Customer Stock',
                        //   CustomerStockPage(),
                        //   color: Colors.pink,
                        // ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2a9d8f),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 40,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _logout,
                    child: const Text(
                      'LOGOUT',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuItem(
    IconData icon,
    String title,
    Widget page, {
    Color color = Colors.blue,
    bool isImportant = false,
  }) {
    return InkWell(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (context) => page));
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(2, 4),
              spreadRadius: 1,
            ),
          ],
          border: isImportant
              ? Border.all(color: color.withOpacity(0.3), width: 2)
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 32, color: color),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isImportant ? FontWeight.bold : FontWeight.w600,
                  color: Colors.grey[800],
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
