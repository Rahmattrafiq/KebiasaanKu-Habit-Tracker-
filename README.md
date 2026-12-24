# KebiasaanKu (Habit Tracker)

Aplikasi Android untuk membangun kebiasaan belajar, olahraga, dan tidur teratur.
Pengguna mencentang kebiasaan setiap hari, melihat streak dan statistik mingguan,
serta membaca kutipan motivasi. Data tersimpan di SQLite sehingga tetap bisa dipakai
saat offline, lalu disinkronkan ke Cloud Firestore per pengguna.

Proyek Akhir Pemrograman Mobile, Ilmu Komputer (Software Engineering) 2026/2027.
Soal yang dipilih: **F. KebiasaanKu (Habit Tracker)**.
Versi: **1.0.0+1** | Application ID: `id.ac.ith.kebiasaanku` | Platform: Android.

## Anggota Kelompok dan Pembagian Tugas

| Nama | NIM | Akun GitHub | Tugas |
|---|---|---|---|
| Rahmat | 241011094 | Rahmattrafiq | SQLite, API kutipan, Firebase Auth, Firestore, sinkronisasi, widget test, skrip rilis |
| Nabila Sakinah | 241011084 | NabilahSakinah-cell | antarmuka, FCM, ikon dan splash, unit/integration test, build dan signing |

Catatan riwayat commit: commit dengan nama penulis **Dayat** dibuat oleh Rahmat
(akun `Rahmattrafiq`).

## Fitur

- Daftar dan masuk dengan email dan kata sandi (Firebase Authentication), sesi tetap aktif.
- Tambah, ubah, dan hapus kebiasaan (nama, target per minggu, jam pengingat).
- Centang harian, hitungan beruntun (streak), dan statistik mingguan.
- Kutipan motivasi dari API publik, dengan cache kutipan terakhir untuk mode offline.
- Kirim kutipan favorit ke server (operasi tulis POST pada API simulasi).
- Data lokal di SQLite dan sinkronisasi dua arah dengan Firestore (offline-first).
- Pengingat harian lewat Firebase Cloud Messaging (langganan topik `pengingat-harian`).
- Mode terang dan gelap.

Keterbatasan yang diketahui:

- Kutipan dari API berbahasa Inggris.
- Jam pengingat per kebiasaan tersimpan di data, tetapi belum dipakai untuk menjadwalkan
  notifikasi. Notifikasi dikirim dari Firebase Console (pesan uji ke perangkat atau
  kampanye ke topik).

## Teknologi

Flutter (stable) dan Dart, Provider, http, sqflite, shared_preferences, firebase_core,
firebase_auth, cloud_firestore, firebase_messaging, connectivity_plus.

## Cara Menjalankan Aplikasi

Prasyarat: Flutter SDK stable, Android SDK, dan perangkat Android atau emulator.

```bash
git clone https://github.com/Rahmattrafiq/KebiasaanKu-Habit-Tracker-.git
cd KebiasaanKu-Habit-Tracker-
flutter pub get
flutter run
```

Catatan:

- Berkas konfigurasi Firebase (`lib/firebase_options.dart` dan
  `android/app/google-services.json`) ada di repository, sehingga `flutterfire configure`
  tidak perlu dijalankan ulang. Aplikasi terhubung ke project Firebase kelompok.
- Untuk melihat konsol Firebase (Users, Firestore, Rules), akun Google harus ditambahkan
  sebagai anggota project.
- Untuk menguji notifikasi, gunakan perangkat fisik (emulator tanpa Google Play Services
  tidak menerima FCM).
- Build memakai banyak memori. Pada komputer dengan RAM kecil, tutup aplikasi lain dan
  sesuaikan `android/gradle.properties`.

## Cara Menjalankan Test

```bash
flutter analyze
flutter test                                   # unit test dan widget test
flutter test integration_test/<nama_berkas>    # integration test, butuh perangkat
flutter test --coverage                        # hasil di coverage/lcov.info
```

Hasil terakhir: `flutter analyze` tanpa masalah, `flutter test` berhasil dengan 20 tes
(semua lulus). Cakupan pada berkas yang dimuat tes: 28,6% (372 dari 1.302 baris).
Rincian: unit test [12], widget test [8], integration test [jumlah 1].
Bagian yang bergantung pada Firebase dan perangkat diuji lewat integration test dan
pengujian manual.

## Build Rilis

Penandatanganan memakai upload keystore milik pembuat build. Keystore (`*.jks`) dan
`android/key.properties` **tidak disimpan di repository** (sudah ada di `.gitignore`).

1. Buat keystore dengan `keytool` dan simpan di luar folder proyek.
2. Buat `android/key.properties` (`storePassword`, `keyPassword`, `keyAlias`, `storeFile`).
3. Jalankan skrip rilis, yang menjalankan `flutter analyze`, `flutter test`, lalu membangun
   APK dan AAB:

```powershell
powershell -ExecutionPolicy Bypass -File tool/release.ps1
```

Keluaran: `build/app/outputs/flutter-apk/app-release.apk` dan
`build/app/outputs/bundle/release/app-release.aab`. Rilis diberi tag `v1.0.0`.
Tanpa `key.properties`, build debug tetap dapat dijalankan seperti biasa.

## Endpoint API yang Dipakai

| Fungsi | Metode | Endpoint |
|---|---|---|
| Kutipan motivasi | GET | `https://dummyjson.com/quotes/random` |
| Kirim kutipan favorit | POST | `https://jsonplaceholder.typicode.com/posts` (API simulasi) |

Timeout 10 detik. Bila gagal, kutipan terakhir yang tersimpan ditampilkan.

## Struktur Data

### SQLite (`kebiasaanku.db`, versi 2)

```sql
CREATE TABLE habits (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  weekly_target INTEGER NOT NULL,
  reminder_time TEXT,
  created_at TEXT NOT NULL,
  synced INTEGER NOT NULL DEFAULT 0,
  user_id TEXT NOT NULL DEFAULT '',
  deleted INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE habit_logs (
  id TEXT PRIMARY KEY,           -- habitId_yyyy-MM-dd
  habit_id TEXT NOT NULL,
  date TEXT NOT NULL,
  done INTEGER NOT NULL DEFAULT 0,
  synced INTEGER NOT NULL DEFAULT 0,
  user_id TEXT NOT NULL DEFAULT '',
  UNIQUE (habit_id, date),
  FOREIGN KEY (habit_id) REFERENCES habits (id) ON DELETE CASCADE
);
```

`synced = 0` menandai perubahan yang belum terkirim ke cloud. `deleted = 1` adalah hapus
lunak agar penghapusan saat offline tetap sampai ke cloud. `user_id` memisahkan data
tiap akun pada satu perangkat.

### Cloud Firestore

```
users/{uid}
   fcmToken: string
   fcmInstallationId: string
   platform: string ('android')
   tokenUpdatedAt: timestamp
   installationUpdatedAt: timestamp

users/{uid}/habits/{habitId}
   name, weeklyTarget, reminderTime, createdAt, updatedAt

users/{uid}/logs/{habitId_yyyy-MM-dd}
   habitId, date, done
```

### firestore.rules
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{uid}/{document=**} {
      allow read, write: if request.auth != null && request.auth.uid == uid;
    }
  }
}

Security Rules (salinan di `firestore.rules`, dipublikasikan lewat Firebase Console):
hanya pemilik `uid` yang dapat membaca dan menulis dokumen di bawah `users/{uid}`.

### shared_preferences

`dark_mode` (bool), `last_email` (string), `last_quote` (JSON), `reminder_enabled` (bool).

## Alur Sinkronisasi (Offline-First)

1. Perubahan ditulis ke SQLite dengan `synced = 0`, tampilan langsung berubah.
2. `SyncService` mengirim baris `synced = 0` ke Firestore (timeout 10 detik) dan menandainya
   `synced = 1` bila berhasil.
3. Saat offline, baris tetap `synced = 0` dan dikirim ulang ketika koneksi kembali atau
   tombol Sinkronkan sekarang ditekan.
4. Perubahan dari cloud diterima lewat listener realtime. Data cloud tidak menimpa baris
   lokal yang belum terkirim.

## Struktur Folder

```
lib/
  main.dart, auth_gate.dart, firebase_options.dart
  models/      model data
  state/       ChangeNotifier untuk Provider
  services/    auth, cloud (Firestore), sync, kutipan (API), notifikasi (FCM)
  storage/     SQLite dan shared_preferences
  pages/       halaman aplikasi
  widgets/     komponen UI
  utils/       tema, warna, tanggal, perhitungan streak
test/          unit dan widget test (termasuk berkas fake)
integration_test/
tool/          release.ps1
assets/        fonts dan images
docs/          dokumen perancangan, proposal, bukti DevTools
```

## Keamanan

`key.properties`, keystore (`*.jks`), dan kata sandi tidak disimpan di repository maupun
laporan. Aplikasi hanya memakai data uji, bukan data pribadi nyata.

## Dokumentasi Lain
- Video demo: [https://drive.google.com/file/d/1d0YORO4ofRcHV74u4nVd7YavKgYvy_xu/view?usp=drive_link]
- tautan repository: https://github.com/Rahmattrafiq/KebiasaanKu-Habit-Tracker-.git
