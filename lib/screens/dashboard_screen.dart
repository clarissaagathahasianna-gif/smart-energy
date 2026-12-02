import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../models/energy_log.dart';
import '../models/energy_summary.dart';
import '../widgets/kwh_text.dart';
import '../widgets/state_views.dart';

/// Halaman utama: ringkasan pemakaian listrik bulan ini.
class DashboardScreen extends StatelessWidget {
  final List<EnergyLog> logs;
  final bool loading;
  final String? error;
  final Future<void> Function() onRefresh;
  final VoidCallback onAdd;

  const DashboardScreen({
    super.key,
    required this.logs,
    required this.loading,
    required this.error,
    required this.onRefresh,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final summary = EnergySummary.from(logs, DateTime.now());

    Widget body;
    if (loading && logs.isEmpty) {
      body = const SliverFillRemaining(child: LoadingView());
    } else if (error != null && logs.isEmpty) {
      body = SliverFillRemaining(
        child: ErrorView(message: error!, onRetry: onRefresh),
      );
    } else if (logs.isEmpty) {
      body = SliverFillRemaining(
        hasScrollBody: false,
        child: EmptyView(
          icon: Icons.bolt_outlined,
          title: 'Belum ada catatan',
          message: 'Catat perangkat pertama, misalnya AC kamar atau kulkas',
          actionLabel: 'Tambah catatan',
          onAction: onAdd,
        ),
      );
    } else {
      body = SliverList.list(
        children: [
          _MeterPanel(summary: summary),
          const SizedBox(height: Gap.md),
          _StatRow(summary: summary),
          const SizedBox(height: Gap.xl),
          const _SectionTitle('Tujuh hari terakhir'),
          const SizedBox(height: Gap.md),
          _WeekChart(values: summary.last7Days, today: summary.month),
          const SizedBox(height: Gap.xl),
          const _SectionTitle('Paling boros bulan ini'),
          const SizedBox(height: Gap.md),
          _TopDevices(devices: summary.topDevices),
          const SizedBox(height: Gap.xl),
        ],
      );
    }

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: onRefresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                Gap.page,
                Gap.xl,
                Gap.page,
                Gap.lg,
              ),
              sliver: SliverList.list(
                children: [
                  Text('Pemakaian listrik', style: text.bodyMedium),
                  const SizedBox(height: Gap.xs),
                  Text(Fmt.month(summary.month), style: text.headlineSmall),
                ],
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: Gap.page),
              sliver: body,
            ),
          ],
        ),
      ),
    );
  }
}

/// Panel bergaya meteran kWh: total pemakaian bulan ini.
class _MeterPanel extends StatelessWidget {
  final EnergySummary summary;
  const _MeterPanel({required this.summary});

  static const _label = Color(0xFFA8A39A);
  static const _dimDigit = Color(0xFF4A463F);

  @override
  Widget build(BuildContext context) {
    // Angka bulat diberi nol di depan (4 digit) seperti meteran listrik.
    final formatted = Fmt.kwh(summary.monthKwh);
    final whole = formatted.split(',').first.replaceAll('.', '');
    final pad = whole.length < 4 ? '0' * (4 - whole.length) : '';

    return Container(
      padding: const EdgeInsets.all(Gap.page),
      decoration: BoxDecoration(
        color: AppColors.meterPanel,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Total bulan ini',
            style: TextStyle(fontSize: 13, color: _label),
          ),
          const SizedBox(height: Gap.sm),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: pad,
                    style: readoutStyle(
                      44,
                      color: _dimDigit,
                      weight: FontWeight.w400,
                    ),
                  ),
                  TextSpan(
                    text: formatted,
                    style: readoutStyle(
                      44,
                      color: AppColors.meterDigit,
                      weight: FontWeight.w400,
                    ),
                  ),
                  TextSpan(
                    text: ' kWh',
                    style: readoutStyle(
                      18,
                      color: _label,
                      weight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: Gap.lg),
          Container(height: 1, color: const Color(0xFF34322E)),
          const SizedBox(height: Gap.md),
          Text(
            '${summary.monthCount} catatan dari ${summary.activeDays} hari',
            style: const TextStyle(fontSize: 13, color: _label),
          ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  final EnergySummary summary;
  const _StatRow({required this.summary});

  @override
  Widget build(BuildContext context) {
    // Selisih hari ini dibanding kemarin (dalam kWh).
    final diff = summary.today - summary.yesterday;
    final diffText = diff == 0
        ? 'Sama dengan kemarin'
        : '${diff > 0 ? '+' : '−'}${Fmt.kwh(diff.abs())} vs kemarin';
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Expanded(
              child: _Stat(
                label: 'Rata-rata per hari',
                value: KwhText(summary.averagePerDay, size: 18),
                note: 'Bulan ini',
              ),
            ),
            const VerticalDivider(width: 1, color: AppColors.line),
            Expanded(
              child: _Stat(
                label: 'Hari ini',
                value: KwhText(summary.today, size: 18),
                note: diffText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final Widget value;
  final String note;
  const _Stat({required this.label, required this.value, required this.note});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(Gap.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: Gap.xs),
          value,
          const SizedBox(height: Gap.xs),
          Text(note, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) =>
      Text(title, style: Theme.of(context).textTheme.titleMedium);
}

/// Grafik batang 7 hari. Hari ini memakai warna accent, lainnya netral.
class _WeekChart extends StatelessWidget {
  final List<double> values;
  final DateTime today;
  const _WeekChart({required this.values, required this.today});

  @override
  Widget build(BuildContext context) {
    final max = values.fold<double>(0, (a, b) => b > a ? b : a);
    return Container(
      padding: const EdgeInsets.fromLTRB(Gap.lg, Gap.lg, Gap.lg, Gap.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(7, (i) {
          final isToday = i == 6;
          final day = today.subtract(Duration(days: 6 - i));
          final ratio = max == 0 ? 0.0 : values[i] / max;
          return Expanded(
            child: Column(
              children: [
                SizedBox(
                  height: 112,
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: FractionallySizedBox(
                      heightFactor: ratio == 0 ? 0.02 : ratio,
                      widthFactor: 0.56,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: isToday
                              ? AppColors.accent
                              : AppColors.barNeutral,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: Gap.sm),
                Text(
                  Fmt.weekdayShort(day),
                  style: TextStyle(
                    fontSize: 12,
                    color: isToday ? AppColors.ink : AppColors.textMuted,
                    fontWeight: isToday ? FontWeight.w500 : FontWeight.w400,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

/// Daftar 3 perangkat paling boros dengan batang tipis proporsional.
class _TopDevices extends StatelessWidget {
  final List<DeviceUsage> devices;
  const _TopDevices({required this.devices});

  @override
  Widget build(BuildContext context) {
    if (devices.isEmpty) {
      return Text(
        'Belum ada catatan bulan ini',
        style: Theme.of(context).textTheme.bodyMedium,
      );
    }
    final max = devices.first.kwh;
    return Column(
      children: [
        for (var i = 0; i < devices.length; i++) ...[
          if (i > 0) const SizedBox(height: Gap.lg),
          Row(
            children: [
              Expanded(
                child: Text(
                  devices[i].deviceName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 15, color: AppColors.ink),
                ),
              ),
              KwhText(devices[i].kwh, size: 14),
            ],
          ),
          const SizedBox(height: Gap.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: max == 0 ? 0 : devices[i].kwh / max,
              minHeight: 4,
              backgroundColor: AppColors.barTrack,
              color: i == 0 ? AppColors.accent : AppColors.barRanked,
            ),
          ),
        ],
      ],
    );
  }
}
