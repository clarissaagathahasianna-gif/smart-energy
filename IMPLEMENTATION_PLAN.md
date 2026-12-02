# IMPLEMENTATION PLAN — SmartEnergy

Prioritas: semua fitur wajib (M1–M11) dulu. Fitur opsional yang disetujui (DatePicker, grafik sederhana di Beranda) dikerjakan setelahnya.

## 1. Arsitektur

Tiga lapis sederhana, tanpa framework state management:

```
screens/  (UI, StatefulWidget + setState)
   │  memanggil
services/ (logic + akses Supabase, async/await)
   │  mengembalikan
models/   (EnergyLog: fromJson / toJson)
   │
Supabase Data API (HTTPS/JSON) → PostgreSQL + RLS
```

Alasan: `setState` + satu class service per domain sudah cukup untuk 1 tabel dan 7 halaman. Mudah dijelaskan saat presentasi; Provider/Bloc/Riverpod akan jadi overengineering.

## 2. Dependencies

| Package | Versi | Alasan |
|---|---|---|
| `supabase_flutter` | ^2.18.3 | Wajib — Auth + Data API + penyimpanan sesi |
| `intl` | ^0.20.3 | Format tanggal Indonesia & angka (kWh) |
| `material_ui` | ^1.12.0 | Ditambahkan saat Phase 3: pengganti resmi `package:flutter/material.dart` yang deprecated sejak Flutter 3.47 |
| `flutter_localizations` | SDK | DatePicker & teks Material dalam bahasa Indonesia |

Grafik di Beranda dibuat dengan widget biasa (bar dari `Container`), **tanpa** library chart → tidak menambah dependency.

## 3. Konfigurasi kredensial

- `lib/core/env.dart` berisi `supabaseUrl` + `supabasePublishableKey` → **masuk `.gitignore`**.
- `lib/core/env.example.dart` sebagai contoh (tanpa nilai asli).
- Publishable key memang aman berada di aplikasi client (keamanan data dijaga RLS), tapi tetap **tidak dicantumkan di laporan** sesuai ketentuan dokumen.

## 4. Database (Supabase / PostgreSQL)

Tabel `energy_logs` — file: `supabase/schema.sql`

| Kolom | Tipe | Keterangan |
|---|---|---|
| `id` | uuid PK | `gen_random_uuid()` |
| `user_id` | uuid | default `auth.uid()`, FK ke `auth.users`, cascade delete |
| `device_name` | text | nama perangkat (input 1) |
| `category` | text | kategori perangkat (input 2) |
| `power_watt` | numeric | daya, > 0 (input 3) |
| `duration_hours` | numeric | durasi pemakaian, 0 < x ≤ 24 (input 4) |
| `energy_kwh` | numeric **generated** | `power_watt × duration_hours / 1000`, dihitung database |
| `recorded_at` | date | tanggal pencatatan (input 5, DatePicker) |
| `note` | text null | catatan opsional (input 6) |
| `created_at` | timestamptz | `now()` |

Kenapa `energy_kwh` generated column: nilai konsumsi tidak mungkin tidak sinkron dengan daya & durasi, walau data diubah lewat Update. Form tetap menampilkan preview kWh secara live.

RLS — file: `supabase/rls.sql`: `enable row level security` + 4 policy (select/insert/update/delete) dengan syarat `(select auth.uid()) = user_id`.

Kategori (dropdown): Pendingin · Penerangan · Dapur · Elektronik · Mesin cuci & setrika · Lainnya.

## 5. Struktur folder

```
lib/
  main.dart                  init Supabase, runApp
  app.dart                   MaterialApp + theme
  core/
    env.dart                 (gitignored)
    env.example.dart
    theme.dart               warna, typography, spacing
    format.dart              format tanggal & kWh
  models/
    energy_log.dart
  services/
    auth_service.dart        signUp, signIn, signOut, currentSession
    energy_service.dart      fetchLogs, insert, update, delete
  screens/
    splash_screen.dart       M1 + cek sesi (M2)
    auth/login_screen.dart   M2
    auth/register_screen.dart M2
    main_shell.dart          M4 BottomNavigationBar (3 menu)
    dashboard_screen.dart    M3 ringkasan + grafik 7 hari
    logs/log_list_screen.dart M6 ListView.builder, M8 delete
    logs/log_form_screen.dart M5 create + M7 update (satu form, dua mode)
    profile_screen.dart      info akun + logout (M2)
  widgets/                   hanya widget yang dipakai ≥ 2 kali
supabase/
  schema.sql
  rls.sql
test/
  energy_log_test.dart       unit test model & hitung kWh
  validators_test.dart       unit test validasi form
```

## 6. Alur navigasi

```
Splash ──(ada sesi)──► MainShell [Beranda | Catatan | Profil]
   └──(tidak ada sesi)──► Login ⇄ Register
Catatan ──FAB──► Form (tambah)      Catatan ──tap item──► Form (edit)
Catatan ──ikon hapus──► AlertDialog ──Ya──► delete + SnackBar
Profil ──Logout──► AlertDialog ──► signOut ──► Login (stack dibersihkan)
```

## 7. Halaman & isi

| Halaman | Isi utama | Fitur wajib |
|---|---|---|
| Splash | Logo + "SmartEnergy", ±2 detik, cek `currentSession` | M1, M2 |
| Login / Register | Email, password (+ konfirmasi di register), validasi, loading di tombol, SnackBar error | M2, M9 |
| Beranda | Total kWh bulan ini, jumlah catatan, perangkat paling boros, grafik kWh 7 hari terakhir | M3 |
| Catatan | `ListView.builder`, pull-to-refresh, empty state, error state + coba lagi | M6, M8 |
| Form | 6 input (5 wajib), preview kWh live, validasi, loading saat simpan | M5, M7, M9 |
| Profil | Email, tanggal bergabung, tombol logout | M2 |

## 8. Strategi testing

1. `flutter analyze` → 0 issue.
2. Unit test: `EnergyLog.fromJson/toJson`, perhitungan kWh, validator form.
3. Uji manual di HP (Xiaomi 23124RA7EO) via `flutter run`: semua alur di §6.
4. Uji RLS: dua akun (A & B) → data A tidak terlihat/terubah oleh B; dicek juga lewat REST API dengan token B.
5. `flutter build apk --debug` → install ke HP lewat `adb install`, jalankan ulang tanpa kabel debug.

## 9. Urutan pengerjaan

1. `flutter create` + dependencies + env + theme.
2. Jalankan SQL di Supabase (oleh kamu, via SQL Editor).
3. Phase 3: kerangka UI semua halaman + navigasi → evaluasi unslop → minta persetujuan.
4. Phase 4: auth → CRUD → ringkasan Beranda → UI feedback.
5. Phase 5: test, uji RLS dua akun, build APK.
