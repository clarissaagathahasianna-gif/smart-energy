import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/theme.dart';
import 'screens/splash_screen.dart';

class SmartEnergyApp extends StatelessWidget {
  const SmartEnergyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SmartEnergy',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      // Bahasa Indonesia untuk DatePicker dan teks bawaan Material.
      locale: const Locale('id', 'ID'),
      supportedLocales: const [Locale('id', 'ID')],
      // Material + Widgets + Cupertino sekaligus.
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const SplashScreen(),
    );
  }
}
