# Self-hosting: Supabase, Google Login, dan Render

Rilis resmi (GitHub Pages dan APK di Releases) berjalan **offline**: tanpa
akun dan tanpa server, semua data tersimpan di perangkat. Panduan ini untuk
yang ingin menyalakan versi tersambung: login Google, sinkron progres antar
perangkat, Community lintas pengguna, dan verifikasi Meal Snap.

Semua nilai di bawah dibuat sendiri di project kamu. Repo ini tidak menyimpan
URL, key, atau secret milik siapa pun.

## Yang dinyalakan server

| Fitur | Offline (rilis) | Tersambung Supabase |
| --- | --- | --- |
| Onboarding, kartu harian, misi, XP, companion | Ya | Ya |
| Jalur rokok/vape (Habit Swap, catatan harian) | Ya | Ya |
| Login | Tidak ada | Google OAuth (PKCE) |
| Sinkron progres | Tidak | Ya, per akun, cloud jadi acuan |
| Community | Pratinjau di perangkat, post contoh berlabel | Post lintas pengguna, ditinjau dulu |
| Meal Snap | Foto langsung dihitung | Foto diverifikasi di server |
| Hapus akun | Hapus data lokal | Hapus akun dan semua barisnya di server |

## 1. Project Supabase dan Google OAuth

1. Buat project di Supabase. Aktifkan Data API dan provider **Google**
   (Authentication → Providers). Isi Client ID dan Client Secret dari
   Web OAuth client di Google Cloud. Secret hanya disimpan di Supabase.
2. Di Google Cloud → Web OAuth client:
   - Authorized redirect URI: Callback URL dari halaman provider Google di
     Supabase (`https://<project>.supabase.co/auth/v1/callback`).
   - Authorized JavaScript origins: origin web yang dipakai, misalnya
     `http://localhost:8080` dan alamat HTTPS hasil deploy.
3. Supabase → Authentication → URL Configuration:
   - Site URL: alamat web utama, dengan `/` di akhir.
   - Redirect URLs: setiap origin web dengan `/` di akhir, plus
     `com.youwell.app://login-callback/` untuk APK Android.

## 2. Migration database

Tidak ada CLI atau migrasi otomatis. Buka **SQL Editor** di project yang
benar, lalu jalankan setiap file di `supabase/migrations/` **berurutan sesuai
nama file** (tanggal di depan nama adalah urutannya). Setiap file
transaksional dan aman dijalankan pada project kosong.

Yang dibuat migration: profil alias, progres per akun dengan nomor revisi,
Community (post, reaksi, laporan, foto di bucket privat `community`),
verifikasi Meal Snap (bucket privat `meals`), dan penghapusan akun. Semua
tabel memakai Row Level Security; client hanya lewat RPC yang memeriksa
`auth.uid()`.

Beberapa fungsi bernama `admin_*` dan tabel `private.youwell_admins` berasal
dari web admin yang dipakai saat UAT. Web admin sudah tidak ada di repo, tetapi
fungsinya tetap ada di migration karena migration adalah riwayat skema. Tanpa
email di allowlist, fungsi itu menolak semua pemanggil.

Uji migration secara lokal, tanpa koneksi ke Supabase sungguhan:

```bash
npm install --prefix .tools/sql-check --no-audit --no-fund @electric-sql/pglite
node scripts/check-supabase-migrations.cjs
```

## 3. Edge Function `meal-ai-check` (opsional)

Foto Meal Snap yang menunggu lebih dari 3 jam diputuskan oleh fungsi ini
(jawaban Gemini hanya YA/TIDAK). Tanpa fungsi ini, foto tetap menunggu.

1. Supabase → Edge Functions → Deploy a new function → Via Editor, nama
   `meal-ai-check`. Tempel seluruh isi `supabase/functions/meal-ai-check/index.ts`.
   Biarkan **Verify JWT** aktif.
2. Edge Functions → Secrets: tambahkan `GEMINI_API_KEY`. `GEMINI_MODEL`
   opsional; nilai bawaannya tertulis di `index.ts`.

Parsing jawaban diuji dengan `node scripts/check-meal-ai.mts`.

## 4. Meninjau post Community dan foto makan

Post baru berstatus `pending` dan hanya terlihat oleh penulisnya sampai
disetujui. Karena web admin sudah dihapus, tinjau langsung di SQL Editor:

```sql
-- Post yang menunggu
select id, alias, body, created_at
from public.youwell_posts
where status = 'pending'
order by created_at;

-- Setujui (atau ganti 'approved' dengan 'rejected')
update public.youwell_posts
set status = 'approved', reviewed_at = now()
where id = '<id post>';
```

Foto makan diputuskan otomatis oleh `meal-ai-check` (langkah 3).

## 5. Konfigurasi Flutter

Salin contoh konfigurasi, lalu isi dua nilai publik dari Supabase →
Project Settings → API:

```bash
cp config/env/production.example.json config/env/production.json
```

```json
{
  "AUTH_ENABLED": "true",
  "SUPABASE_URL": "https://<project>.supabase.co",
  "SUPABASE_PUBLISHABLE_KEY": "sb_publishable_..."
}
```

Hanya **publishable key** yang boleh masuk ke build. Service-role key,
password database, dan Google Client Secret tidak pernah ditaruh di Flutter,
di Git, atau di environment build. File `config/env/*.json` selain contoh dan
`demo.json` diabaikan Git.

```bash
# Web lokal; buka http://localhost:8080 (origin ini harus ada di langkah 1)
flutter run -d web-server --web-port 8080 \
  --dart-define-from-file=config/env/production.json

# Android
flutter run --dart-define-from-file=config/env/production.json
flutter build apk --release --dart-define-from-file=config/env/production.json
```

Bila `AUTH_ENABLED` bernilai `true` tetapi URL atau key kosong/salah jenis,
aplikasi menampilkan pesan konfigurasi. Aplikasi tidak diam-diam berjalan
tanpa login.

## 6. Deploy web ke Render (opsional)

`render.yaml` mendefinisikan satu Static Site gratis (`youwell`) yang dibangun
oleh `scripts/render-build.sh`.

1. Render → New → Blueprint → pilih repo ini, path `render.yaml`.
2. Isi environment `SUPABASE_URL` dan `SUPABASE_PUBLISHABLE_KEY`.
   Build menolak key yang bukan `sb_publishable_`.
3. Setelah alamat `https://<nama>.onrender.com` jadi, tambahkan ke Google
   Cloud (origin) dan Supabase (Redirect URLs) seperti langkah 1, lalu deploy
   ulang.

## Checklist uji manual

1. Login Google berhasil; membatalkan login bisa dicoba lagi; refresh tetap masuk.
2. Akun A dan B punya progres terpisah; keluar tidak menampilkan data akun A.
3. Progres yang dibuat sebelum login ditawarkan untuk diimpor dan salinan lama tetap ada.
4. Tanpa koneksi, aplikasi tetap terbuka dengan cache akun.
5. Callback Android kembali ke aplikasi (perlu full rebuild setelah mengubah deep link).
6. Post akun A terlihat oleh B hanya setelah disetujui (langkah 4).
7. Hapus akun saat offline gagal tanpa menghapus apa pun; saat online, user dan semua barisnya hilang.

Tes otomatis tidak membuktikan OAuth callback atau RLS di project remote.
Itu perlu dicek dengan akun uji di project target.

Referensi: [OAuth Flutter](https://supabase.com/docs/reference/dart/auth-signinwithoauth),
[Redirect URLs](https://supabase.com/docs/guides/auth/redirect-urls),
[Row Level Security](https://supabase.com/docs/guides/database/postgres/row-level-security).
