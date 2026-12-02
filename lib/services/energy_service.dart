import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/energy_log.dart';

/// Operasi CRUD tabel `energy_logs` di Supabase.
///
/// Tidak ada filter `user_id` di sini: Row Level Security di database yang
/// memastikan setiap pengguna hanya bisa membaca dan mengubah datanya sendiri.
class EnergyService {
  static const _table = 'energy_logs';
  final SupabaseClient _db = Supabase.instance.client;

  /// READ — semua catatan milik pengguna, terbaru dulu.
  Future<List<EnergyLog>> fetchLogs() async {
    final rows = await _db
        .from(_table)
        .select()
        .order('recorded_at', ascending: false)
        .order('created_at', ascending: false);
    return rows.map(EnergyLog.fromJson).toList();
  }

  /// CREATE — `user_id` diisi otomatis oleh database (default auth.uid()).
  Future<void> addLog(Map<String, dynamic> data) async {
    await _db.from(_table).insert(data);
  }

  /// UPDATE — mengubah catatan berdasarkan id.
  Future<void> updateLog(String id, Map<String, dynamic> data) async {
    final changed = await _db
        .from(_table)
        .update(data)
        .eq('id', id)
        .select('id');
    // Jika RLS menolak, Supabase tidak error tetapi tidak ada baris berubah.
    if (changed.isEmpty) {
      throw StateError('Catatan tidak ditemukan atau bukan milikmu');
    }
  }

  /// DELETE — menghapus catatan berdasarkan id.
  Future<void> deleteLog(String id) async {
    final deleted = await _db.from(_table).delete().eq('id', id).select('id');
    if (deleted.isEmpty) {
      throw StateError('Catatan tidak ditemukan atau bukan milikmu');
    }
  }
}
