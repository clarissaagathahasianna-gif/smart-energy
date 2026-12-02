import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/theme.dart';

/// Informasi akun dan tombol logout.
class ProfileScreen extends StatelessWidget {
  final String email;
  final DateTime? joinedAt;
  final int logCount;
  final VoidCallback onLogout;

  const ProfileScreen({
    super.key,
    required this.email,
    required this.joinedAt,
    required this.logCount,
    required this.onLogout,
  });

  Future<void> _confirmLogout(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text(
          'Kamu perlu masuk lagi untuk melihat catatan pemakaianmu.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (ok == true) onLogout();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final initial = email.isEmpty ? '?' : email[0].toUpperCase();

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Gap.page, Gap.sm, Gap.page, Gap.xl),
        children: [
          Container(
            padding: const EdgeInsets.all(Gap.lg),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.line),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: AppColors.background,
                  child: Text(
                    initial,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      color: AppColors.ink,
                    ),
                  ),
                ),
                const SizedBox(width: Gap.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleMedium,
                      ),
                      const SizedBox(height: Gap.xs),
                      Text(
                        joinedAt == null
                            ? '$logCount catatan'
                            : 'Bergabung ${Fmt.date(joinedAt!)} · '
                                  '$logCount catatan',
                        style: text.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Gap.xl),
          Text('Cara menghitung', style: text.titleMedium),
          const SizedBox(height: Gap.sm),
          Text(
            'Konsumsi energi setiap catatan dihitung dari daya perangkat '
            'dikali lama pemakaian, lalu dibagi 1000. Contoh: AC 840 W '
            'menyala 8 jam = 6,72 kWh.',
            style: text.bodyMedium?.copyWith(height: 1.5),
          ),
          const SizedBox(height: Gap.xxl),
          OutlinedButton.icon(
            onPressed: () => _confirmLogout(context),
            style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger),
            icon: const Icon(Icons.logout, size: 20),
            label: const Text('Keluar'),
          ),
        ],
      ),
    );
  }
}
