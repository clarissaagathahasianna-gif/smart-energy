# PROGRESS — SmartEnergy

## Status fase

- [x] Cek environment (Flutter, Dart, ADB, HP, skill unslop) — 2 Des 2026
- [x] Phase 1 — Document Analysis (lihat `REQUIREMENTS.md`)
- [x] Phase 2 — Project Planning (`IMPLEMENTATION_PLAN.md`)
- [x] Phase 3 — UI/UX kerangka + evaluasi unslop (diuji di HP, lihat `DESIGN.md`)
- [x] Phase 4 — Implementasi fitur + Supabase (diuji di HP, 2 Des 2026)
- [x] Phase 5 — Testing (`flutter analyze`, 11 test, uji di HP, uji RLS dua akun) & build APK Debug

## Checklist fitur wajib

- [x] M1 SplashScreen (5)
- [x] M2 Auth: registrasi, login, logout, cek sesi (15)
- [x] M3 Halaman utama + ringkasan (10)
- [x] M4 BottomNavigationBar ≥ 3 menu (10)
- [x] M5 Create, form ≥ 5 input (10)
- [x] M6 Read dengan ListView.builder (10)
- [x] M7 Update (10)
- [x] M8 Delete + AlertDialog (10)
- [x] M9 SnackBar + loading + validasi (5)
- [x] M10 RLS — terbukti via REST API dan di aplikasi (akun A vs B) (10)
- [x] M11 APK Debug — build bersih, terinstal & jalan di Xiaomi 23124RA7EO (Android 15) (5)

## Keputusan (2 Des 2026)

- Supabase: project milik pengembang (kredensial disimpan di `lib/core/env.dart`, gitignored). Konfirmasi email dimatikan — terverifikasi `mailer_autoconfirm: true`.
- Form: nama perangkat, kategori, daya (W), durasi (jam), tanggal (DatePicker), catatan opsional. kWh = daya × durasi ÷ 1000, dihitung di database (generated column).
- Bottom nav: Beranda · Catatan · Profil.
- Opsional: DatePicker + grafik 7 hari sederhana, dikerjakan setelah fitur wajib.

## Menunggu

- [x] Tabel `energy_logs` + RLS dibuat di Supabase (dicek: tabel terbaca, insert tanpa login ditolak `42501`).
- [x] Phase 5 selesai (2 Des 2026). Sisa pekerjaan user: menyusun PDF laporan.

## Catatan / kendala

- Data contoh Phase 3 sudah dihapus; semua data dari Supabase.
- Akun uji (password tidak dicantumkan): `akun.a@example.com`, `akun.b@example.com`, `akun.c@example.com` (dibuat lewat aplikasi). Domain example.com tidak menerima email asli.
- Hasil uji RLS via REST (2 Des 2026): B select data A → 0 baris; B update/delete data A → 0 baris; B insert atas nama A → 403 `42501`; A CRUD miliknya → berhasil.
- Uji di HP: login salah → SnackBar merah; login benar; empty state; create (preview 6,72 kWh) → SnackBar; update 8→6 jam (5,04 kWh); delete via AlertDialog; tutup-buka app → langsung Beranda (sesi); logout; registrasi email terdaftar → error; registrasi baru → langsung masuk.
- Bug yang ditemukan & diperbaiki saat uji: SnackBar menutupi FAB (FAB dipindah ke MainShell); spinner tak terlihat di tombol nonaktif; ikon mata mencuri fokus tombol Next keyboard (ExcludeFocus); gaya dropdown.
- `package:flutter/material.dart` deprecated sejak Flutter 3.47 → memakai `package:material_ui/material_ui.dart` (package resmi pengganti).
- Xiaomi: instal via ADB butuh "Instal melalui USB" di Opsi pengembang. APK debug butuh ±3 detik saat pembukaan pertama.

- Skill `unslop` tersedia, tapi ditulis untuk web (React/Tailwind/HTML/CSS). Prinsipnya (audit tanda AI-slop, spacing, warna, copy, tipografi) akan diterapkan manual ke widget Flutter; script snapshot-nya tidak bisa dipakai untuk Flutter.

## Hasil Phase 5 (2 Des 2026)

- `flutter analyze`: No issues found.
- `flutter test`: 11/11 lulus — `test/models_test.dart` (4), `test/validators_test.dart` (4), `test/widgets_test.dart` (3: validasi login, validasi + preview kWh form, form mode ubah).
- Widget test menemukan delegate lokalisasi Cupertino hilang → diperbaiki dengan `GlobalMaterialLocalizations.delegates`.
- Uji RLS di aplikasi: akun A melihat 3 catatannya (10,30 kWh); akun B hanya melihat 1 catatannya (Pompa air 0,38 kWh).
- APK: `flutter clean && flutter build apk --debug` → `build/app/outputs/flutter-apk/app-debug.apk` (±166 MB, wajar untuk debug), `adb install` sukses, ikon & label "SmartEnergy" tampil di launcher.

## Peta laporan (14 baris tabel pengumpulan)

| No | Fitur | Screenshot (`docs/screenshots/`) | Source code |
|---|---|---|---|
| 1 | SplashScreen | `01_splash.png` | `lib/screens/splash_screen.dart` |
| 2 | Registrasi | `02a`–`02c` | `lib/services/auth_service.dart:13` (`signUp`), `lib/screens/auth/register_screen.dart:34` |
| 3 | Login | `03a`, `03b` | `lib/services/auth_service.dart:17` (`signInWithPassword`), `lib/screens/auth/login_screen.dart:33` |
| 4 | Halaman utama | `04_halaman_utama.png` | `lib/screens/dashboard_screen.dart`, `lib/models/energy_summary.dart:33` |
| 5 | Bottom Navigation | `05_bottom_navigation_catatan.png` | `lib/screens/main_shell.dart:135` |
| 6 | Create | `06a`, `06b` | `lib/screens/logs/log_form_screen.dart:84` (`_save`), `lib/services/energy_service.dart:24` (`insert`) |
| 7 | Read | `07_read_listview.png` | `lib/services/energy_service.dart:14` (`select`), `lib/screens/logs/log_list_screen.dart:94` (`ListView.builder`) |
| 8 | Update | `08a`–`08c` (sebelum/sesudah) | `lib/services/energy_service.dart:29` (`update`) |
| 9 | Delete | `09a`, `09b` | `lib/screens/logs/log_list_screen.dart:54` (`AlertDialog`), `lib/services/energy_service.dart:42` (`delete`) |
| 10 | UI Feedback | `10a`, `10b`, `03b` | `lib/widgets/snackbar.dart`, `lib/screens/auth/auth_layout.dart:67` (loading), `lib/core/validators.dart` |
| 11 | Database Supabase | ambil dari Dashboard → Table Editor | `supabase/schema.sql` |
| 12 | Row Level Security | `12a`–`12d` + Dashboard → Policies | `supabase/rls.sql` |
| 13 | Logout | `13_logout.png` | `lib/services/auth_service.dart:21`, `lib/screens/main_shell.dart:77` |
| 14 | Build APK Debug | ambil sendiri: ikon di home screen HP | `flutter build apk --debug` |

Catatan: `10a` (tombol abu-abu) dan `10b` diambil sebelum perbaikan kecil tampilan; sebaiknya diambil ulang dari APK final. Jangan cantumkan isi `lib/core/env.dart` di laporan.
