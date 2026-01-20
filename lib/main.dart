import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:puntocultural/screens/home_screens.dart';
import 'package:puntocultural/screens/map_screen.dart';
import 'package:puntocultural/screens/list_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const PuntoCulturalApp());
}

class PuntoCulturalApp extends StatefulWidget {
  const PuntoCulturalApp({super.key});

  @override
  _PuntoCulturalAppState createState() => _PuntoCulturalAppState();
}

class _PuntoCulturalAppState extends State<PuntoCulturalApp> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const MapScreen(),
    const ListScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Punto Cultural Tunja',
      theme: ThemeData(primarySwatch: Colors.indigo, useMaterial3: true),
      home: Scaffold(
        body: _screens[_selectedIndex],
        bottomNavigationBar: BottomNavigationBar(
          backgroundColor: Colors.indigo[50],
          selectedItemColor: Colors.indigo[700],
          unselectedItemColor: Colors.grey,
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          elevation: 10,
          showSelectedLabels: true,
          showUnselectedLabels: false,
          selectedFontSize: 14,
          unselectedFontSize: 12,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home, size: 28),
              label: 'Inicio',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.map, size: 28),
              label: 'Mapa',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.list_alt, size: 28),
              label: 'Lista',
            ),
          ],
        ),
      ),
    );
  }
}
