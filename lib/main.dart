import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() => runApp(const QuickNotesApp());

class QuickNotesApp extends StatelessWidget {
  const QuickNotesApp({super.key});
  @override Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Just Notes',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.blue),
      home: const HomeScreen(),
    );
  }
}
