# Aturan Proyek Migrasi ReUse (Kotlin -> Flutter)
- **Sumber Referensi:** Baca seluruh logika, layout XML, dan skema database dari `./pemob-proyek-uts-kotlin/`. Dilarang mengubah isi folder ini.
- **Target Output:** Seluruh kode Dart/Flutter hanya ditulis di dalam folder `./reuse/`.
- **Tech Stack Wajib:**
  - Backend & Database Utama: Supabase / Firebase melalui REST API / SDK resmi (hapus total SQLite lama).
  - Local Storage & Caching: **Hive** (khusus untuk menyimpan session/token, cache daftar barang offline, dan keranjang sementara).
  - Arsitektur Folder di `./reuse/lib/`: pisahkan ke `models/`, `services/` (API & Hive), `providers/`, dan `screens/`.
- **Validasi:** Setiap selesai membuat atau mengubah fitur, jalankan `flutter analyze` di dalam `./reuse` untuk memastikan nol error sebelum lanjut ke tahap berikutnya.