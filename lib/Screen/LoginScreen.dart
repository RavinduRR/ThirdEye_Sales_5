// import 'dart:convert';

// import 'package:flutter/material.dart';
// import 'package:flutter_secure_storage/flutter_secure_storage.dart';
// import 'package:http/http.dart' as http;
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:teapp/Screen/HomeScreen.dart'; // Replace with your actual HomeScreen path

// class LoginScreen extends StatefulWidget {
//   const LoginScreen({Key? key}) : super(key: key);

//   @override
//   State<LoginScreen> createState() => _LoginScreenState();
// }

// class _LoginScreenState extends State<LoginScreen> {
//   final _formKey = GlobalKey<FormState>();
//   final TextEditingController usernameController = TextEditingController();
//   final TextEditingController passwordController = TextEditingController();

//   final storage = const FlutterSecureStorage(); // Initialize SecureStorage
//   String? savedToken; // Store the saved token

//   @override
//   void initState() {
//     super.initState();
//     _checkLoginStatus(); // Check login status on app launch
//     _loadSavedToken(); // Load saved token on app start
//   }

//   // Load saved token from secure storage
//   Future<void> _loadSavedToken() async {
//     savedToken = await storage.read(key: 'tokenKey');
//     setState(() {}); // Update the UI with the token
//   }

//   // Show dialog to input token key
//   Future<void> _showTokenDialog() async {
//     final tokenController = TextEditingController(text: savedToken);

//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           title: const Text('Enter Token Key'),
//           content: TextField(
//             controller: tokenController,
//             decoration: const InputDecoration(hintText: "Enter your token key"),
//           ),
//           actions: [
//             TextButton(
//               child: const Text('Cancel'),
//               onPressed: () {
//                 Navigator.of(context).pop();
//               },
//             ),
//             TextButton(
//               child: const Text('Save'),
//               onPressed: () async {
//                 if (tokenController.text.isNotEmpty) {
//                   // Save the new token key to secure storage
//                   await storage.write(key: 'tokenKey', value: tokenController.text);
//                   savedToken = tokenController.text; // Update the state with the new token
//                   setState(() {}); // Refresh UI
//                 }
//                 Navigator.of(context).pop();
//               },
//             ),
//           ],
//         );
//       },
//     );
//   }

//   // Check if user is already logged in
//   Future<void> _checkLoginStatus() async {
//     final prefs = await SharedPreferences.getInstance();
//     final bool? loggedIn = prefs.getBool('loggedIn');

//     if (loggedIn == true) {
//       // Navigate to home screen if logged in
//       Navigator.pushReplacement(
//         context,
//         MaterialPageRoute(builder: (context) => HomeScreen()),
//       );
//     }
//   }

//   Future<void> signIn(String username, String password) async {
//     if (savedToken == null || savedToken!.isEmpty) {
//       _showErrorSnackBar('Please enter a token key.');
//       return;
//     }

//     try {
//       final response = await http.post(
//         //Uri.parse('http://thirdeyeerp.com/main_api/Api/users/login'),
//         Uri.parse('https://www.cloudaccountz.com/main_api/Api/users/login'),
//         body: jsonEncode({
//           'username': username,
//           'password': password,
//           'tokenX': savedToken, // Use the saved token key
//         }),
//         headers: {
//           'Connection': 'keep-alive',
//           'Accept-Encoding': 'gzip,deflate,br',
//           'api-key': '$savedToken', // Pass the token in the headers
//           'Content-Type': 'application/json',
//         },
//       );

//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         final token2 = data['token'];

//         // Save token2 and login state
//         await storage.write(key: 'token1', value: savedToken);
//         await storage.write(key: 'token2', value: token2);

//         final prefs = await SharedPreferences.getInstance();
//         await prefs.setBool('loggedIn', true);

//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(builder: (context) => HomeScreen()),
//         );
//       } else {
//         final errorData = jsonDecode(response.body);
//         _showErrorSnackBar(
//             errorData['message'] ?? 'Login failed. Please check your credentials.');
//       }
//     } catch (e) {
//       _showErrorSnackBar('An error occurred. Please check your network connection and try again.');
//     }
//   }

//   void _showErrorSnackBar(String message) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(content: Text(message)),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final usernameField = TextFormField(
//       controller: usernameController,
//       textInputAction: TextInputAction.next,
//       decoration: InputDecoration(
//         prefixIcon: const Icon(Icons.person),
//         contentPadding: const EdgeInsets.fromLTRB(20, 15, 20, 15),
//         hintText: "User name",
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10),
//         ),
//       ),
//       validator: (value) {
//         if (value == null || value.isEmpty) {
//           return 'Please enter your username';
//         }
//         return null;
//       },
//     );

//     final passwordField = TextFormField(
//       controller: passwordController,
//       obscureText: true,
//       textInputAction: TextInputAction.done,
//       decoration: InputDecoration(
//         prefixIcon: const Icon(Icons.lock),
//         contentPadding: const EdgeInsets.fromLTRB(20, 15, 20, 15),
//         hintText: "Password",
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10),
//         ),
//       ),
//       validator: (value) {
//         if (value == null || value.isEmpty) {
//           return 'Please enter your password';
//         }
//         return null;
//       },
//     );

//     final loginButton = Material(
//       elevation: 5,
//       borderRadius: BorderRadius.circular(30),
//       color: const Color.fromARGB(255, 19, 238, 37),
//       child: MaterialButton(
//         padding: const EdgeInsets.fromLTRB(20, 15, 20, 15),
//         minWidth: MediaQuery.of(context).size.width,
//         onPressed: () {
//           if (_formKey.currentState!.validate()) {
//             signIn(usernameController.text, passwordController.text);
//           }
//         },
//         child: const Text(
//           "Login",
//           textAlign: TextAlign.center,
//           style: TextStyle(
//               fontSize: 20,
//               color: Color.fromARGB(255, 255, 255, 255),
//               fontWeight: FontWeight.bold),
//         ),
//       ),
//     );

//     return Scaffold(
//       backgroundColor: Colors.white,
//       appBar: AppBar(
//         // title: const Text("Login"),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.vpn_key),
//             onPressed: _showTokenDialog, // Show token dialog when clicked
//           ),
//         ],
//       ),
//       body: Center(
//         child: SingleChildScrollView(
//           child: Container(
//             color: Colors.white,
//             child: Padding(
//               padding: const EdgeInsets.all(36.0),
//               child: Form(
//                 key: _formKey,
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   crossAxisAlignment: CrossAxisAlignment.center,
//                   children: <Widget>[
//                     SizedBox(
//                       height: 200,
//                       child: Image.asset(
//                         "assets/Logo.png",
//                         fit: BoxFit.contain,
//                       ),
//                     ),
//                     const SizedBox(height: 30),
//                     usernameField,
//                     const SizedBox(height: 30),
//                     passwordField,
//                     const SizedBox(height: 35),
//                     loginButton,
//                     const SizedBox(height: 15),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:sales_5/Screen/HomeScreen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final storage = const FlutterSecureStorage(); // Initialize SecureStorage
  String? savedToken; // Store the saved token

  @override
  void initState() {
    super.initState();
    _checkLoginStatus(); // Check login status on app launch
    _loadSavedToken(); // Load saved token on app start
  }

  // Load saved token from secure storage
  Future<void> _loadSavedToken() async {
    savedToken = await storage.read(key: 'tokenKey');
    setState(() {}); // Update the UI with the token
  }

  // Show dialog to input token key
  Future<void> _showTokenDialog() async {
    final tokenController = TextEditingController(text: savedToken);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Enter Token Key'),
          content: TextField(
            controller: tokenController,
            decoration: const InputDecoration(hintText: "Enter your token key"),
          ),
          actions: [
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Save'),
              onPressed: () async {
                if (tokenController.text.isNotEmpty) {
                  // Save the new token key to secure storage
                  await storage.write(
                    key: 'tokenKey',
                    value: tokenController.text,
                  );
                  savedToken = tokenController
                      .text; // Update the state with the new token
                  setState(() {}); // Refresh UI
                }
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  // Check if user is already logged in
  Future<void> _checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final bool? loggedIn = prefs.getBool('loggedIn');

    if (loggedIn == true) {
      // Navigate to home screen if logged in
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    }
  }

  Future<void> signIn(String username, String password) async {
    if (savedToken == null || savedToken!.isEmpty) {
      _showErrorSnackBar('Please enter a token key.');
      return;
    }

    try {
      final response = await http.post(
        Uri.parse('https://208.117.85.251/main_api/Api/users/login'),
        //Uri.parse('http://208.117.85.251/main_api/Api/users/login'),
        body: jsonEncode({
          'username': username,
          'password': password,
          'tokenX': savedToken, // Use the saved token key
        }),
        headers: {
          'Connection': 'keep-alive',
          'Accept-Encoding': 'gzip,deflate,br',
          'api-key': '$savedToken', // Pass the token in the headers
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final token2 = data['token'];

        // Save token2 and login state
        await storage.write(key: 'token1', value: savedToken);
        await storage.write(key: 'token2', value: token2);
        await storage.write(key: 'username', value: username);
        await storage.write(key: 'password', value: password);

        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('loggedIn', true);

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      } else {
        final errorData = jsonDecode(response.body);
        _showErrorSnackBar(
          errorData['message'] ??
              'Login failed. Please check your credentials.',
        );
      }
    } catch (e) {
      _showErrorSnackBar(
        'An error occurred. Please check your network connection and try again.',
      );
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final usernameField = TextFormField(
      controller: usernameController,
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.person),
        contentPadding: const EdgeInsets.fromLTRB(20, 15, 20, 15),
        hintText: "User name",
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter your username';
        }
        return null;
      },
    );

    final passwordField = TextFormField(
      controller: passwordController,
      obscureText: true,
      textInputAction: TextInputAction.done,
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.lock),
        contentPadding: const EdgeInsets.fromLTRB(20, 15, 20, 15),
        hintText: "Password",
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter your password';
        }
        return null;
      },
    );

    final loginButton = Material(
      elevation: 5,
      borderRadius: BorderRadius.circular(30),
      color: const Color.fromARGB(255, 19, 238, 37),
      child: MaterialButton(
        padding: const EdgeInsets.fromLTRB(20, 15, 20, 15),
        minWidth: MediaQuery.of(context).size.width,
        onPressed: () {
          if (_formKey.currentState!.validate()) {
            signIn(usernameController.text, passwordController.text);
          }
        },
        child: const Text(
          "Login",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 20,
            color: Color.fromARGB(255, 255, 255, 255),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(".V5"),
        actions: [
          IconButton(
            icon: const Icon(Icons.vpn_key),
            onPressed: _showTokenDialog, // Show token dialog when clicked
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(36.0),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    SizedBox(
                      height: 200,
                      child: Image.asset(
                        "assets/Logo.png",
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(height: 30),
                    usernameField,
                    const SizedBox(height: 30),
                    passwordField,
                    const SizedBox(height: 35),
                    loginButton,
                    const SizedBox(height: 15),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
