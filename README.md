# FruitScan 🍎

Aplikasi Flutter untuk mengenali **20 jenis buah** dari foto atau kamera, lalu menampilkan **informasi gizi**-nya. Model klasifikasi (TensorFlow Lite) berjalan **langsung di perangkat**, tanpa server dan tanpa internet.

Dibuat sebagai proyek mata kuliah Kecerdasan Buatan (UIN Salatiga).

## Fitur
- Scan buah dari **galeri** atau **kamera langsung**
- Hasil klasifikasi beserta tingkat keyakinan dan **informasi gizi** (`assets/data/gizi_buah.json`)
- **Riwayat** pemindaian dan halaman **statistik**
- Akun lokal: daftar, masuk, dan profil
- Halaman Tentang, FAQ, Kebijakan Privasi, dan Syarat & Ketentuan

## Buah yang dikenali (20)
Alpukat, Anggur, Apel, Buah Naga, Jambu Biji, Jeruk, Kelapa, Kiwi, Kurma, Lemon, Mangga, Manggis, Nanas, Pepaya, Persik, Pisang, Rambutan, dan lainnya (daftar lengkap di `assets/data/labels.json`).

## Teknologi
Flutter · `tflite_flutter` · `camera` · `image_picker` · `image` · `shared_preferences` · `path_provider`

## Menjalankan
```bash
flutter pub get
flutter run        # perangkat Android/iOS atau emulator
```

## Struktur
```
lib/        halaman aplikasi (scan, kamera, hasil, riwayat, statistik, profil, dll.)
assets/
  models/   model_buah.tflite
  data/     labels.json, gizi_buah.json
```

## Batasan (jujur)
- **Login hanya demo lokal**: akun disimpan di `SharedPreferences` di perangkat dan **kata sandi tersimpan sebagai teks biasa**. Jangan dipakai untuk data nyata; untuk produksi gunakan backend autentikasi dan hashing.
- **Belum mendukung Web** (kode memakai `dart:io`). Platform yang dituju: Android dan iOS.
- Akurasi model terbatas pada 20 kelas di atas dan belum dievaluasi secara formal di repo ini.
- Belum ada tes otomatis yang bermakna.
