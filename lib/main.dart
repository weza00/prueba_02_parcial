import 'package:flutter/material.dart';
import 'screens/lista_mascotas_screen.dart';

void main() {
  // Ensure that plugin services are initialized, required for SQLite.
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MascotasApp());
}

class MascotasApp extends StatelessWidget {
  const MascotasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mascotas e Historial Médico',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          primary: Colors.teal.shade800,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.teal.shade800,
          foregroundColor: Colors.white,
        ),
      ),
      home: const ListaMascotasScreen(),
    );
  }
}
