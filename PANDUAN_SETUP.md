# Panduan Setup KADOYU (UAS Pemrograman Mobile SI 5C)

Ikuti urutan ini. Sekali jalan sekitar 30-45 menit.

## 1. Buat proyek dengan package id yang diminta

```
flutter create --org id.ac.uinjambi.si5c kadoyu
cd kadoyu
```

Package id otomatis menjadi `id.ac.uinjambi.si5c.kadoyu`.
Kalau kamu sudah membuat proyek `kadoyu` sebelumnya dengan perintah biasa, hapus
folder itu lalu buat ulang dengan perintah di atas.

## 2. Salin file dari paket ini

Dari folder hasil ekstrak, salin ke dalam proyek (timpa jika ditanya):

- folder `lib/`  (hapus `lib` bawaan dulu)
- folder `test/` (menimpa `widget_test.dart` bawaan)
- folder `api/`
- folder `assets/`

## 3. Pasang paket

```
flutter pub add provider http sqflite path firebase_core firebase_auth
flutter pub add dev:flutter_launcher_icons
```

Lalu buka `pubspec.yaml`, ubah/tambah:

```yaml
version: 1.0.0+1

flutter_launcher_icons:
  android: true
  ios: false
  image_path: "assets/icon/kadoyu_icon.png"
  adaptive_icon_background: "#9b5de5"
  adaptive_icon_foreground: "assets/icon/kadoyu_foreground.png"
```

(`flutter_launcher_icons:` ditulis sejajar dengan `flutter:` dan `dependencies:`, bukan di dalamnya.)

## 4. Firebase Authentication

1. Buka console.firebase.google.com, buat proyek baru (nama bebas, mis. `kadoyu`).
2. Menu **Build > Authentication > Get started > Sign-in method**, aktifkan **Email/Password**.
3. Di terminal:
   ```
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
   Pilih proyek Firebase tadi dan platform **android**. Perintah ini menimpa
   `lib/firebase_options.dart` dan membuat `android/app/google-services.json`.
4. Buka `android/app/build.gradle.kts` (atau `build.gradle`), ubah minSdk jadi 23:
   `minSdk = 23` (Groovy: `minSdkVersion 23`). Firebase Auth butuh minimal 23.

## 5. REST API katalog (GitHub)

Katalog diambil lewat `http` dari file `api/products.json` yang di-hosting di GitHub.

1. Buat repositori publik bernama `uas-mobile-701240089-kadoyu` di akun GitHub kamu.
2. Unggah proyek (termasuk folder `api/`) ke repositori itu.
3. Buka `api/products.json` di GitHub, klik **Raw**, salin URL-nya. Bentuknya:
   `https://raw.githubusercontent.com/<username>/uas-mobile-701240089-kadoyu/main/api/products.json`
4. Tempel ke `lib/config.dart` (ganti `GANTI_USERNAME` dengan username kamu).

Sebelum langkah ini selesai, katalog akan menampilkan layar error dengan tombol
"Coba Lagi". Itu normal dan sekaligus berguna untuk demo di video.
Untuk mengubah katalog, edit `products.json` lalu commit; GitHub butuh beberapa menit memperbarui cache.

## 6. Nama dan ikon aplikasi

1. Buka `android/app/src/main/AndroidManifest.xml`, ubah `android:label="kadoyu"` menjadi `android:label="KADOYU"`.
2. Buat ikon: `dart run flutter_launcher_icons`

## 7. Jalankan

SQLite (sqflite) dan Firebase paling aman dijalankan di Android (emulator atau HP).
Jangan memakai Chrome atau Windows desktop untuk proyek ini.

```
flutter pub get
flutter analyze
flutter test
flutter run
```

## 8. Build APK release

```
flutter build apk --release
```

Hasil: `build/app/outputs/flutter-apk/app-release.apk`. Ganti nama menjadi
`KADOYU_701240089_v1.0.0.apk`, unggah ke GitHub Releases (tag `v1.0.0`) dan/atau Google Drive
(akses "Anyone with the link"). Coba pasang di HP Android sungguhan.

## Pemetaan ke syarat PDF (SI 5C)

| Syarat | Lokasi di kode |
|---|---|
| 1. Firebase Auth, login/registrasi/logout, sesi otomatis `authStateChanges()` | `screens/auth_gate.dart`, `login_page.dart`, `register_page.dart`, `services/auth_service.dart` |
| 2. Katalog REST API (`http`, `fromJson/toJson`), 4 kondisi UI, search + filter | `services/api_service.dart`, `models/product.dart`, `providers/product_provider.dart`, `screens/catalog_page.dart`, `widgets/state_views.dart` |
| 3. Detail produk | `screens/product_detail_page.dart` |
| 4. Keranjang Provider (+/-, hapus, total, badge) | `providers/cart_provider.dart`, `screens/cart_page.dart`, `screens/home_page.dart` (badge) |
| 5. Form checkout tervalidasi, tutup keyboard, pilih pembayaran | `screens/checkout_page.dart` |
| 6. Riwayat transaksi persisten SQLite | `services/database_service.dart`, `providers/order_provider.dart`, `screens/history_page.dart` |
| 7. Struktur folder, flutter analyze, nama + ikon, APK release | seluruh `lib/`, langkah 6-8 di atas |
| Pengayaan (PDF umum): unit test, CRUD + dialog konfirmasi hapus | `test/widget_test.dart`, `screens/order_detail_page.dart` |

## Yang harus kamu kerjakan sendiri

- **Commit Git bertahap**: minimal 5 commit bermakna (SI 5C), dan 10 commit di 4 hari berbeda
  bila mengikuti PDF umum. Jangan satu commit besar. Contoh urutan: setup proyek, model dan API,
  katalog, detail, keranjang Provider, checkout, SQLite riwayat, Firebase Auth, test dan ikon.
- **Screenshot** (minimal 5 layar: login, katalog, detail, keranjang, checkout, riwayat, plus layar loading dan error)
  untuk README dan laporan.
- **Uji di HP sungguhan** dan catat merek, tipe, versi Android.
- **Laporan PDF** (maks. 15 halaman, format SI 5C), **video** 7-12 menit dengan facecam, dan
  **minimal 3 log prompt AI** beserta bagian yang kamu ubah sendiri.
- **Pahami setiap file**. Dosen akan meminta penjelasan atau modifikasi kecil saat viva.
