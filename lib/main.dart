import 'package:flutter/material.dart';
import 'screens/pdf_list_screen.dart';

// Pdf with flutter helped by ChatGPT 1404/06/04
void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter PDF Offline',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: PdfListScreen(),
    );
  }
}
