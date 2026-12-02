import 'energy_log.dart';

/// Pemakaian satu perangkat dalam satu bulan.
class DeviceUsage {
  final String deviceName;
  final double kwh;
  const DeviceUsage(this.deviceName, this.kwh);
}

/// Ringkasan untuk halaman Beranda, dihitung dari daftar catatan.
class EnergySummary {
  final DateTime month;
  final double monthKwh;
  final int monthCount;
  final int activeDays;
  final List<double> last7Days; // indeks 6 = hari ini
  final List<DeviceUsage> topDevices;

  const EnergySummary({
    required this.month,
    required this.monthKwh,
    required this.monthCount,
    required this.activeDays,
    required this.last7Days,
    required this.topDevices,
  });

  double get today => last7Days[6];
  double get yesterday => last7Days[5];

  double get averagePerDay => activeDays == 0 ? 0 : monthKwh / activeDays;

  factory EnergySummary.from(List<EnergyLog> logs, DateTime today) {
    final day = DateTime(today.year, today.month, today.day);
    final inMonth = logs.where(
      (l) => l.recordedAt.year == day.year && l.recordedAt.month == day.month,
    );

    final perDevice = <String, double>{};
    final days = <DateTime>{};
    var total = 0.0;
    for (final l in inMonth) {
      total += l.energyKwh;
      days.add(l.recordedAt);
      final key = l.deviceName.trim();
      perDevice[key] = (perDevice[key] ?? 0) + l.energyKwh;
    }

    final week = List<double>.filled(7, 0);
    for (final l in logs) {
      final d = DateTime(
        l.recordedAt.year,
        l.recordedAt.month,
        l.recordedAt.day,
      );
      final diff = day.difference(d).inDays;
      if (diff >= 0 && diff < 7) week[6 - diff] += l.energyKwh;
    }

    final top =
        perDevice.entries.map((e) => DeviceUsage(e.key, e.value)).toList()
          ..sort((a, b) => b.kwh.compareTo(a.kwh));

    return EnergySummary(
      month: day,
      monthKwh: total,
      monthCount: inMonth.length,
      activeDays: days.length,
      last7Days: week,
      topDevices: top.take(3).toList(),
    );
  }
}
