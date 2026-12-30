# Pantau Meja - Dokumentasi Sistem

**Aplikasi Flutter On-Device (Android) dengan `ultralytics_yolo`**

Aplikasi pemantau status meja kafe/restoran yang berjalan sepenuhnya di perangkat Android menggunakan Flutter dan plugin `ultralytics_yolo` (model `yolo26n`), tanpa backend Python.

---

## Ringkasan Sistem

- **Deteksi objek real-time** menggunakan kamera belakang HP (tanpa menyimpan atau mengirim foto/video).
- **Area meja persegi panjang** dapat ditambah, diberi nama, dan dihapus di layar kamera; disimpan lokal di perangkat (`table_zones.json`).
- **Status meja otomatis**:
  - `TERISI` (merah) jika titik tengah-bawah kotak deteksi `"person"` (`confidence >= 0.45`) berada di dalam area meja.
  - `KOSONG` (hijau) jika tidak.
  - Status berubah setelah bertahan **5 detik**, dengan toleransi kehilangan deteksi sesaat **`< 1 detik`** agar timer tidak mudah ter-reset.
- **Daftar meja** menampilkan ringkasan dan status real-time tiap meja beserta aksi ubah nama/hapus.
- **Mode debug** menampilkan kotak deteksi terpetakan, titik tengah-bawah `"person"`, serta dimensi frame kamera vs preview layar.

---

## Teknologi yang Digunakan

- Flutter SDK & Dart
- `ultralytics_yolo` (inferensi YOLO26n on-device berbasis LiteRT/CameraX)
- `provider` (state management)
- `permission_handler` (izin kamera)
- `path_provider` (penyimpanan JSON area meja lokal)
- `wakelock_plus` (menjaga layar tetap menyala saat pemantauan)
- `flutter_localizations` & `intl` (Bahasa Indonesia `id-ID`)

---

## Struktur Proyek

```text
lib/
├── main.dart
├── common/
│   └── widgets/
│       ├── custom_button.dart
│       ├── custom_snackbar.dart
│       └── loading_indicator.dart
├── core/
│   ├── constants/
│   │   └── app_colors.dart
│   ├── theme/
│   │   └── app_theme.dart
│   └── utils/
│       └── app_localization.dart
└── features/
    └── table_monitoring/
        ├── controllers/
        │   └── table_monitoring_controller.dart
        ├── models/
        │   ├── detected_object.dart
        │   ├── normalized_rect.dart
        │   ├── table_monitor_state.dart
        │   ├── table_status.dart
        │   └── table_zone.dart
        ├── screens/
        │   ├── table_list_screen.dart
        │   └── table_monitor_screen.dart
        ├── services/
        │   └── table_zone_storage_service.dart
        ├── utils/
        │   ├── coordinate_mapper.dart
        │   ├── table_status_evaluator.dart
        │   ├── table_status_style.dart
        │   └── yolo_stream_adapter.dart
        └── widgets/
            ├── table_list_tile.dart
            ├── table_name_dialog.dart
            ├── table_status_summary_bar.dart
            ├── table_zone_editor_layer.dart
            └── table_zone_overlay.dart
```

---

## Menjalankan Aplikasi

1. **Unduh dependensi**
   ```bash
   flutter pub get
   ```

2. **Jalankan di perangkat Android**
   ```bash
   flutter run
   ```

3. **Izinkan akses kamera** saat diminta. Koneksi internet hanya diperlukan sekali pada pemakaian pertama untuk mengunduh model `yolo26n` (setelah ter-cache, deteksi berjalan sepenuhnya di perangkat).

4. **Pengujian**
   ```bash
   flutter analyze
   flutter test
   ```
