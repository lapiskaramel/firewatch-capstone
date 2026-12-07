import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart'; // dibuat otomatis oleh `flutterfire configure`
import 'screens/app_shell.dart';
import 'screens/start_screen.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const FireWatchApp());
}

class FireWatchApp extends StatelessWidget {
  const FireWatchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: darkMode,
      builder: (_, dark, _) => MaterialApp(
        title: 'FireWatch',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        darkTheme: ThemeData(brightness: Brightness.dark, useMaterial3: true),
        themeMode: dark ? ThemeMode.dark : ThemeMode.light,
        home: const StartScreen(),
      ),
    );
  }
}
