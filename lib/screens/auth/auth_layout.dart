import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../widgets/app_mark.dart';

/// Kerangka bersama halaman login & registrasi.
class AuthLayout extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget form;
  final Widget footer;

  const AuthLayout({
    super.key,
    required this.title,
    required this.subtitle,
    required this.form,
    required this.footer,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Gap.page),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      AppMark(size: 32),
                      SizedBox(width: Gap.sm),
                      Text(
                        'SmartEnergy',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: AppColors.ink,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: Gap.xxl),
                  Text(title, style: text.headlineSmall),
                  const SizedBox(height: Gap.sm),
                  Text(subtitle, style: text.bodyMedium),
                  const SizedBox(height: Gap.xl),
                  form,
                  const SizedBox(height: Gap.lg),
                  footer,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Isi tombol yang berubah menjadi loading indicator saat proses berjalan.
class ButtonLabel extends StatelessWidget {
  final String label;
  final bool loading;
  const ButtonLabel(this.label, {super.key, required this.loading});

  @override
  Widget build(BuildContext context) => loading
      ? const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
        )
      : Text(label);
}
