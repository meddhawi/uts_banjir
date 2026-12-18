# Siaga Banjir

Aplikasi Flutter Android untuk UTS Pemrograman Bergerak. Wilayah demo yang dipakai adalah Kemayoran (`31.71.03.1001`). Dua titik pada layar evakuasi adalah **data simulasi**.

## Jalankan di Android

Perlu Flutter dengan Dart 3.14, Android SDK, dan emulator atau perangkat Android API 24 ke atas.

```sh
flutter pub get
flutter run
```

Titik, Buka Peta, cuaca, dan checklist bisa dicoba tanpa konfigurasi Firebase.

## Bagian aplikasi

| Folder | Isi |
| --- | --- |
| `lib/titik/` | Daftar titik lokal, detail koordinat, dan tombol Buka Peta. `MainActivity.kt` memvalidasi koordinat, membuka intent `geo:`, lalu beralih ke OpenStreetMap di browser jika tidak ada aplikasi peta. |
| `lib/cuaca/` | Prakiraan BMKG dari endpoint resmi per kelurahan. Tombol perbarui mengambil data terbaru. Saat pembaruan gagal, layar mempertahankan prakiraan terakhir dan menandai jika masa berlakunya lewat. |
| `lib/data/` | SQLite untuk cache BMKG per kode wilayah dan progres checklist. |
| `lib/checklist/` | Checklist luring dan opsi saran prioritas Gemini. |

## Aktifkan Gemini

1. Buat atau gunakan proyek Firebase kelompok dan daftarkan aplikasi Android `id.ac.unsia.uts_banjir`. Aktifkan Firebase AI Logic dengan Gemini Developer API.
2. Dari Firebase Console → **Project settings** → **Your apps**, unduh `google-services.json` untuk paket di atas. Dari folder `uts_banjir`, jalankan:

   ```sh
   python3 tools/siapkan_firebase.py /lokasi/google-services.json
   flutter run --dart-define-from-file=firebase.local.json
   ```

   Model bawaan adalah `gemini-3.5-flash-lite`. Skrip memilih klien yang paketnya cocok. Tambahkan `--model ID_MODEL` pada perintah Python jika proyek menggunakan model lain. Sebagai alternatif, isi `firebase.local.json` dari `firebase.example.json`.
3. Pada build debug, tekan **Minta saran Gemini** agar App Check membuat token emulator. Temukan secara lokal dengan `adb logcat -d -s DebugAppCheckProvider` lalu daftarkan token di Firebase Console → **App Check** → **Apps** → **Manage debug tokens**. Simpan token secara privat. Tekan tombol saran lagi untuk memeriksa koneksi. Build rilis memakai Play Integrity untuk aplikasi yang sudah ditandatangani.
4. Ikuti [matriks 10 skenario uji Gemini](docs/uji-respons-gemini.md). Permintaan mengirim kategori fokus dan katalog perlengkapan. Aplikasi menampilkan tiga ID unik yang ada di katalog. Status centang disimpan di perangkat.

[Firebase AI Logic](https://firebase.google.com/docs/ai-logic/get-started?api=dev) · [App Check](https://firebase.google.com/docs/ai-logic/app-check)

## Verifikasi untuk UTS

[Lihat hasil uji Android dan tangkapan layar](docs/uji-android.md).

```sh
flutter analyze
flutter test
flutter build apk --debug
```

- Buka titik yang sama dengan aplikasi peta aktif dan tanpa penangan `geo:`. Periksa pin dan jalur fallback.
- Perbarui cuaca saat online, matikan koneksi, lalu coba perbarui lagi. Uji juga saat aplikasi baru dipasang dan cache masih kosong.
- Centang item, tutup aplikasi, lalu buka ulang dalam kondisi offline.
- Kumpulkan 10 hasil uji Gemini dengan konfigurasi kelompok dan jalankan uji usabilitas dengan minimal 5 responden. Tes otomatis dalam proyek memeriksa kontrak keluaran, bukan kualitas respons Gemini.

[Sumber prakiraan BMKG](https://www.bmkg.go.id/data/prakiraan-cuaca) · [Sumber checklist Tas Siaga BNPB](https://bnpb.go.id/storage/app/media/Buku%20BNPB/Buku%20Saku%20Bencana%20BNPB.pdf#page=67)
