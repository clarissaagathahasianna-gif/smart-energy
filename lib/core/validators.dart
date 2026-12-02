/// Validasi input form. Mengembalikan pesan error, atau null jika valid.
class Validators {
  static final _thousands = RegExp(r'^\d{1,3}(\.\d{3})+$');
  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? email(String? v) {
    final value = v?.trim() ?? '';
    if (value.isEmpty) return 'Email wajib diisi';
    if (!_emailPattern.hasMatch(value)) return 'Format email tidak valid';
    return null;
  }

  static String? password(String? v) {
    if (v == null || v.isEmpty) return 'Kata sandi wajib diisi';
    if (v.length < 6) return 'Minimal 6 karakter';
    return null;
  }

  static String? required(String? v, String label) {
    if (v == null || v.trim().isEmpty) return '$label wajib diisi';
    return null;
  }

  /// Ubah teks "1.200,5" / "1200.5" / "1200,5" menjadi double.
  static double? parseNumber(String? v) {
    var s = (v ?? '').trim();
    if (s.isEmpty) return null;
    if (s.contains(',')) {
      // Gaya Indonesia: titik = ribuan, koma = desimal.
      s = s.replaceAll('.', '').replaceAll(',', '.');
    } else if (_thousands.hasMatch(s)) {
      // "1.200" dianggap seribu dua ratus, bukan 1,2.
      s = s.replaceAll('.', '');
    }
    return double.tryParse(s);
  }

  static String? power(String? v) {
    if (v == null || v.trim().isEmpty) return 'Daya wajib diisi';
    final n = parseNumber(v);
    if (n == null) return 'Masukkan angka';
    if (n <= 0) return 'Harus lebih dari 0';
    if (n > 100000) return 'Maksimal 100.000 W';
    return null;
  }

  static String? duration(String? v) {
    if (v == null || v.trim().isEmpty) return 'Durasi wajib diisi';
    final n = parseNumber(v);
    if (n == null) return 'Masukkan angka';
    if (n <= 0) return 'Harus lebih dari 0';
    if (n > 24) return 'Maksimal 24 jam per hari';
    return null;
  }
}
