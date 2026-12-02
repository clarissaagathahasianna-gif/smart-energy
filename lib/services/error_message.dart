import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

/// Ubah error teknis (Supabase / jaringan) menjadi pesan yang mudah dipahami.
String errorMessage(Object error) {
  if (error is SocketException || error is TimeoutException) {
    return 'Tidak ada koneksi internet. Periksa jaringan lalu coba lagi';
  }
  if (error is AuthException) {
    final msg = error.message.toLowerCase();
    if (msg.contains('invalid login credentials')) {
      return 'Email atau kata sandi salah';
    }
    if (msg.contains('already registered') || msg.contains('already exists')) {
      return 'Email ini sudah terdaftar. Silakan masuk';
    }
    if (msg.contains('password')) {
      return 'Kata sandi terlalu lemah. Gunakan minimal 6 karakter';
    }
    if (msg.contains('rate limit') || error.statusCode == '429') {
      return 'Terlalu banyak percobaan. Tunggu sebentar lalu coba lagi';
    }
    return error.message;
  }
  if (error is PostgrestException) {
    if (error.code == '42501') {
      return 'Akses ditolak. Data ini bukan milik akunmu';
    }
    return 'Gagal memproses data (${error.code ?? 'server'})';
  }
  if (error is StateError) return error.message;
  return 'Terjadi kesalahan. Coba lagi';
}
