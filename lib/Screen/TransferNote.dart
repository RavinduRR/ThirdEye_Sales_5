import 'dart:convert'; // Import this to use jsonEncode and jsonDecode

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:sales_5/Screen/InvoicePages/Transfer.dart';

class TransferNote extends StatefulWidget {
  const TransferNote({super.key});

  @override
  State<TransferNote> createState() => _TransferNoteState();
}

class _TransferNoteState extends State<TransferNote> {
  List<String> siteList = [];
  String? fromSite;
  String? toSite;
  bool _isLoading = true;
  final List<Map<String, dynamic>> _transferItems = [];
  final TextEditingController _memoController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchDefaultSite().then((defaultSite) {
      setState(() {
        fromSite = defaultSite; // Set the default site name
      });
    });
    _fetchSites(); // Fetch the list of sites for the dropdown
  }

  // Fetch the default site name from the API
  Future<String?> _fetchDefaultSite() async {
    const storage = FlutterSecureStorage();
    final token1 = await storage.read(key: 'token1');
    final token2 = await storage.read(key: 'token2');
    final username = await storage.read(key: 'username');
    final password = await storage.read(key: 'password');

    // Debug logs to check token values
    print("Token1: $token1");
    print("Token2: $token2");
    print("Username: $username");
    print("Password: $password");

    if (token1 == null || token2 == null) {
      print('Error: Tokens not found');
      return null;
    }

    try {
      final response = await http.post(
        Uri.parse('http://208.117.85.251/main_api/Api/users/login'),
        headers: {'api-key': token2, 'Content-Type': 'application/json'},
        body: jsonEncode({
          'tokenX': token1,
          'username': username,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final decodedResponse = jsonDecode(response.body);
        if (decodedResponse['userSite'] != null) {
          return decodedResponse['userSite']
              .toString(); // Return the default site name
        }
      } else {
        print("Failed to fetch default site: ${response.statusCode}");
        print("Response body: ${response.body}"); // Debugging
      }
    } catch (e) {
      print("Error fetching default site: $e");
    }
    return null;
  }

  // Fetch the list of sites from the API
  Future<void> _fetchSites() async {
    const storage = FlutterSecureStorage();
    final token1 = await storage.read(key: 'token1');
    final token2 = await storage.read(key: 'token2');

    if (token1 == null || token2 == null) {
      print('Error: Tokens not found');
      return;
    }

    try {
      final response = await http.post(
        Uri.parse('https://www.cloudaccountz.com/main_api/Api/invSerial'),
        //Uri.parse('http://208.117.85.251/main_api/Api/invSerial'),
        headers: {'api-key': token2, 'Content-Type': 'application/json'},
        body: jsonEncode({'tokenX': token1}),
      );

      print("API Response: ${response.body}"); // Debugging

      if (response.statusCode == 200) {
        final decodedResponse = jsonDecode(response.body);
        if (decodedResponse['invSerial'] != null &&
            decodedResponse['invSerial'][0]['siteList'] != null) {
          setState(() {
            siteList = List<String>.from(
              decodedResponse['invSerial'][0]['siteList'].map(
                (site) => site['siteName'].toString(),
              ),
            );
            _isLoading = false;
          });
        } else {
          print("Error: siteList not found");
          setState(() => _isLoading = false);
        }
      } else {
        print("Failed to fetch sites: ${response.statusCode}");
        setState(() => _isLoading = false);
      }
    } catch (e) {
      print("Error fetching sites: $e");
      setState(() => _isLoading = false);
    }
  }

  void _addTransferItem(Map<String, dynamic> newItem) {
    setState(() {
      _transferItems.add(newItem);
    });
  }

  // Save transfer note to the database
  Future<void> _saveTransferNote() async {
    if (fromSite == null || toSite == null || _transferItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all fields and add at least one item.'),
        ),
      );
      return;
    }

    const storage = FlutterSecureStorage();
    final token1 = await storage.read(key: 'token1');
    final token2 = await storage.read(key: 'token2');

    if (token1 == null || token2 == null) {
      print('Error: Tokens not found');
      return;
    }

    // Prepare the payload
    final payload = {
      "tokenX": token1,
      "date": DateTime.now().toIso8601String().split('T')[0], // Current date
      "username": "user1", // Replace with actual username if available
      "datetime": DateTime.now().toIso8601String(),
      "memo": _memoController.text,
      "formsite": fromSite,
      "tosite": toSite,
      "itemdata": _transferItems
          .map(
            (item) => {
              "itemCode": item['itemCode'],
              "itemName": item['itemName'],
              "itemQty": item['quantity'].toString(),
            },
          )
          .toList(),
    };

    try {
      final response = await http.post(
        Uri.parse(
          'http://www.cloudaccountz.com/main_api/Api/save_transferNote',
        ),

        //Uri.parse('http://208.117.85.251/main_api/Api/save_transferNote'),
        headers: {'Content-Type': 'application/json', 'api-key': token2},
        body: jsonEncode(payload),
      );

      if (response.statusCode == 200) {
        // Use the response as-is (without removing the prefix)
        String responseBody = response.body;

        // Print the response for debugging
        print("API Response: $responseBody");

        // Check if the response contains the success message
        if (responseBody.contains('"result":"success"')) {
          setState(() {
            _transferItems
                .clear(); // Clear the transfer items after successful save
          });

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Transfer note saved successfully!')),
          );

          // Navigate back to the previous screen after success
          Navigator.pop(context); // Navigate back to the previous screen
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Failed to sync transfer note. Error: ${response.body}',
              ),
            ),
          );
          print(
            'Failed to sync transfer note. Status code: ${response.statusCode}',
          );
          print('Response body: ${response.body}');
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Failed to sync transfer note. Status code: ${response.statusCode}',
            ),
          ),
        );
        print(
          'Failed to sync transfer note. Status code: ${response.statusCode}',
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('An error occurred: $e')));
      print('Exception during sync: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Transfer Note',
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
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'From-Site',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : DropdownButtonFormField<String>(
                      initialValue:
                          fromSite, // Default site name or user-selected site
                      items: siteList.map((site) {
                        return DropdownMenuItem(value: site, child: Text(site));
                      }).toList(),
                      onChanged: (value) => setState(
                        () => fromSite = value,
                      ), // Allow user to change the site
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                      ),
                    ),
              const SizedBox(height: 15),
              const Text(
                'To-Site',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : DropdownButtonFormField<String>(
                      initialValue: toSite,
                      items: siteList.map((site) {
                        return DropdownMenuItem(value: site, child: Text(site));
                      }).toList(),
                      onChanged: (value) => setState(() => toSite = value),
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                      ),
                    ),
              const SizedBox(height: 15),
              const Text('Memo', style: TextStyle(fontWeight: FontWeight.bold)),
              TextFormField(
                controller: _memoController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  //labelText: 'Memo',
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.lightGreen,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  minimumSize: const Size(double.infinity, 50),
                  foregroundColor: Colors.black,
                ),
                onPressed: () async {
                  final result = await showDialog<Map<String, dynamic>>(
                    context: context,
                    builder: (context) => const Transfer(),
                  );

                  if (result != null) {
                    _addTransferItem(result); // Corrected function call
                  }
                },
                child: const Text(
                  'Add Item',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Transferred Items:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _transferItems.length,
                itemBuilder: (context, index) {
                  final item = _transferItems[index];
                  return ListTile(
                    title: Text(item['itemName']),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [Text('Qty: ${item['quantity']}')],
                    ),
                  );
                },
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.yellow,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  minimumSize: const Size(double.infinity, 50),
                  foregroundColor: Colors.black,
                ),
                onPressed: _saveTransferNote,
                child: const Text('Save Transfer Note'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
