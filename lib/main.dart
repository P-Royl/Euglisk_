import 'package:flutter/material.dart';
import 'screens/auth/login_screen.dart';
import 'Screens/home/home_screen.dart';
import 'Services/api_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ApiService().init(); // 🔥 load token trước
  runApp(const EugliskApp());
}

class EugliskApp extends StatelessWidget {
  const EugliskApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
      ),

      // 👇 AUTO LOGIN
      home: ApiService().hasToken
          ? const HomeScreen()
          : const LoginScreen(),
    );
  }
}
