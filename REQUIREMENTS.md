# REQUIREMENTS — SmartEnergy

Sumber: `Tugas_Akhir_Smart_City_Revisi (1).docx` — *Tugas Akhir Pemrograman Mobile: Pengembangan Aplikasi Mobile Berbasis Smart City* (Flutter + Supabase, Android, total 100 poin).

Studi kasus yang dipilih: **SmartEnergy – Monitoring Konsumsi Energi**
> Mencatat penggunaan listrik rumah tangga secara manual untuk mendukung penghematan energi.
> Data: nama perangkat, daya listrik, durasi penggunaan, konsumsi energi, tanggal pencatatan.

---

## 1. Mandatory requirements (fitur wajib, berbobot)

| No | Fitur | Ketentuan dari dokumen | Bobot | Status |
|----|-------|------------------------|-------|--------|
| M1 | SplashScreen | Logo dan nama aplikasi sebelum masuk halaman berikutnya | 5 | [x] |
| M2 | Authentication | Registrasi, login, logout, dan pemeriksaan sesi dengan **Supabase Auth** | 15 | [x] |
| M3 | Halaman utama | Informasi utama dan ringkasan data | 10 | [x] |
| M4 | Navigation | **BottomNavigationBar** minimal **tiga** menu | 10 | [x] |
| M5 | Create | Form penambahan data minimal **lima input** | 10 | [x] |
| M6 | Read | Menampilkan data dengan **ListView.builder** | 10 | [x] |
| M7 | Update | Mengubah data tersimpan | 10 | [x] |
| M8 | Delete | Menghapus data dengan konfirmasi **AlertDialog** | 10 | [x] |
| M9 | UI Feedback | **SnackBar**, **loading indicator**, dan **validasi input** | 5 | [x] |
| M10 | Keamanan data | **RLS** membatasi akses pada data milik pengguna sendiri | 10 | [x] |
| M11 | Build APK | **APK Debug** dapat diinstal pada smartphone | 5 | [x] |

## 2. Ketentuan teknologi (wajib)

- [x] Flutter + Dart
- [x] Supabase sebagai Backend as a Service, PostgreSQL sebagai database
- [x] Supabase Authentication + Row Level Security (RLS)
- [x] Operasi CRUD dengan asynchronous programming (`async` / `await`)
- [x] Menghasilkan APK Debug
- Tidak wajib: Laravel, perangkat IoT, sensor fisik

Arsitektur yang diminta dokumen:
`Flutter (Android APK)` ↔ HTTPS/JSON ↔ `Supabase Data API + Auth` ↔ `PostgreSQL + RLS`

## 3. Functional requirements (turunan dari fitur wajib + studi kasus)

- FR1 — Splash menampilkan logo + nama "SmartEnergy", lalu cek sesi: ada sesi → halaman utama, tidak ada → login.
- FR2 — Registrasi akun (email + password) via `supabase.auth.signUp`.
- FR3 — Login via `supabase.auth.signInWithPassword`.
- FR4 — Logout via `supabase.auth.signOut`, kembali ke halaman login.
- FR5 — Tambah catatan penggunaan listrik dengan field: nama perangkat, daya (watt), durasi (jam), tanggal pencatatan, + minimal satu input lain (lihat pertanyaan di bawah). Konsumsi energi (kWh) tercatat.
- FR6 — Daftar catatan milik user (ListView.builder), data diambil dari Supabase.
- FR7 — Edit catatan yang sudah tersimpan.
- FR8 — Hapus catatan dengan AlertDialog konfirmasi.
- FR9 — Halaman utama menampilkan ringkasan data (mis. total kWh, jumlah catatan, perangkat paling boros).
- FR10 — Setiap baris tabel menyimpan `user_id`; RLS memastikan user hanya bisa select/insert/update/delete datanya sendiri.

## 4. Non-functional requirements

- NFR1 — Berjalan di Android (diuji di HP fisik: Xiaomi 23124RA7EO, Android 15).
- NFR2 — Kredensial (anon key / URL) tidak boleh muncul di laporan; jangan commit secret.
- NFR3 — Kode mudah dipresentasikan: tiap fitur punya kode yang jelas untuk ditempel di laporan (lihat §6).
- NFR4 — Tidak boleh sekadar ganti nama/tampilan DailyNote; struktur data, form, UI, dan fungsi harus khas SmartEnergy.

## 5. UI/UX requirements

- Dari dokumen: bebas mendesain, harus disesuaikan dengan studi kasus.
- Dari instruksi proyek: minimal, clean, modern, fungsional; responsif; tidak generik (evaluasi dengan prinsip skill `unslop`).
- State yang harus ditangani: loading, empty, error.

## 6. Optional features (diizinkan dokumen, tidak wajib)

Pencarian, filter kategori, DatePicker, Google Maps, upload foto, grafik statistik, dark mode, rekomendasi berdasarkan data.
→ Hanya dikerjakan jika disetujui (lihat pertanyaan terbuka).

## 7. Kebutuhan laporan (PDF, bukan bagian aplikasi tapi memengaruhi implementasi)

Tiap baris butuh screenshot + source code (teks):
1 Splash · 2 Registrasi · 3 Login · 4 Halaman utama · 5 Bottom Navigation · 6 Create (form + insert) · 7 Read (select + ListView.builder) · 8 Update (sebelum & sesudah) · 9 Delete (AlertDialog + hasil) · 10 UI Feedback · 11 Database (struktur tabel + isi + SQL create table) · 12 RLS (policy + **uji dua akun** + SQL policy) · 13 Logout · 14 Build APK Debug (terinstal + perintah build).

Konsekuensi untuk implementasi:
- File SQL (`supabase/schema.sql`, `supabase/rls.sql`) disimpan di repo agar mudah disalin ke laporan.
- Perlu **dua akun uji** untuk membuktikan RLS.
- Header laporan: nama, NIM, kelas, nama aplikasi, studi kasus. Nama file `NIM_Nama_TugasAkhir.pdf`, maks 10 MB.

## 8. Pertanyaan terbuka

Lihat `PROGRESS.md` bagian "Menunggu keputusan".
