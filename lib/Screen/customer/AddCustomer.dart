import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class AddCustomer extends StatefulWidget {
  const AddCustomer({super.key});

  @override
  State<AddCustomer> createState() => _AddCustomerState();
}

class _AddCustomerState extends State<AddCustomer> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _companyController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  List<String> _routes = [];
  String? _selectedRoute;

  String _currentLocation = 'Location not available';
  Position? _currentPosition;
  bool _isLoadingLocation = false;
  bool _locationSaved = false;
  final Map<String, dynamic> _currentsalesOrder = {};
  String _savedLocation = '';
  bool _isCompanyAutoFilled = false; // Track if company name was auto-filled

  @override
  void initState() {
    super.initState();
    _fetchRoutes();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _companyController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _autoFillCompanyName(String value) {
    if (_companyController.text.isEmpty || _isCompanyAutoFilled) {
      setState(() {
        _companyController.text = value;
        _isCompanyAutoFilled = true; // Mark as auto-filled
      });
    }
  }

  Future<void> _fetchRoutes() async {
    const storage = FlutterSecureStorage();
    final token1 = await storage.read(key: 'token1');
    final token2 = await storage.read(key: 'token2');

    if (token1 == null || token2 == null) {
      print('Error: Tokens not found');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Error: Tokens not found')));
      return;
    }

    try {
      final response = await http.post(
        Uri.parse('http://208.117.85.251/main_api/Api/invSerial2'),
        headers: {'api-key': token2, 'Content-Type': 'application/json'},
        body: jsonEncode({'tokenX': token1, 'invoiceData': {}}),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['result'] == 'success' && data['invSerial'].isNotEmpty) {
          setState(() {
            _routes = (data['invSerial'][0]['Route'] as List)
                .map((route) => route['route'] as String)
                .toList();
          });
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to fetch routes.')),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load routes: ${response.statusCode}'),
          ),
        );
      }
    } catch (e) {
      print('Error fetching routes: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error fetching routes: $e')));
    }
  }

  Future<void> _saveCustomer() async {
    const storage = FlutterSecureStorage();
    final token1 = await storage.read(key: 'token1');
    final token2 = await storage.read(key: 'token2');
    final username = await storage.read(key: 'username');

    if (token1 == null || token2 == null) {
      print('Error: Tokens not found');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Tokens not found')));
      return;
    }

    if (username == null) {
      print('Error: User not logged in');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('User not logged in')));
      return;
    }

    if (_formKey.currentState!.validate()) {
      if (!_locationSaved) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please save location first')),
        );
        return;
      }

      final customerData = {
        "tokenX": token1,
        "api-key": token2,
        "cusdata": [
          {
            "cusName": _nameController.text,
            "companyName": _companyController.text,
            "phone": _phoneController.text,
            "address": _addressController.text,
            "rep": username,
            "route": _selectedRoute,
            "location": _savedLocation,
            "latitude": _currentPosition?.latitude.toString(),
            "longitude": _currentPosition?.longitude.toString(),
          },
        ],
      };

      print('----- DATA BEING SENT TO SERVER -----');
      print('Customer Name: ${_nameController.text}');
      print('Company Name: ${_companyController.text}');
      print('Phone: ${_phoneController.text}');
      print('Address: ${_addressController.text}');
      print('Rep: $username');
      print('Route: $_selectedRoute');
      print('Location: $_savedLocation');
      print('Latitude: ${_currentPosition?.latitude}');
      print('Longitude: ${_currentPosition?.longitude}');
      print('Full JSON payload:');
      print(jsonEncode(customerData));
      print('-------------------------------------');

      try {
        final response = await http.post(
          Uri.parse('http://208.117.85.251/main_api/Api/saveCustomerData'),
          headers: {'Content-Type': 'application/json', 'api-key': token2},
          body: jsonEncode(customerData),
        );

        if (response.statusCode == 200) {
          String cleanedResponse = response.body;
          if (cleanedResponse.contains('{')) {
            cleanedResponse = cleanedResponse.substring(
              cleanedResponse.indexOf('{'),
            );
          }

          final responseData = json.decode(cleanedResponse);

          if (responseData['result'] == 'success') {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Customer data saved successfully')),
            );
            Future.delayed(const Duration(milliseconds: 1500), () {
              Navigator.of(context).pop(true);
            });
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Failed to save: ${responseData['message'] ?? 'Unknown error'}',
                ),
              ),
            );
          }
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Failed to save customer data: ${response.statusCode}',
              ),
            ),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
      }
    }
  }

  void _clearForm() {
    _nameController.clear();
    _companyController.clear();
    _phoneController.clear();
    _addressController.clear();
    setState(() {
      _selectedRoute = null;
      _locationSaved = false;
      _savedLocation = '';
      _currentLocation = 'Location not available';
      _currentPosition = null;
      _isCompanyAutoFilled = false; // Reset the flag
    });
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoadingLocation = true;
      _locationSaved = false;
    });

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _currentLocation = 'Location services are disabled';
          _isLoadingLocation = false;
        });
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _currentLocation = 'Location permissions are denied';
            _isLoadingLocation = false;
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _currentLocation = 'Location permissions are permanently denied';
          _isLoadingLocation = false;
        });
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _currentPosition = position;
        _currentLocation =
            'Latitude: ${position.latitude.toStringAsFixed(6)}, Longitude: ${position.longitude.toStringAsFixed(6)}';
        _savedLocation = _currentLocation;
        _locationSaved = true;
        _isLoadingLocation = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Location saved successfully'),
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      setState(() {
        _currentLocation = 'Error getting location: ${e.toString()}';
        _isLoadingLocation = false;
      });
    }
  }

  Future<void> _openMap() async {
    if (_currentPosition == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No location available. Please check location first.'),
        ),
      );
      return;
    }

    final String googleMapsUrl =
        "https://www.google.com/maps/search/?api=1&query=${_currentPosition!.latitude},${_currentPosition!.longitude}";
    final String geoUrl =
        "geo:${_currentPosition!.latitude},${_currentPosition!.longitude}";

    try {
      if (await canLaunch(googleMapsUrl)) {
        await launch(googleMapsUrl);
      } else if (await canLaunch(geoUrl)) {
        await launch(geoUrl);
      } else {
        final String fallbackUrl =
            "https://www.google.com/maps?q=${_currentPosition!.latitude},${_currentPosition!.longitude}";
        if (await canLaunch(fallbackUrl)) {
          await launch(fallbackUrl);
        } else {
          throw 'No maps application available';
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to open maps: ${e.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Add Customer',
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
        elevation: 5,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'Customer Name',
                  ),
                  validator: (value) => value == null || value.isEmpty
                      ? 'Please enter a Customer Name'
                      : null,
                  onChanged: (value) {
                    _autoFillCompanyName(value);
                  },
                ),
                const SizedBox(height: 15),
                TextFormField(
                  controller: _companyController,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'Company Name',
                  ),
                  validator: (value) => value == null || value.isEmpty
                      ? 'Please enter a Company Name'
                      : null,
                  onChanged: (value) {
                    // If user manually edits, mark as not auto-filled
                    if (value != _nameController.text) {
                      setState(() {
                        _isCompanyAutoFilled = false;
                      });
                    }
                  },
                ),
                const SizedBox(height: 15),
                TextFormField(
                  controller: _phoneController,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'Phone Number',
                  ),
                  keyboardType: TextInputType.phone,
                  validator: (value) => value == null || value.isEmpty
                      ? 'Please enter a Phone Number'
                      : null,
                ),
                const SizedBox(height: 15),
                TextFormField(
                  controller: _addressController,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'Address',
                  ),
                  validator: (value) => value == null || value.isEmpty
                      ? 'Please enter an Address'
                      : null,
                ),
                const SizedBox(height: 15),
                DropdownButtonFormField<String>(
                  initialValue: _selectedRoute,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'Select Route',
                  ),
                  items: _routes.map((String route) {
                    return DropdownMenuItem<String>(
                      value: route,
                      child: Text(route),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    setState(() {
                      _selectedRoute = newValue;
                    });
                  },
                  validator: (value) =>
                      value == null ? 'Please select a route' : null,
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 252, 252, 252),
                    padding: const EdgeInsets.symmetric(
                      vertical: 16,
                      horizontal: 18,
                    ),
                  ),
                  onPressed: _getCurrentLocation,
                  child: _isLoadingLocation
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Check & Save Location'),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _locationSaved
                            ? 'Saved Location: $_savedLocation'
                            : _currentLocation,
                        style: TextStyle(
                          fontSize: 16,
                          color: _locationSaved
                              ? Colors.green
                              : Colors.grey[700],
                        ),
                      ),
                    ),
                    if (_currentPosition != null) ...[
                      const SizedBox(width: 10),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          padding: const EdgeInsets.symmetric(
                            vertical: 8,
                            horizontal: 12,
                          ),
                        ),
                        onPressed: _openMap,
                        child: const Text('View Map'),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: _saveCustomer,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 180, 241, 111),
                    padding: const EdgeInsets.symmetric(
                      vertical: 16,
                      horizontal: 50,
                    ),
                  ),
                  child: const Text('Save'),
                ),
                const SizedBox(height: 10),
                TextButton(onPressed: _clearForm, child: const Text('Reset')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
