# PROJECT CONTEXT — SmartEnergy

**Apa:** Aplikasi mobile Android untuk mencatat penggunaan listrik rumah tangga secara manual (nama perangkat, daya, durasi, konsumsi kWh, tanggal) guna mendukung penghematan energi.

**Untuk apa:** Tugas Akhir Pemrograman Mobile — studi kasus Smart City "SmartEnergy – Monitoring Konsumsi Energi". Nilai total 100 poin dari 11 fitur wajib (lihat `REQUIREMENTS.md`).

**Stack wajib:** Flutter + Dart, Supabase (Auth + Data API), PostgreSQL, Row Level Security. Output: APK Debug yang terinstal di smartphone.

**Prinsip kerja:**
- Penuhi semua fitur wajib dulu; fitur opsional hanya jika disetujui.
- Arsitektur sederhana dan mudah dipresentasikan (UI / logic / data dipisah secukupnya).
- UI minimal dan tidak generik; dievaluasi dengan prinsip skill `unslop`.
- Komunikasi dalam Bahasa Indonesia. Tidak mengarang hasil testing.

**Environment (dicek 2 Des 2026):**
- Flutter 3.50.1 stable, Dart 3.14.0, Android SDK 36.0.0 — `flutter doctor` OK untuk Android.
- ADB 1.0.41 tersedia; HP terdeteksi: Xiaomi `23124RA7EO` (id `f6c3a640`), Android 15 / API 35, via USB.
- Chrome tidak ada (tidak relevan, target hanya Android).

**Dokumen proyek:** `REQUIREMENTS.md`, `IMPLEMENTATION_PLAN.md` (dibuat di Phase 2), `PROGRESS.md`, `README.md`.
