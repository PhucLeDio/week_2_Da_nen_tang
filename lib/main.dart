import 'dart:async';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'pages/weather_page.dart';
import 'pages/expenses_page.dart';
import 'pages/gallery_page.dart';
import 'pages/reminders_page.dart';
import 'pages/auth_page.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  // Notifications init (safe to call before runApp)
  await NotificationService.instance.initialize();

  // Firebase init (guard to avoid crash if not configured yet)
  try {
    await Firebase.initializeApp();
  } catch (_) {}

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  int _selectedIndex = 0;

  final _pages = const <Widget>[
    WeatherPage(),
    ExpensesPage(),
    GalleryPage(),
    RemindersPage(),
    AuthPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'All-in-One Demo',
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo)),
      home: Scaffold(
        appBar: AppBar(
          title: const Text('All-in-One App'),
        ),
        body: _pages[_selectedIndex],
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          destinations: const [
            NavigationDestination(icon: Icon(Icons.cloud_outlined), label: 'Weather'),
            NavigationDestination(icon: Icon(Icons.account_balance_wallet_outlined), label: 'Expenses'),
            NavigationDestination(icon: Icon(Icons.photo_library_outlined), label: 'Gallery'),
            NavigationDestination(icon: Icon(Icons.notifications_active_outlined), label: 'Reminders'),
            NavigationDestination(icon: Icon(Icons.person_outline), label: 'Auth'),
          ],
          onDestinationSelected: (i) => setState(() => _selectedIndex = i),
        ),
      ),
    );
  }
}
