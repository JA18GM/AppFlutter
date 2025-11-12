import 'package:flutter/material.dart';
import 'services/notification_service.dart';
import 'screens/navigation_wrapper.dart';
import 'screens/login_screen.dart'; // 👈 Importa la nueva pantalla

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tu App',
      theme: ThemeData.dark().copyWith(
        primaryColor: Colors.blue,
        scaffoldBackgroundColor: Colors.black,
      ),
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginScreen(),
        '/home': (context) => NavigationWrapper(),
      },
    );
  }
}
