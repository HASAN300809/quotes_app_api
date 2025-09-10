import 'package:flutter/material.dart';
import 'package:quotes_frontend/quotes_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quotes',
      theme: ThemeData(
        primaryColor: Color(0xFF007BFF),
      ),
      home: HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  final String baseUrl = 'http://127.0.0.1:8000/api';

  @override
  Widget build(BuildContext context) {
    return QuotesPage(baseUrl: baseUrl);
  }
}