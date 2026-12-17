# 🎁 KADOYU — Aplikasi E-Commerce Hadiah

KADOYU adalah aplikasi e-commerce berbasis Flutter untuk membantu pengguna menjelajahi katalog hadiah, melihat detail produk, mengelola keranjang, melakukan checkout, dan melihat informasi transaksi.

Proyek ini dikembangkan sebagai pemenuhan Ujian Akhir Semester (UAS) mata kuliah **Pemrograman Mobile** pada Program Studi Sistem Informasi, UIN Sulthan Thaha Saifuddin Jambi.

## 👨‍💻 Identitas Pengembang

| Keterangan | Informasi |
|---|---|
| Nama | Rif’an Juniardi |
| NIM | 701240087 |
| Kelas | SI 5C |
| Program Studi | Sistem Informasi |
| Fakultas | Sains dan Teknologi |
| Universitas | UIN Sulthan Thaha Saifuddin Jambi |
| Mata Kuliah | Pemrograman Mobile |

## 🎯 Latar Belakang

Mencari dan memesan hadiah dapat memerlukan beberapa langkah, mulai dari melihat pilihan produk, membandingkan informasi, mengatur jumlah barang, hingga menyampaikan data pemesanan. KADOYU menyediakan alur belanja dalam satu aplikasi agar pengguna dapat melihat produk, memasukkannya ke keranjang, mengisi data checkout, dan memeriksa transaksi dengan lebih praktis.

## ✨ Fitur Aplikasi

- **Login dan Registrasi** untuk autentikasi pengguna.
- **Katalog produk** untuk melihat pilihan hadiah.
- **Detail produk** untuk melihat informasi produk sebelum membeli.
- **Keranjang belanja** untuk melihat dan mengelola produk yang dipilih.
- **Checkout** dengan pengisian data pemesan, alamat, catatan, dan pilihan pembayaran.
- **Ringkasan pembayaran** untuk melihat subtotal, biaya pengiriman, dan total pembayaran.
- **Detail/riwayat transaksi** untuk melihat informasi pesanan yang telah dibuat.
- **Validasi formulir** untuk membantu memastikan data checkout diisi dengan benar.

## 📱 Dokumentasi Tampilan Aplikasi

Screenshot berikut merupakan dokumentasi aplikasi KADOYU.

### 1. Login
![Halaman Login](screenshots/login.jpeg)

### 2. Registrasi
![Halaman Registrasi](screenshots/registrasi.jpeg)

### 3. Katalog Produk
![Katalog Produk](screenshots/katalog-produk.jpeg)

### 4. Detail Produk
![Detail Produk](screenshots/detail-produk.jpeg)

### 5. Keranjang Belanja
![Keranjang Belanja](screenshots/keranjang.jpeg)

### 6. Form Checkout
![Form Checkout](screenshots/checkout-form.jpeg)

### 7. Pilihan Metode Pembayaran
![Metode Pembayaran](screenshots/checkout-metode-pembayaran.jpeg)

### 8. Detail Transaksi
![Detail Transaksi](screenshots/detail-transaksi.jpeg)

### 9. Riwayat Transaksi
![Riwayat Transaksi](screenshots/riwayat-transaksi.jpeg)

## 🧪 Pemeriksaan Kode

Pemeriksaan statis dilakukan menggunakan perintah:

```bash
flutter analyze
```

Hasil pemeriksaan pada dokumentasi proyek:

![Hasil Flutter Analyze](screenshots/flutter-analyze.jpeg)

## 🛠️ Teknologi

Teknologi dan paket yang digunakan dalam proyek:

- **Flutter** dan **Dart** — pengembangan aplikasi.
- **Material UI / Material Design** — komponen antarmuka.
- **Provider** — state management.
- **HTTP** — komunikasi dengan REST API.
- **Firebase Core dan Firebase Authentication** — integrasi Firebase dan autentikasi.
- **SQLite (`sqflite`)** — penyimpanan data transaksi.
- **Git dan GitHub** — version control dan repositori kode.

## 📂 Struktur Folder

```text
lib/
├── models/       # Model data aplikasi
├── providers/    # State management
├── screens/      # Halaman aplikasi
├── services/     # Layanan API dan database
├── utils/        # Fungsi pendukung
├── widgets/      # Komponen UI yang digunakan kembali
├── config.dart
├── firebase_options.dart
└── main.dart
```

## ⚙️ Cara Menjalankan Proyek

### Persyaratan

- Flutter SDK dan Dart SDK yang sesuai dengan versi proyek.
- Visual Studio Code atau Android Studio.
- Emulator/perangkat Android atau Google Chrome.
- Konfigurasi Firebase yang sesuai untuk proyek.

### Instalasi

1. Clone repository:

```bash
git clone https://github.com/USERNAME/NAMA-REPOSITORY.git
```

2. Masuk ke direktori proyek:

```bash
cd kadoyu_uas
```

3. Unduh dependency:

```bash
flutter pub get
```

4. Jalankan di perangkat Android:

```bash
flutter run
```

5. Jalankan di Chrome:

```bash
flutter run -d chrome
```

6. Periksa kualitas kode:

```bash
flutter analyze
```

> Ganti `USERNAME/NAMA-REPOSITORY` dengan alamat repository GitHub yang sebenarnya. Pastikan konfigurasi Firebase dan layanan API tersedia sebelum menjalankan aplikasi.

## 📦 Tautan Pengumpulan UAS

- **Repository GitHub (Public):** [Masukkan tautan repository GitHub di sini](https://github.com/)
- **APK Release:** [Masukkan tautan Google Drive APK di sini](https://drive.google.com/)
- **Video Presentasi:** [Masukkan tautan YouTube/Google Drive di sini](https://youtube.com/)

> Pastikan tautan APK dan video sudah diatur agar dapat dibuka oleh dosen tanpa meminta izin akses.

## 📝 Catatan

README ini mendokumentasikan identitas, tujuan, fitur, teknologi, struktur proyek, cara menjalankan aplikasi, screenshot, dan hasil `flutter analyze`. Sebelum pengumpulan, lengkapi tautan repository, APK release, dan video presentasi dengan tautan asli.

---

**Dikembangkan oleh Rif’an Juniardi**  
Program Studi Sistem Informasi — UIN Sulthan Thaha Saifuddin Jambi  
UAS Pemrograman Mobile — Kelas SI 5C
