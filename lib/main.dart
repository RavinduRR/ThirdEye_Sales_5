import 'package:flutter/material.dart';
import 'package:sales_5/Screen/SplashScreen.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';

/// HttpOverrides that accepts all certificates (development ONLY)
class _DevHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    final client = super.createHttpClient(context);
    client.badCertificateCallback =
        (X509Certificate cert, String host, int port) => true;
    return client;
  }
}

void main() {
  if (!kReleaseMode) {
    HttpOverrides.global = _DevHttpOverrides();
    debugPrint(
      '*** WARNING: SSL certificate verification is DISABLED (debug/dev only) ***',
    );
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ThirdEye.v5',
      theme: ThemeData(primarySwatch: Colors.blue),
      home:
          const SplashScreen(), // Start with SplashScreen to check login state
    );
  }
}

//A5vlqpGnZX
//Ravidu
//123
