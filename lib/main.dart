import 'dart:io';
import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';
import 'theme/kinetic_theme.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!Platform.environment.containsKey('FLUTTER_TEST')) {
    await windowManager.ensureInitialized();

    const windowOptions = WindowOptions(
      size: Size(1000, 640),
      minimumSize: Size(1000, 640),
      maximumSize: Size(1000, 640),
      center: true,
      backgroundColor: Colors.transparent,
      skipTaskbar: false,
      titleBarStyle: TitleBarStyle.hidden,
      title: 'ThumbForge',
    );

    await windowManager.waitUntilReadyToShow(windowOptions, () async {
      await windowManager.setMaximizable(false);
      await windowManager.setResizable(false);
      await windowManager.setTitle('ThumbForge');
      await windowManager.show();
      await windowManager.focus();
    });
  }

  runApp(const ThumbForgeApp());
}

class ThumbForgeApp extends StatelessWidget {
  const ThumbForgeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ThumbForge',
      debugShowCheckedModeBanner: false,
      theme: KineticTheme.darkTheme,
      darkTheme: KineticTheme.darkTheme,
      themeMode: ThemeMode.dark,
      home: const HomeScreen(),
    );
  }
}
