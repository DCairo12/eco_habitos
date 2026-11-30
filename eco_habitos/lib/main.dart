import 'package:flutter/material.dart';
import 'screens/tela_lista.dart';

void main() {
  runApp(const EcoHabitosApp());
}

class EcoHabitosApp extends StatelessWidget {
  const EcoHabitosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EcoHábitos',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.green,
        useMaterial3: true,
      ),
      home: const TelaLista(),
    );
  }
}
