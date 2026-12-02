import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../services/auth_service.dart';
import '../widgets/app_mark.dart';
import 'auth/login_screen.dart';
import 'main_shell.dart';

/// Halaman pembuka: logo + nama aplikasi, lalu pindah ke halaman berikutnya.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _goNext();
  }

  Future<void> _goNext() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    // Pemeriksaan sesi: jika masih ada sesi tersimpan, langsung ke halaman
    // utama; jika tidak, ke halaman login.
    final loggedIn = AuthService().currentSession != null;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => loggedIn ? const MainShell() : const LoginScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppMark(size: 72),
            const SizedBox(height: Gap.lg),
            Text('SmartEnergy', style: text.headlineSmall),
            const SizedBox(height: Gap.xs),
            Text('Catatan pemakaian listrik rumah', style: text.bodyMedium),
          ],
        ),
      ),
    );
  }
}
