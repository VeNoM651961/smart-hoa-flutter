 import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:provider/provider.dart';
import 'package:smart_hoa/core/theme.dart';
import 'package:smart_hoa/screens/auth/login_screen.dart';
import 'package:smart_hoa/screens/home/home_screen.dart';
import 'package:smart_hoa/screens/splash_screen.dart';
import 'package:smart_hoa/providers/auth_provider.dart';

final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    if (message.notification != null) {
      scaffoldMessengerKey.currentState?.showSnackBar(
        SnackBar(
          content: Text('\${message.notification!.title ?? ''}: \${message.notification!.body ?? ''}'),
          duration: const Duration(seconds: 4),
          backgroundColor: Colors.blue.shade800,
        )
      );
    }
  });

  runApp(const SmartHoaApp());
}

class SmartHoaApp extends StatelessWidget {
  const SmartHoaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: MaterialApp(
        scaffoldMessengerKey: scaffoldMessengerKey,
        title: 'Умное ОСИ',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthProvider>(context);
    
    // Если пользователь загружается или данные еще не подтянулись, показываем индикатор
    if (authService.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (authService.currentUser != null) {
      return const HomeScreen();
    } else {
      return const LoginScreen();
    }
  }
}
