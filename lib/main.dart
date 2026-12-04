import 'package:flutter/material.dart';
import 'package:library_app/screens/splash_page.dart';

void main() {
  runApp(const libraryApp());
}

class libraryApp extends StatelessWidget {
  const libraryApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false, home: SplashPage());
  }
}
