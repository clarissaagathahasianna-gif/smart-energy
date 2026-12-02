# DESIGN — SmartEnergy

Arah desain disusun mengikuti skill **unslop** (Damir Sokolovsky, CC BY 4.0): arah dulu, lalu spacing → warna → ikon → copy → tipografi → layout → detail → visual → motion.

## Direction

- **Product** — Catatan pemakaian listrik rumah tangga per perangkat, supaya penghuni rumah tahu perangkat mana yang paling boros.
- **Character** — cermat, tenang, rumahan.
- **World** — meteran kWh di dinding rumah: panel gelap, angka digit, satuan kWh kecil; kertas tagihan listrik.
- **Moments** — (1) panel "meteran" di Beranda: angka kWh bulan ini dalam digit mono amber di atas panel gelap; (2) grafik 7 hari: batang netral, hari ini amber.
- **Signature** — setiap angka energi tampil sebagai *readout*: digit tabular, satuan `kWh` kecil dan redup di sampingnya; total bulanan dengan nol redup di depan seperti meteran.

## Token

| Peran | Nilai |
|---|---|
| Background | `#F6F5F2` (netral hangat) |
| Surface | `#FFFFFF` |
| Hairline | `#E4E2DD` |
| Teks utama / sekunder / redup | `#1C1B19` / `#5C5852` / `#8A857D` |
| Tombol utama | ink `#1C1B19`, teks putih |
| Accent (amber) | `#D97706` untuk isi/batang; `#B45309` jika dipakai sebagai teks di atas terang |
| Panel meteran | `#1F1E1B`, digit `#F5B83D` |
| Bahaya | `#B42318` |

- Spacing: kelipatan 4 (4, 8, 12, 16, 20, 24, 32). Tepi halaman 20.
- Radius: kontrol 10, kartu/panel 16.
- Tipografi: Roboto bawaan, berat 400/500 (600 hanya judul besar). Semua angka kWh pakai tabular figures (lebar digit sama), bukan font mono — lihat audit #1.
- Ikon: Material *outlined*, satu ukuran (20–22), warna mengikuti teks sekunder.
- Copy: kalimat biasa (sentence case), tanpa tanda seru, tanpa sapaan "Selamat datang!", judul = nama halaman/periode.
- Motion: tidak ada animasi dekoratif; hanya transisi halaman bawaan.

## Audit unslop — Phase 3 (2 Des 2026, diuji di Xiaomi 23124RA7EO)

| # | Temuan | Perbaikan |
|---|---|---|
| 1 | Font `monospace` bawaan Android membuat koma berjarak (`9 , 62`) | Roboto + tabular figures; signature tetap lewat panel meteran, nol redup, satuan kWh kecil |
| 2 | Kartu "Perangkat teratas" menduplikasi daftar "Paling boros" | Diganti "Hari ini" + selisih vs kemarin |
| 3 | Batang peringkat ke-2/3 nyaris tak terlihat | Track `#ECEAE5`, batang `#B8B3A9`, peringkat 1 amber |
| 4 | Tanggal diulang tiap baris, teks panjang bertabrakan | Daftar dikelompokkan per tanggal + total harian (tetap `ListView.builder`) |
| 5 | Navigation bar sistem abu gelap | Edge-to-edge, navigation bar transparan |
| 6 | Splash bawaan Android hitam (mode gelap HP) | `values-night` dihapus, `values-v31` + warna `#F6F5F2` |
| 7 | Judul AppBar 16 dp, isi 20 dp | `titleSpacing: 20` (0 untuk halaman dengan tombol kembali) |
| 8 | Ikon launcher masih logo Flutter | Adaptive icon vektor: panel gelap + petir amber |

Sengaja tidak diubah: struktur halaman, urutan section, dan komponen wajib (BottomNavigationBar, ListView.builder, AlertDialog).
