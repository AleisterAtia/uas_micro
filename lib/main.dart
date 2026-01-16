import 'package:flutter/material.dart';
import 'pages/splash_screen.dart'; // Import file splash yang baru

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Cinema XXI',
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: Color(0xFFD4AF37),
      ),
      // Set SplashScreen sebagai halaman awal
      home: SplashScreen(),
    );
  }
}