# FitSchedule (workout_app)

Aplikasi jadwal workout harian berbasis Flutter — lihat dokumentasi di folder `docs/`.

## Menjalankan aplikasi

### Windows / Android / iOS (disarankan)

```powershell
cd workout_app
flutter pub get
flutter run -d windows
```

SQLite berjalan native tanpa setup tambahan.

### Chrome / Web (eksperimental)

Web membutuhkan binary WASM yang kompatibel dengan versi paket `sqlite3`.

```powershell
cd workout_app
flutter pub get
dart run sqflite_common_ffi_web:setup
```

Jika muncul error `WebAssembly.instantiate(): Import #25 "env"`, unduh ulang `sqlite3.wasm` yang sesuai versi `sqlite3` di `pubspec.lock`:

```powershell
Invoke-WebRequest `
  -Uri "https://github.com/simolus3/sqlite3.dart/releases/download/sqlite3-3.3.3/sqlite3.wasm" `
  -OutFile "web/sqlite3.wasm"
```

Lalu jalankan ulang (bukan hot restart):

```powershell
flutter run -d chrome
```

## Fitur

- Manajemen program workout & latihan
- Jadwal harian & log workout
- Statistik progres dengan grafik
- Penyimpanan lokal (offline-first)
