import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'settings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = await AppSettings.load();
  runApp(AvatarStudioApp(settings: settings));
}

class AvatarStudioApp extends StatelessWidget {
  const AvatarStudioApp({super.key, required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) => MaterialApp(
        title: '3D Avatar Studio',
        debugShowCheckedModeBanner: false,
        themeMode: settings.themeMode,
        theme: buildTheme(settings.accent, Brightness.light),
        darkTheme: buildTheme(settings.accent, Brightness.dark),
        home: HomeScreen(settings: settings),
      ),
    );
  }
}
