import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:smartenergy/models/energy_log.dart';
import 'package:smartenergy/models/energy_summary.dart';

EnergyLog _log(String name, double w, double h, DateTime date) => EnergyLog(
  id: '$name-$date',
  deviceName: name,
  category: 'Lainnya',
  powerWatt: w,
  durationHours: h,
  energyKwh: EnergyLog.calculateKwh(w, h),
  recordedAt: date,
);

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  test('kWh = daya × durasi ÷ 1000', () {
    expect(EnergyLog.calculateKwh(840, 8), closeTo(6.72, 1e-9));
    expect(EnergyLog.calculateKwh(12, 0.5), closeTo(0.006, 1e-9));
  });

  test('fromJson membaca baris dari Supabase', () {
    final log = EnergyLog.fromJson({
      'id': 'abc',
      'device_name': 'Kulkas',
      'category': 'Pendingin',
      'power_watt': 120,
      'duration_hours': 24,
      'energy_kwh': 2.88,
      'recorded_at': '2026-12-02',
      'note': null,
    });
    expect(log.deviceName, 'Kulkas');
    expect(log.powerWatt, 120.0);
    expect(log.energyKwh, 2.88);
    expect(log.recordedAt, DateTime(2026, 12, 2));
  });

  test('toWriteJson tidak mengirim id, user_id, dan energy_kwh', () {
    final json = EnergyLog.toWriteJson(
      deviceName: '  AC kamar ',
      category: 'Pendingin',
      powerWatt: 840,
      durationHours: 8,
      recordedAt: DateTime(2026, 12, 2),
      note: '   ',
    );
    expect(json['device_name'], 'AC kamar');
    expect(json['recorded_at'], '2026-12-02');
    expect(json['note'], isNull);
    expect(json.containsKey('id'), isFalse);
    expect(json.containsKey('user_id'), isFalse);
    expect(json.containsKey('energy_kwh'), isFalse);
  });

  test('ringkasan bulan ini, 7 hari, dan perangkat teratas', () {
    final today = DateTime(2026, 12, 10);
    final s = EnergySummary.from([
      _log('AC', 1000, 5, today), // 5 kWh hari ini
      _log('AC', 1000, 2, DateTime(2026, 12, 8)), // 2 kWh
      _log('TV', 100, 10, DateTime(2026, 12, 8)), // 1 kWh
      _log('AC', 1000, 9, DateTime(2026, 11, 30)), // bulan lalu
    ], today);

    expect(s.monthKwh, closeTo(8, 1e-9));
    expect(s.monthCount, 3);
    expect(s.activeDays, 2);
    expect(s.averagePerDay, closeTo(4, 1e-9));
    expect(s.last7Days[6], closeTo(5, 1e-9));
    expect(s.last7Days[4], closeTo(3, 1e-9));
    expect(s.last7Days[0], closeTo(0, 1e-9)); // 4 Des
    expect(s.topDevices.first.deviceName, 'AC');
    expect(s.topDevices.first.kwh, closeTo(7, 1e-9));
  });
}
