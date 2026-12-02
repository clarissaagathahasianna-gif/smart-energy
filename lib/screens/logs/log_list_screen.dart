import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../models/energy_log.dart';
import '../../widgets/kwh_text.dart';
import '../../widgets/state_views.dart';

/// Daftar catatan pemakaian listrik (Read) + hapus dengan konfirmasi (Delete).
class LogListScreen extends StatelessWidget {
  final List<EnergyLog> logs;
  final bool loading;
  final String? error;
  final Future<void> Function() onRefresh;
  final void Function(EnergyLog log) onEdit;
  final Future<void> Function(EnergyLog log) onDelete;

  const LogListScreen({
    super.key,
    required this.logs,
    required this.loading,
    required this.error,
    required this.onRefresh,
    required this.onEdit,
    required this.onDelete,
  });

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Urutkan terbaru dulu, lalu sisipkan judul tanggal setiap ganti hari.
  static List<Object> _groupByDate(List<EnergyLog> logs) {
    final sorted = [...logs]
      ..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
    final rows = <Object>[];
    DateTime? current;
    for (final log in sorted) {
      final day = _day(log.recordedAt);
      if (day != current) {
        rows.add(day);
        current = day;
      }
      rows.add(log);
    }
    return rows;
  }

  double _totalOn(DateTime day) => logs
      .where((l) => _day(l.recordedAt) == day)
      .fold(0.0, (sum, l) => sum + l.energyKwh);

  Future<void> _confirmDelete(BuildContext context, EnergyLog log) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus catatan?'),
        content: Text(
          '${log.deviceName} pada ${Fmt.date(log.recordedAt)} '
          'akan dihapus permanen.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok == true) await onDelete(log);
  }

  @override
  Widget build(BuildContext context) {
    Widget body;
    if (loading && logs.isEmpty) {
      body = const LoadingView();
    } else if (error != null && logs.isEmpty) {
      body = ErrorView(message: error!, onRetry: onRefresh);
    } else if (logs.isEmpty) {
      body = EmptyView(
        icon: Icons.receipt_long_outlined,
        title: 'Belum ada catatan',
        message: 'Tekan tombol tambah untuk mencatat pemakaian perangkat',
      );
    } else {
      // Baris daftar: judul tanggal (DateTime) diikuti catatan pada hari itu.
      final rows = _groupByDate(logs);
      body = RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView.builder(
          padding: const EdgeInsets.only(bottom: 96),
          itemCount: rows.length,
          itemBuilder: (context, i) {
            final row = rows[i];
            if (row is DateTime) {
              return _DateHeader(date: row, total: _totalOn(row));
            }
            final log = row as EnergyLog;
            return _LogTile(
              log: log,
              onTap: () => onEdit(log),
              onDelete: () => _confirmDelete(context, log),
            );
          },
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Catatan'),
        bottom: loading && logs.isNotEmpty
            ? const PreferredSize(
                preferredSize: Size.fromHeight(2),
                child: LinearProgressIndicator(minHeight: 2),
              )
            : null,
      ),
      body: body,
    );
  }
}

class _LogTile extends StatelessWidget {
  final EnergyLog log;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _LogTile({
    required this.log,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Material(
      color: AppColors.surface,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(Gap.page, 14, Gap.xs, 14),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.line)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      log.deviceName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleMedium,
                    ),
                    const SizedBox(height: Gap.xs),
                    Text(
                      '${log.category} · ${Fmt.number(log.powerWatt)} W × '
                      '${Fmt.number(log.durationHours)} jam',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodyMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Gap.md),
              KwhText(log.energyKwh, size: 16),
              IconButton(
                tooltip: 'Hapus',
                onPressed: onDelete,
                icon: const Icon(
                  Icons.delete_outline,
                  size: 20,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Judul kelompok tanggal beserta total kWh hari itu.
class _DateHeader extends StatelessWidget {
  final DateTime date;
  final double total;
  const _DateHeader({required this.date, required this.total});

  String _label() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final diff = today.difference(date).inDays;
    if (diff == 0) return 'Hari ini, ${Fmt.date(date)}';
    if (diff == 1) return 'Kemarin, ${Fmt.date(date)}';
    return Fmt.dateLong(date);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(Gap.page, Gap.xl, 52, Gap.sm),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              _label(),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          KwhText(total, size: 13, color: AppColors.textSecondary),
        ],
      ),
    );
  }
}
