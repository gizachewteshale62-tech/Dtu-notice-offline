import 'package:flutter/material.dart';

import 'screens/home_shell.dart';

/// Root Material 3 application for DTU Notice Offline.
class DtuNoticeOfflineApp extends StatelessWidget {
  const DtuNoticeOfflineApp({super.key});

  static const Color _brandSeed = Color(0xFF0E5A5F);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DTU Notice Offline',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _brandSeed,
          brightness: Brightness.light,
        ),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _brandSeed,
          brightness: Brightness.dark,
        ),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      home: const HomeShell(),
    );
  }
}
