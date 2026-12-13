
import 'package:flutter/material.dart';

void main() {
  runApp(const ChaloTogether());
}

class ChaloTogether extends StatelessWidget {
  const ChaloTogether({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ChaLo ToGeTheR',
      theme: ThemeData(
        colorSchemeSeed: Colors.teal,
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}


  
