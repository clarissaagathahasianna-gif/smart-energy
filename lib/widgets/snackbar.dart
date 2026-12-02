import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Tampilkan SnackBar. Pesan error memakai warna merah.
void showSnack(BuildContext context, String message, {bool error = false}) {
  showSnackOn(ScaffoldMessenger.of(context), message, error: error);
}

/// Versi untuk dipakai setelah pindah halaman: ambil `ScaffoldMessenger`
/// sebelum `Navigator` dipanggil, lalu tampilkan pesan lewat objek itu.
void showSnackOn(
  ScaffoldMessengerState messenger,
  String message, {
  bool error = false,
}) {
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? AppColors.danger : AppColors.ink,
      ),
    );
}
