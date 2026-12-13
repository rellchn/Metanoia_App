# metanoia

Aplikasi nasabah Bank Sampah Saung Egang (BSSE) berbasis Flutter.

## Menjalankan Aplikasi dengan API Laravel (Debug / Lokal)

Pada mode **debug** dan **profile**, aplikasi membaca konfigurasi `API_BASE_URL` melalui `--dart-define` dengan alamat bawaan per platform:

- Web / desktop: `http://127.0.0.1:8000/api`
- Android emulator: `http://10.0.2.2:8000/api`

Contoh menjalankan di perangkat fisik lokal:

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8000/api
```

Flag `OTP_UJI` secara bawaan bernilai `true` hanya pada mode **debug**, dan bernilai `false` pada mode **profile** serta **rilis**. Untuk menonaktifkan OTP uji saat debug:

```bash
flutter run --dart-define=OTP_UJI=false
```

## Build Rilis

Pada build rilis, `API_BASE_URL` **wajib** diisi dan memakai skema `https://` (alamat `http://` ditolak kecuali menambahkan `--dart-define=ALLOW_HTTP=true`):

```bash
flutter build apk --release --dart-define=API_BASE_URL=https://domain/api
```

Jika selama masa uji rilis masih memakai verifikasi OTP uji sementara, tambahkan `--dart-define=OTP_UJI=true`:

```bash
flutter build apk --release --dart-define=API_BASE_URL=https://domain/api --dart-define=OTP_UJI=true
```

### Keystore Penandatanganan Android

Build rilis Android mewajibkan `android/key.properties` dan menolak memakai kunci debug (`key.properties tidak ditemukan` akan muncul bila file belum tersedia). Build debug dan `flutter run` tidak terpengaruh oleh syarat ini.

1. Buat keystore baru menggunakan `keytool` dan simpan di lokasi aman di luar repositori:
   ```bash
   keytool -genkey -v -keystore /path/aman/metanoia-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias metanoia
   ```
2. Buat file `android/key.properties` (jangan di-commit ke Git) dengan format berikut tanpa menyertakan sandi di repositori:
   ```properties
   storePassword=<isi_sandi_keystore>
   keyPassword=<isi_sandi_key>
   keyAlias=<nama_alias_key>
   storeFile=/path/aman/metanoia-release.jks
   ```
3. Jalankan perintah build rilis:
   ```bash
   flutter build apk --release --dart-define=API_BASE_URL=https://domain/api
   ```
4. **Cadangkan file keystore (`.jks` / `.keystore`) dan kredensialnya di luar repositori** (misalnya penyimpanan terenkripsi tim/perusahaan). Kehilangan keystore akan mencegah pembaruan aplikasi pada ID aplikasi yang sama (`id.bsse.metanoia`).

## Catatan Fitur

- Masuk dan pendaftaran nasabah baru terhubung ke endpoint `/api` backend Laravel.
- Fitur **Lupa Kata Sandi** belum tersedia pada API backend; pengguna diarahkan untuk menghubungi petugas BSSE.
