<div align="center">

# YouWELL

**Teman kecil untuk hidup lebih sehat, tanpa rasa dihakimi.**

Aplikasi kebiasaan sehat untuk remaja dan dewasa muda: misi harian kecil,
companion yang ikut tumbuh, dan progres yang tidak pernah dicabut.

[![CI](https://github.com/zalfredz/YouWELL/actions/workflows/ci.yml/badge.svg)](https://github.com/zalfredz/YouWELL/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/zalfredz/YouWELL?label=APK)](https://github.com/zalfredz/YouWELL/releases/latest)
[![Flutter](https://img.shields.io/badge/Flutter-3.47-02569B?logo=flutter)](https://flutter.dev)

[**Coba di browser**](https://zalfredz.github.io/YouWELL/) ·
[**Unduh APK Android**](https://github.com/zalfredz/YouWELL/releases/latest) ·
[Dokumentasi](#dokumentasi)

</div>

<table>
  <tr>
    <td><img src="docs/screenshots/home.png" alt="Halaman Hari ini dengan companion, level, dan misi" width="200"></td>
    <td><img src="docs/screenshots/daily-card.png" alt="Memilih kartu misi harian" width="200"></td>
    <td><img src="docs/screenshots/activity.png" alt="Halaman Aktivitas" width="200"></td>
    <td><img src="docs/screenshots/journey.png" alt="Perjalanan 28 hari" width="200"></td>
  </tr>
  <tr>
    <td><img src="docs/screenshots/onboarding.png" alt="Onboarding: memilih jalur" width="200"></td>
    <td><img src="docs/screenshots/habit-swap.png" alt="Habit Swap saat ingin merokok" width="200"></td>
    <td><img src="docs/screenshots/companion.png" alt="Companion dan hadiahnya" width="200"></td>
    <td><img src="docs/screenshots/community.png" alt="Community dengan post contoh" width="200"></td>
  </tr>
</table>

## Tentang

YouWELL dibuat tim TRIAD untuk mata kuliah ICT4D, Fakultas Ilmu Komputer
Universitas Indonesia (2026), lalu diuji pengguna (UAT) selama 28 hari.
Aplikasi ini membantu orang memulai kebiasaan sehat lewat langkah yang cukup
kecil untuk benar-benar dikerjakan, dengan dua jalur:

- **Better Daily Rhythm**: gerak, makan, hidrasi, dan istirahat.
- **Berhenti rokok / vape**: Habit Swap (mencoba kegiatan pengganti saat
  keinginan muncul) dan catatan konsumsi harian, dengan bahasa netral tanpa
  label atau hukuman.

Prinsip desainnya: misi kecil dengan target jelas, pengguna selalu memilih
(fokus, tempo, kartu, dan boleh menolak naik tingkat), tidak ada streak yang
putus atau XP yang dikurangi, dan untuk makan tidak ada kalori atau larangan.
Personalisasi sepenuhnya berbasis aturan yang bisa dijelaskan, tanpa machine
learning.

## Fitur

| Area | Yang bisa dilakukan |
| --- | --- |
| Onboarding | Pilih usia, jalur, tempo (Santai / Sedang / Siap gerak), opsi aktivitas ringan, alias, dan nama companion |
| Kartu harian | 5 kartu berisi 3, 3, 4, 4, dan 5 misi; ambil satu, boleh ganti sekali. Kategori yang jarang dikerjakan minggu ini muncul lebih sering |
| Tangga misi | Tiap kategori punya tangga sendiri. Tawaran naik muncul setelah kategori dikerjakan minimal 3 hari dengan penyelesaian 80% dalam seminggu, dan hanya naik kalau diterima |
| XP dan companion | XP per misi, bonus Hari Penuh +20 XP, level naik, companion berevolusi dalam 5 tahap dan membuka aksesori |
| Aktivitas | Jalan/lari dengan timer (jarak GPS di Android, durasi sesi di web), Meal Snap, hidrasi, riwayat yang bisa dikoreksi |
| Jalur rokok/vape | Persiapan pemicu dan kegiatan pengganti, Habit Swap saat keinginan muncul, hasil momen, total harian per produk, rekap mingguan |
| Perjalanan | Kalender 28 hari, ritme 4 dari 7 hari, lencana, dan rekap setelah hari ke-28. Aplikasi tetap bisa dipakai setelahnya |
| Community | Berbagi kemenangan kecil dengan alias, reaksi, laporan. Post ditinjau dulu sebelum tampil |
| Profil | Tema terang/gelap, kurangi animasi, getaran, ganti jalur, ekspor data, dan hapus data atau akun |

## Coba sekarang

**Di browser (semua perangkat).** Buka
[zalfredz.github.io/YouWELL](https://zalfredz.github.io/YouWELL/). Di iPhone,
pilih **Bagikan → Tambah ke Layar Utama** agar terbuka seperti aplikasi.

**Di Android.** Unduh `YouWELL-vX.Y.Z.apk` dari
[Releases](https://github.com/zalfredz/YouWELL/releases/latest), buka filenya,
lalu izinkan pemasangan dari sumber ini bila diminta.

Kedua versi ini berjalan **offline**: tanpa akun dan tanpa server, semua data
tersimpan di perangkat atau browser itu saja. Community tampil sebagai
pratinjau di perangkat dengan post contoh berlabel. Fitur yang butuh server
dijelaskan di [Mode build](#mode-build).

## Menjalankan dari source

Prasyarat: [Flutter](https://docs.flutter.dev/get-started/install) 3.47
(Dart 3.10 ke atas). Untuk Android, Android SDK; untuk iOS, Xcode di macOS.

```bash
git clone https://github.com/zalfredz/YouWELL.git
cd YouWELL
flutter pub get

# Web, langsung terbuka di Chrome
flutter run -d chrome --dart-define-from-file=config/env/demo.json

# Android (HP atau emulator yang terhubung)
flutter run --dart-define-from-file=config/env/demo.json

# Web dalam bingkai HP, untuk melihat tampilan mobile di layar desktop
flutter run -d chrome --dart-define-from-file=config/env/demo.json \
  --dart-define=MOBILE_PREVIEW=true
```

Build rilis:

```bash
flutter build apk --release --dart-define-from-file=config/env/demo.json
flutter build web --release --dart-define-from-file=config/env/demo.json
```

Hasilnya ada di `build/app/outputs/flutter-apk/app-release.apk` dan
`build/web/`. Folder `build/web` bisa disajikan oleh static server apa pun.

## Mode build

Semua perilaku diatur saat build lewat `--dart-define-from-file`. Kode yang
sama dipakai untuk Android, iOS, dan web.

| | Offline demo | Tersambung Supabase |
| --- | --- | --- |
| Config | `config/env/demo.json` | Salinan `config/env/production.example.json` |
| Akun | Tidak ada | Login Google (OAuth PKCE) |
| Penyimpanan | Perangkat (`shared_preferences`) | Perangkat, lalu disinkronkan per akun |
| Community | Pratinjau lokal | Post lintas pengguna, ditinjau sebelum tampil |
| Meal Snap | Foto langsung dihitung | Foto diverifikasi di server; setelah 3 jam tanpa keputusan, Gemini menjawab YA/TIDAK |
| Dipakai oleh | GitHub Pages, APK di Releases | Self-host |

Langkah lengkap versi tersambung (migration, Google OAuth, Edge Function,
Render) ada di [docs/SELF_HOSTING.md](docs/SELF_HOSTING.md).

## Arsitektur

```mermaid
flowchart LR
  UI["Widget (features/*/presentation)"] --> C[WellnessController]
  C --> R["Repository lokal<br/>shared_preferences"]
  C -. akun Supabase .-> S[ProgressSyncController]
  S -->|"RPC + revisi"| DB[("Supabase Postgres<br/>RLS")]
  UI -. Community, Meal Snap .-> DB
```

- **Local-first.** Setiap perubahan disimpan di perangkat dulu. Dengan akun,
  snapshot dikirim ke server memakai nomor revisi; bila perangkat lain lebih
  baru, salinan cloud dipakai dan salinan lokal dicadangkan. Detail di
  [docs/PROGRESS_SYNC.md](docs/PROGRESS_SYNC.md).
- **Aturan di domain, bukan di widget.** Pembuatan kartu, tangga, XP, dan
  validasi misi ada di `features/*/domain` dan `application/`, sehingga bisa
  diuji tanpa UI.
- **Server tidak dipercaya dari client.** Semua tabel memakai Row Level
  Security; client hanya memanggil RPC yang memeriksa `auth.uid()`. Build
  client hanya berisi publishable key.

```text
lib/
├── app/            bootstrap, root app, shell navigasi
├── application/    WellnessController dan use case (gamifikasi, makan, rokok/vape, sinkron, auth)
├── core/           config build, tema, adapter platform, utilitas
├── data/           model snapshot dan repository lokal
├── features/
│   ├── activity/   jalan/lari, Meal Snap, hidrasi, riwayat
│   ├── auth/       login Google, cache per akun
│   ├── community/  feed, post, reaksi, laporan
│   ├── companion/  evolusi dan hadiah
│   ├── home/       kartu harian, tangga misi
│   ├── onboarding/
│   ├── profile/
│   ├── progress/   perjalanan dan ringkasan mingguan
│   ├── reduction/  Habit Swap dan catatan rokok/vape
│   └── sync/       snapshot cloud, status, konflik
└── shared/widgets/
supabase/
├── migrations/     skema, RLS, dan RPC (dijalankan berurutan)
└── functions/      Edge Function meal-ai-check
```

## Pengujian

```bash
flutter analyze
flutter test                                   # unit dan widget test

# Migration, RLS, dan RPC di PostgreSQL in-memory (tanpa Supabase sungguhan)
npm install --prefix .tools/sql-check --no-audit --no-fund @electric-sql/pglite
node scripts/check-supabase-migrations.cjs
node scripts/check-meal-ai.mts                 # parsing jawaban Gemini
```

Tes mencakup aturan kartu dan tangga, validasi misi, XP, jalur rokok/vape,
sinkron dan konflik, kompatibilitas snapshot dari versi yang pernah dirilis
(`test/legacy_snapshots_test.dart`), serta alur UI utama dalam tema terang dan
gelap. `tool/capture_screens_test.dart` merender semua layar ke
`build/screenshots/` untuk ditinjau.

GitHub Actions menjalankan semua pemeriksaan di atas pada setiap push dan pull
request (`.github/workflows/ci.yml`).

## Rilis

| Workflow | Pemicu | Hasil |
| --- | --- | --- |
| `ci.yml` | push ke `main`, pull request | format, analyze, test, cek SQL |
| `pages.yml` | push ke `main` | web demo di GitHub Pages |
| `release.yml` | tag `v*` | APK dan zip web di GitHub Releases |

Membuat rilis baru:

```bash
git tag v1.0.0
git push origin v1.0.0
```

GitHub Pages perlu diaktifkan sekali: **Settings → Pages → Source: GitHub
Actions**.

APK rilis ditandatangani dengan debug key karena tidak didistribusikan lewat
Play Store. Akibatnya, APK dari build yang berbeda mungkin tidak bisa
dipasang menimpa versi sebelumnya; hapus aplikasi lama dulu bila diminta.

## Privasi

- Versi offline tidak mengirim data apa pun ke luar perangkat.
- Pada versi tersambung, Community memakai alias, bukan nama atau email
  Google. Catatan pribadi dan rute GPS tidak diunggah. Dari jalur rokok/vape
  hanya angka yang diunggah (total harian per produk dan jumlah Habit Swap),
  tanpa jam, pemicu, atau catatan. Server menolak field yang hanya boleh ada
  di perangkat.
- Foto Meal Snap disimpan di bucket privat sampai diputuskan, lalu dihapus.
- Hapus akun menghapus akun dan semua barisnya di server, termasuk foto.

## Dokumentasi

| Topik | Dokumen |
| --- | --- |
| Aturan misi, tangga, dan validasi | [docs/CHALLENGE_SPEC.md](docs/CHALLENGE_SPEC.md) |
| Sistem kartu harian | [docs/DAILY_CARD_SYSTEM.md](docs/DAILY_CARD_SYSTEM.md) |
| Jalur rokok dan vape | [docs/REDUCTION_UAT.md](docs/REDUCTION_UAT.md) |
| Sinkron progres | [docs/PROGRESS_SYNC.md](docs/PROGRESS_SYNC.md) |
| Self-host dengan Supabase dan Render | [docs/SELF_HOSTING.md](docs/SELF_HOSTING.md) |
| Catatan keputusan produk selama UAT | [docs/PROJECT_DECISIONS.md](docs/PROJECT_DECISIONS.md) |

## Kredit

Dikembangkan oleh tim TRIAD, ICT4D Fasilkom UI 2026. Font
[Nunito](https://fonts.google.com/specimen/Nunito) memakai SIL Open Font
License (`assets/fonts/Nunito-OFL.txt`).
