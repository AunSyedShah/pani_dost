import 'package:flutter/material.dart';

import 'design_system/tokens/pd_theme.dart';
import 'screens/splash_screen.dart';
import 'state/pd_app_scope.dart';
import 'state/pd_app_state.dart';

class PaaniDostApp extends StatefulWidget {
  const PaaniDostApp({super.key});

  @override
  State<PaaniDostApp> createState() => _PaaniDostAppState();
}

class _PaaniDostAppState extends State<PaaniDostApp> {
  final PDAppState appState = PDAppState();

  @override
  Widget build(BuildContext context) {
    return PDAppScope(
      appState: appState,
      child: MaterialApp(
        title: 'Paani Dost',
        debugShowCheckedModeBanner: false,
        theme: PDTheme.light,
        darkTheme: PDTheme.dark,
        themeMode: ThemeMode.system,
        home: const SplashScreen(),
      ),
    );
  }
}