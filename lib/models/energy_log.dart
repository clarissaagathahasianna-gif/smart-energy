import '../core/format.dart';

/// Kategori perangkat yang bisa dipilih di form.
const energyCategories = [
  'Pendingin',
  'Penerangan',
  'Dapur',
  'Elektronik',
  'Mesin cuci & setrika',
  'Lainnya',
];

/// Satu catatan pemakaian listrik (satu baris tabel `energy_logs`).
class EnergyLog {
  final String id;
  final String deviceName;
  final String category;
  final double powerWatt;
  final double durationHours;
  final double energyKwh;
  final DateTime recordedAt;
  final String? note;

  const EnergyLog({
    required this.id,
    required this.deviceName,
    required this.category,
    required this.powerWatt,
    required this.durationHours,
    required this.energyKwh,
    required this.recordedAt,
    this.note,
  });

  /// Rumus konsumsi energi: daya (W) × durasi (jam) ÷ 1000 = kWh.
  static double calculateKwh(double powerWatt, double durationHours) =>
      powerWatt * durationHours / 1000;

  factory EnergyLog.fromJson(Map<String, dynamic> json) => EnergyLog(
    id: json['id'] as String,
    deviceName: json['device_name'] as String,
    category: json['category'] as String,
    powerWatt: (json['power_watt'] as num).toDouble(),
    durationHours: (json['duration_hours'] as num).toDouble(),
    energyKwh: (json['energy_kwh'] as num).toDouble(),
    recordedAt: DateTime.parse(json['recorded_at'] as String),
    note: json['note'] as String?,
  );

  /// Data yang dikirim saat insert/update. `id`, `user_id`, dan `energy_kwh`
  /// diisi otomatis oleh database.
  static Map<String, dynamic> toWriteJson({
    required String deviceName,
    required String category,
    required double powerWatt,
    required double durationHours,
    required DateTime recordedAt,
    String? note,
  }) => {
    'device_name': deviceName.trim(),
    'category': category,
    'power_watt': powerWatt,
    'duration_hours': durationHours,
    'recorded_at': Fmt.isoDate(recordedAt),
    'note': (note == null || note.trim().isEmpty) ? null : note.trim(),
  };
}
