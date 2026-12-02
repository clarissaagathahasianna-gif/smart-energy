# SmartEnergy — Monitoring Konsumsi Energi

Aplikasi Android (Flutter + Supabase) untuk mencatat pemakaian listrik rumah tangga per perangkat. Konsumsi energi dihitung dari **daya (W) × durasi (jam) ÷ 1000 = kWh**.

Tugas Akhir Pemrograman Mobile — studi kasus Smart City "SmartEnergy".

## Fitur

- Splash screen + pemeriksaan sesi (langsung ke Beranda jika masih login)
- Registrasi, login, logout dengan Supabase Auth
- Beranda: total kWh bulan ini, rata-rata per hari, hari ini vs kemarin, grafik 7 hari, 3 perangkat paling boros
- BottomNavigationBar: Beranda · Catatan · Profil
- CRUD catatan: tambah & ubah (form 6 input, DatePicker, preview kWh), daftar `ListView.builder` per tanggal, hapus dengan `AlertDialog`
- SnackBar, loading indicator, validasi input, empty state & error state
- Row Level Security: setiap akun hanya bisa mengakses datanya sendiri

## Struktur

```
lib/
  main.dart, app.dart        inisialisasi Supabase & MaterialApp
  core/                      tema, format angka/tanggal, validasi, env (kredensial)
  models/                    EnergyLog, EnergySummary
  services/                  AuthService, EnergyService, pesan error
  screens/                   splash, auth/, main_shell, dashboard, logs/, profile
  widgets/                   widget yang dipakai ulang
supabase/schema.sql          SQL tabel energy_logs
supabase/rls.sql             SQL Row Level Security
test/                        unit test model & validasi
```

## Menjalankan

1. Buat project di Supabase, jalankan `supabase/schema.sql` lalu `supabase/rls.sql` di SQL Editor.
   Matikan *Confirm email* di Authentication → Sign In / Providers → Email.
2. Salin `lib/core/env.example.dart` menjadi `lib/core/env.dart`, isi URL dan publishable key.
3. Jalankan:

```bash
flutter pub get
flutter analyze
flutter test
flutter run                 # HP Android terhubung USB debugging
flutter build apk --debug   # hasil: build/app/outputs/flutter-apk/app-debug.apk
adb install -r build/app/outputs/flutter-apk/app-debug.apk
```

Catatan Xiaomi/HyperOS: aktifkan **Instal melalui USB** di Opsi pengembang agar `adb install` / `flutter run` tidak ditolak.

## Teknologi

Flutter 3.50 · Dart 3.14 · `supabase_flutter` · `intl` · `material_ui` (pengganti resmi `package:flutter/material.dart` sejak Flutter 3.47) · `flutter_localizations` (DatePicker bahasa Indonesia)
