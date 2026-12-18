# Pengujian Siaga Banjir di Android

Pada 18 Desember 2026, kami menguji aplikasi versi 0.1.0+1 dalam mode debug pada emulator Medium_Phone_API_37.0 (Android 17, API 37). Kami menjalankan aplikasi dengan `flutter run --dart-define-from-file=firebase.local.json`. Model bawaan yang diuji adalah `gemini-3.5-flash-lite`.

## Layar utama dan navigasi

Tab Titik menampilkan dua lokasi simulasi di Kemayoran. Ketuk nama titik untuk melihat koordinat dan membuka peta. Tombol kembali membawa pengguna ke daftar. Tab Cuaca dan Checklist dapat dibuka langsung dari bilah navigasi bawah.

| Pengujian | Hasil yang diamati | Bukti |
|---|---|---|
| Pilih titik A dan B | Detail menampilkan koordinat yang sama dengan daftar. Keduanya hanya data simulasi. | [Daftar](bukti-android/01-titik.png) · [A](bukti-android/02-detail-a.png) · [B](bukti-android/03-detail-b.png) |
| Buka Checklist dan minta saran untuk persiapan umum | Gemini menyarankan air minum, makanan tahan lama dan kotak P3K. Jumlah centang tetap 0 dari 6. | [Sebelum](bukti-android/04-checklist.png) · [Hasil](bukti-android/05-gemini.png) · [Evaluasi 10 skenario](uji-respons-gemini.md) |
| Buka Cuaca tanpa data tersimpan, putuskan jaringan dan tekan Perbarui | Aplikasi meminta pengguna memeriksa koneksi. | [Awal](bukti-android/06-cuaca.png) · [Tanpa internet](bukti-android/07-offline-kosong.png) |
| Sambungkan kembali jaringan dan perbarui cuaca | Setelah indikator pemuatan muncul, aplikasi menampilkan prakiraan BMKG Kemayoran terbit 18 Desember 2026 pukul 00.00 UTC. | [Memuat](bukti-android/08-bmkg.png) · [Prakiraan](bukti-android/10-bmkg-online.png) |

## Penyimpanan dan penggunaan tanpa internet

Kami mencentang air minum dan senter, mematikan Wi-Fi serta data seluler emulator, lalu menghentikan dan membuka ulang aplikasi tanpa menghapus data.

| Pengujian | Hasil yang diamati | Bukti |
|---|---|---|
| Buka Titik dan Cuaca | Kedua titik masih tersedia. Cuaca menampilkan data tersimpan dengan waktu terbit yang sama. | [Titik](bukti-android/11-titik-offline.png) · [Cuaca](bukti-android/12-cache.png) |
| Perbarui prakiraan tanpa jaringan | Pesan kegagalan muncul dan prakiraan sebelumnya tetap terlihat. | [Pembaruan gagal](bukti-android/13-gagal-cache.png) |
| Periksa checklist setelah membuka ulang aplikasi | Kedua centang tetap tersimpan. | [Sebelum](bukti-android/09-centang.png) · [Sesudah](bukti-android/14-checklist-offline.png) |
| Minta saran Gemini lalu lepaskan dua centang | Saran tidak tersedia. Checklist tetap dapat diubah dari 2 menjadi 0 barang siap. | [Pesan gagal](bukti-android/15-gemini-offline.png) · [Hasil perubahan](bukti-android/16-ubah-offline.png) |

## Membuka titik A setelah jaringan tersambung

Koordinat uji adalah `-6.164721, 106.845384`. Pengujian ini memeriksa cara aplikasi meneruskan lokasi simulasi.

- Saat Google Maps nonaktif, Chrome menerima URL OpenStreetMap dengan koordinat titik A. Chrome sempat menampilkan [ERR_NETWORK_CHANGED](bukti-android/17-web.png) setelah perubahan jaringan. Pada pemeriksaan berikutnya, [pin OpenStreetMap](bukti-android/18-osm.png) terlihat. Aplikasi mencatat [jalur web](bukti-android/19-kembali-web.png).
- Saat Google Maps aktif, [pin Google Maps](bukti-android/20-maps.png) menampilkan koordinat yang sesuai. Setelah kembali, aplikasi menampilkan [konfirmasi pengiriman](bukti-android/21-kembali-peta.png).

## Cakupan pengujian

Hasil ini berasal dari satu emulator. Pengujian belum mencakup koordinat di luar rentang melalui Android, prakiraan kedaluwarsa, atau uji usabilitas dengan lima responden. Antarmuka hanya menyediakan dua titik tetap. Lima tes otomatis lulus dan Flutter Analyzer tidak menemukan masalah.

Manifest gabungan build debug mencantumkan `INTERNET`, `ACCESS_NETWORK_STATE`, `com.google.android.providers.gsf.permission.READ_GSERVICES`, dan `id.ac.unsia.uts_banjir.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`. Daftar ini perlu diperiksa kembali bila menggunakan build rilis.
