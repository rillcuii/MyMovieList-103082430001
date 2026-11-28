# MyMovieList

MyMovieList adalah aplikasi Flutter untuk mencatat film yang sudah ditonton. Pengguna dapat menyimpan informasi film, melihat ringkasan koleksi, mencari dan mengurutkan daftar, serta memakai kamera browser untuk membuat poster film.

## Identitas

- **Nama:** Muhammad Ariel Fadhillah
- **NIM:** 103082430001
- **Kelas:** [Isi kelas]

## Screenshot

Tambahkan screenshot aplikasi dari Chrome pada viewport 360 × 640 ke folder `docs/screenshots/`.

| Halaman | Screenshot |
|---|---|
| Beranda | ![Beranda MyMovieList](docs/screenshots/01-beranda.png) |
| Daftar film dan filter | ![Daftar film dengan filter](docs/screenshots/02-daftar-filter.png) |
| Dialog tambah film | ![Dialog tambah film](docs/screenshots/03-dialog-tambah.png) |
| Detail film dengan poster kamera | ![Detail film dan poster kamera](docs/screenshots/04-detail-kamera.png) |
| profil | ![profil](docs/screenshots/05-profil.png) |

## Fitur Utama

- Tiga tab utama: Beranda, Daftar Film, dan Profil.
- Beranda menampilkan jumlah film, rata-rata rating, genre terbanyak, dan hingga tiga film terbaru.
- Tambah film dengan judul, catatan, genre, rating, dan tanggal ditonton.
- Lihat detail, edit, dan hapus film.
- Validasi judul minimal dua karakter serta notifikasi untuk hasil tambah, edit, hapus, dan validasi.
- Cari judul, filter berdasarkan genre, dan urutkan berdasarkan tanggal, rating, atau judul.
- Gunakan kamera browser untuk mengambil foto dan menjadikannya poster film.
- Animasi Hero pada poster, empty state, dan pilihan tema terang/gelap.
- Form profil untuk nama, NIM, kelas, dan email.

## Teknologi

- Flutter dan Dart
- GetX (`get ^4.7.3`) untuk state management dan navigasi
- Camera plugin (`camera ^0.12.2`) untuk akses kamera
- Flutter Material 3

## Menjalankan di Chrome

Pastikan Flutter SDK dan Google Chrome sudah tersedia.

```bash
flutter pub get
flutter run -d chrome
```

Jika browser meminta izin kamera, izinkan akses untuk menguji fitur kamera. Akses kamera browser umumnya memerlukan konteks aman seperti `localhost` atau HTTPS.

## Menjalankan pemeriksaan

```bash
dart format .
flutter analyze
flutter test
```

## Catatan Penyimpanan

Saat ini data film dan biodata profil disimpan di memori selama aplikasi berjalan. Data akan kembali kosong setelah aplikasi dimulai ulang; aplikasi belum memakai database atau penyimpanan persisten.
