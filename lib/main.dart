import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/onboarding_screen.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent),
  );
  runApp(const TaniPintarApp());
}

class TaniPintarApp extends StatelessWidget {
  const TaniPintarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tani Pintar',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      scrollBehavior: const _NoStretchScrollBehavior(),
      home: const OnboardingScreen(),
    );
  }
}

/// Mematikan efek stretch/glow saat scroll melewati ujung (Android 12+).
class _NoStretchScrollBehavior extends MaterialScrollBehavior {
  const _NoStretchScrollBehavior();

  @override
  Widget buildOverscrollIndicator(BuildContext context, Widget child, ScrollableDetails details) =>
      child;
}
