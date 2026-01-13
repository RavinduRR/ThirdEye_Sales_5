// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:flutter_secure_storage/flutter_secure_storage.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// class Routeplan extends StatefulWidget {
//   const Routeplan({super.key});

//   @override
//   State<Routeplan> createState() => _RouteplanState();
// }

// class _RouteplanState extends State<Routeplan> {
//   final FlutterSecureStorage storage = const FlutterSecureStorage();
//   DateTime selectedDate = DateTime.now();
//   bool isLoading = false;
//   List<String> routes = [];
//   Set<int> completedRoutes = {}; // track completed route indexes

//   @override
//   void initState() {
//     super.initState();
//     _loadCompletedRoutes(); // load saved completed routes
//     _sendDateToApi(selectedDate); // load today’s data automatically
//   }

//   /// Load completed routes from SharedPreferences
//   Future<void> _loadCompletedRoutes() async {
//     final prefs = await SharedPreferences.getInstance();
//     final savedList =
//         prefs.getStringList("completed_routes_${_formatDate(selectedDate)}") ??
//         [];
//     setState(() {
//       completedRoutes = savedList.map(int.parse).toSet();
//     });
//   }

//   /// Save completed routes to SharedPreferences
//   Future<void> _saveCompletedRoutes() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setStringList(
//       "completed_routes_${_formatDate(selectedDate)}",
//       completedRoutes.map((e) => e.toString()).toList(),
//     );
//   }

//   Future<void> _pickDate() async {
//     final DateTime? picked = await showDatePicker(
//       context: context,
//       initialDate: selectedDate,
//       firstDate: DateTime(2022),
//       lastDate: DateTime(2100),
//     );
//     if (picked != null && picked != selectedDate) {
//       setState(() {
//         selectedDate = picked;
//         routes.clear();
//         completedRoutes.clear();
//       });
//       _loadCompletedRoutes(); // load saved marks for the new date
//       _sendDateToApi(picked);
//     }
//   }

//   Future<void> _sendDateToApi(DateTime date) async {
//     setState(() => isLoading = true);

//     try {
//       final token1 = await storage.read(key: 'token1');
//       final token2 = await storage.read(key: 'token2');

//       if (token1 == null || token2 == null) {
//         throw Exception('Tokens not found. Please log in.');
//       }

//       final response = await http.post(
//         Uri.parse("https://www.cloudaccountz.com/main_api/Api/viewRoute"),
//         headers: {"Content-Type": "application/json", "api-key": token2},
//         body: jsonEncode({
//           "dateVal": _formatDate(date), // yyyy-MM-dd
//           "tokenX": token1,
//         }),
//       );

//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);

//         if (data["result"] == "success" && data["routedata"] != null) {
//           setState(() {
//             routes = List<String>.from(
//               data["routedata"].map((r) => r["route"]),
//             );
//           });
//         } else {
//           setState(() {
//             routes = ["No data available"];
//           });
//         }
//       } else {
//         setState(() {
//           routes = ["No Route for selected date"];
//         });
//       }
//     } catch (e) {
//       setState(() {
//         routes = ["Error: $e"];
//       });
//     } finally {
//       setState(() => isLoading = false);
//     }
//   }

//   /// Toggle route completion
//   void _toggleRoute(int index) {
//     setState(() {
//       if (completedRoutes.contains(index)) {
//         completedRoutes.remove(index);
//       } else {
//         completedRoutes.add(index);
//       }
//       _saveCompletedRoutes(); // save after each toggle
//     });
//   }

//   String _formatDate(DateTime date) {
//     return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
//   }

//   @override
//   Widget build(BuildContext context) {
//     final formattedDate = _formatDate(selectedDate);

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Route Plan', style: TextStyle(color: Colors.white)),
//         flexibleSpace: Container(
//           decoration: const BoxDecoration(
//             gradient: LinearGradient(
//               colors: [Color(0xFF2a9d8f), Color(0xFF0077b6)],
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//             ),
//           ),
//         ),
//         elevation: 5,
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             Center(
//               child: ElevatedButton.icon(
//                 onPressed: _pickDate,
//                 icon: const Icon(Icons.calendar_today, color: Colors.white),
//                 label: const Text(
//                   "Select Date",
//                   style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
//                 ),
//                 style: ElevatedButton.styleFrom(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 24,
//                     vertical: 14,
//                   ),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(14),
//                   ),
//                   backgroundColor: const Color(0xFF2a9d8f),
//                   elevation: 6,
//                 ),
//               ),
//             ),
//             const SizedBox(height: 10),
//             Text(
//               "Selected Date: $formattedDate",
//               style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
//             ),
//             const SizedBox(height: 20),

//             if (isLoading) const CircularProgressIndicator(),

//             if (!isLoading && routes.isNotEmpty)
//               Expanded(
//                 child: ListView.builder(
//                   itemCount: routes.length,
//                   itemBuilder: (context, index) {
//                     final routeText = routes[index];
//                     final isCompleted = completedRoutes.contains(index);

//                     return GestureDetector(
//                       onTap: () => _toggleRoute(index),
//                       child: Card(
//                         color: isCompleted
//                             ? Colors.green.shade100
//                             : Colors.white,
//                         margin: const EdgeInsets.symmetric(vertical: 6),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         elevation: 3,
//                         child: ListTile(
//                           leading: Icon(
//                             isCompleted ? Icons.check_circle : Icons.route,
//                             color: isCompleted ? Colors.green : Colors.teal,
//                           ),
//                           title: Text(
//                             routeText,
//                             style: TextStyle(
//                               fontSize: 16,
//                               fontWeight: FontWeight.w500,
//                               decoration: isCompleted
//                                   ? TextDecoration.lineThrough
//                                   : TextDecoration.none,
//                             ),
//                           ),
//                           trailing: isCompleted
//                               ? const Icon(Icons.check, color: Colors.green)
//                               : null,
//                         ),
//                       ),
//                     );
//                   },
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }
// }
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class Routeplan extends StatefulWidget {
  const Routeplan({super.key});

  @override
  State<Routeplan> createState() => _RouteplanState();
}

class _RouteplanState extends State<Routeplan> {
  final FlutterSecureStorage storage = const FlutterSecureStorage();
  DateTime selectedDate = DateTime.now();
  bool isLoading = false;
  List<String> routes = [];
  Set<int> completedRoutes = {}; // track completed route indexes
  String errorMessage = ''; // Store error messages separately

  @override
  void initState() {
    super.initState();
    _loadCompletedRoutes(); // load saved completed routes
    _sendDateToApi(selectedDate); // load today's data automatically
  }

  /// Load completed routes from SharedPreferences
  Future<void> _loadCompletedRoutes() async {
    final prefs = await SharedPreferences.getInstance();
    final savedList =
        prefs.getStringList("completed_routes_${_formatDate(selectedDate)}") ??
        [];
    setState(() {
      completedRoutes = savedList.map(int.parse).toSet();
    });
  }

  /// Save completed routes to SharedPreferences
  Future<void> _saveCompletedRoutes() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      "completed_routes_${_formatDate(selectedDate)}",
      completedRoutes.map((e) => e.toString()).toList(),
    );
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2022),
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
        routes.clear();
        completedRoutes.clear();
        errorMessage = '';
      });
      _loadCompletedRoutes(); // load saved marks for the new date
      _sendDateToApi(picked);
    }
  }

  Future<void> _sendDateToApi(DateTime date) async {
    setState(() => isLoading = true);

    try {
      final token1 = await storage.read(key: 'token1');
      final token2 = await storage.read(key: 'token2');

      if (token1 == null || token2 == null) {
        throw Exception('Tokens not found. Please log in.');
      }

      final response = await http.post(
        Uri.parse("https://208.117.85.251/main_api/Api/viewRoute"),
        headers: {"Content-Type": "application/json", "api-key": token2},
        body: jsonEncode({
          "dateVal": _formatDate(date), // yyyy-MM-dd
          "tokenX": token1,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data["result"] == "success" && data["routedata"] != null) {
          setState(() {
            routes = List<String>.from(
              data["routedata"].map((r) => r["route"]),
            );
            errorMessage = '';
          });
        } else {
          setState(() {
            routes = [];
            errorMessage = "No routes available for selected date";
          });
        }
      } else {
        setState(() {
          routes = [];
          errorMessage = "No routes available for selected date";
        });
      }
    } catch (e) {
      setState(() {
        routes = [];
        errorMessage = "Error: $e";
      });
    } finally {
      setState(() => isLoading = false);
    }
  }

  /// Toggle route completion - Enhanced with visual feedback
  void _toggleRoute(int index) {
    setState(() {
      if (completedRoutes.contains(index)) {
        completedRoutes.remove(index);
        // Show unmark feedback
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Route "${routes[index]}" marked as incomplete'),
            duration: const Duration(seconds: 2),
          ),
        );
      } else {
        completedRoutes.add(index);
        // Show mark feedback
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Route "${routes[index]}" marked as completed! ✓'),
            duration: const Duration(seconds: 2),
          ),
        );
      }
      _saveCompletedRoutes(); // save after each toggle
    });
  }

  // Fetch customer list for a specific route
  Future<List<dynamic>> _fetchCustomersForRoute(String routeName) async {
    try {
      final token1 = await storage.read(key: 'token1');
      final token2 = await storage.read(key: 'token2');

      if (token1 == null || token2 == null) {
        throw Exception('Tokens not found. Please log in.');
      }

      // Print the route name to terminal
      print("Fetching customers for route: $routeName");
      print(
        "API Request: https://208.117.85.251/main_api/Api/viewRouteCustomers",
      );
      print(
        "Request Body: {\"routeName\": \"$routeName\", \"tokenX\": \"$token1\"}",
      );

      final response = await http.post(
        Uri.parse("https://208.117.85.251/main_api/Api/viewRouteCustomers"),
        headers: {"Content-Type": "application/json", "api-key": token2},
        body: jsonEncode({"routeName": routeName, "tokenX": token1}),
      );

      // Print the response status
      print("Response Status Code: ${response.statusCode}");
      print("Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data["result"] == "success" && data["routedata"] != null) {
          print("Successfully fetched ${data["routedata"].length} customers");
          return data["routedata"];
        } else {
          throw Exception("No customer data available");
        }
      } else {
        throw Exception("Failed to load customer data");
      }
    } catch (e) {
      print("Error fetching customers: $e");
      throw Exception("Error: $e");
    }
  }

  // Show customer list in a dialog
  void _showCustomerList(BuildContext context, String routeName) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
          backgroundColor: Colors.transparent,
          child: FutureBuilder<List<dynamic>>(
            future: _fetchCustomersForRoute(routeName),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text("Loading customers..."),
                    ],
                  ),
                );
              } else if (snapshot.hasError) {
                return Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error, color: Colors.red, size: 48),
                      const SizedBox(height: 16),
                      Text(
                        "Error: ${snapshot.error}",
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text("Close"),
                      ),
                    ],
                  ),
                );
              } else {
                final customers = snapshot.data!;
                return Container(
                  padding: const EdgeInsets.all(16),
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "Customers on $routeName",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      customers.isEmpty
                          ? const Padding(
                              padding: EdgeInsets.symmetric(vertical: 20),
                              child: Text("No customers found for this route"),
                            )
                          : Expanded(
                              child: ListView.builder(
                                shrinkWrap: true,
                                itemCount: customers.length,
                                itemBuilder: (context, index) {
                                  final customer = customers[index];
                                  return Card(
                                    margin: const EdgeInsets.symmetric(
                                      vertical: 4,
                                    ),
                                    child: ListTile(
                                      title: Text(
                                        customer["cusName"] ?? "Unknown",
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      subtitle: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "Code: ${customer["cusCode"] ?? "N/A"}",
                                          ),
                                          if (customer["phone"] != null &&
                                              customer["phone"].isNotEmpty)
                                            Text("Phone: ${customer["phone"]}"),
                                          if (customer["address"] != null &&
                                              customer["address"].isNotEmpty)
                                            Text(
                                              "Address: ${customer["address"]}",
                                            ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text("Close"),
                      ),
                    ],
                  ),
                );
              }
            },
          ),
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    final formattedDate = _formatDate(selectedDate);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Route Plan', style: TextStyle(color: Colors.white)),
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
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Center(
              child: ElevatedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_today, color: Colors.white),
                label: const Text(
                  "Select Date",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  backgroundColor: const Color(0xFF2a9d8f),
                  elevation: 6,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "Selected Date: $formattedDate",
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 20),

            if (isLoading) const CircularProgressIndicator(),

            if (!isLoading && errorMessage.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  errorMessage,
                  style: const TextStyle(fontSize: 16, color: Colors.red),
                  textAlign: TextAlign.center,
                ),
              ),

            if (!isLoading && routes.isNotEmpty)
              Expanded(
                child: ListView.builder(
                  itemCount: routes.length,
                  itemBuilder: (context, index) {
                    final routeText = routes[index];
                    final isCompleted = completedRoutes.contains(index);

                    return Card(
                      color: isCompleted ? Colors.green.shade100 : Colors.white,
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 3,
                      child: ListTile(
                        leading: IconButton(
                          icon: Icon(
                            isCompleted
                                ? Icons.check_circle
                                : Icons.circle_outlined,
                            color: isCompleted ? Colors.green : Colors.grey,
                            size: 28,
                          ),
                          onPressed: () => _toggleRoute(index),
                        ),
                        title: Text(
                          routeText,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            decoration: isCompleted
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                            color: isCompleted ? Colors.green : Colors.black,
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (isCompleted)
                              const Icon(
                                Icons.check,
                                color: Colors.green,
                                size: 20,
                              ),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: const Icon(
                                Icons.visibility,
                                color: Colors.blue,
                              ),
                              onPressed: () =>
                                  _showCustomerList(context, routeText),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
