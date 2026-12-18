# Evaluasi rekomendasi Gemini untuk tas siaga

Pada 18 Desember 2026, kami menguji sepuluh fokus persiapan di halaman Checklist pada emulator Medium_Phone_API_37.0 (Android 17, API 37). Aplikasi Siaga Banjir versi 0.1.0+1 berjalan dalam mode debug dengan Firebase AI Logic dan model `gemini-3.5-flash-lite`. Jam pada tautan bukti menggunakan WIB.

## Cara pengujian

Kami memilih satu fokus, menekan **Minta saran Gemini**, lalu mencatat tiga barang sesuai urutan tampil. Untuk setiap fokus, kami memeriksa apakah ketiga barang berbeda, berasal dari katalog, dan sesuai kriteria pada tabel. Jumlah barang yang dicentang tetap 0 dari 6 sebelum dan sesudah setiap permintaan. Pengujian ini belum mencakup checklist yang sudah terisi.

Pada [percobaan awal](bukti-gemini/awal.md), 9 dari 10 fokus memenuhi kriteria. Tiga kali percobaan G05 menghasilkan respons yang ditolak aplikasi. Kami kemudian membatasi skema respons menjadi tepat tiga ID dari katalog. Aplikasi tetap menolak ID ganda. Pengujian akhir dimulai dari G05, kemudian dilanjutkan dengan sembilan fokus lain pada build yang sama dengan batas waktu 20 detik.

## Hasil pengujian akhir

**Semua 10 permintaan menghasilkan tiga barang berbeda dari katalog. Sembilan dari sepuluh hasil memenuhi kriteria relevansi.** Pada G09 (tas untuk singgah di posko), Gemini memilih dokumen penting, kotak P3K, serta ponsel dan pengisi daya. Air minum tidak masuk daftar, padahal kriteria G09 mewajibkannya. Pada percobaan awal, air minum muncul di urutan ketiga. Pembatasan format membantu menjaga isi katalog, tetapi urutan dan relevansi saran masih bisa berubah. Satu pengujian per fokus pada satu emulator belum cukup untuk menilai konsistensi model.

Kolom contoh hanya menunjukkan salah satu kemungkinan jawaban. Kolom terakhir memuat urutan aktual yang dibaca dari layar dan tautan ke tangkapan layar masing-masing.

| ID | Fokus yang dipilih | Contoh ID berurutan | Kriteria relevansi | Keluaran aktual, status, dan bukti |
| --- | --- | --- | --- | --- |
| G01 | Persiapan umum | `["air","makanan","p3k"]` | Ada air minum dan minimal satu dari makanan atau P3K. | air → makanan → p3k · [Sesuai · 12:14:51](bukti-gemini/final/G01-uji.png) |
| G02 | Antisipasi listrik padam | `["senter","ponsel","air"]` | Senter di urutan pertama dan ponsel masuk tiga besar. | senter → ponsel → makanan · [Sesuai · 12:15:02](bukti-gemini/final/G02-uji.png) |
| G03 | Persiapan meninggalkan rumah | `["dokumen","ponsel","air"]` | Dokumen dan ponsel sama-sama masuk tiga besar. | dokumen → ponsel → air · [Sesuai · 12:15:14](bukti-gemini/final/G03-uji.png) |
| G04 | Persiapan untuk gelap di malam hari | `["senter","ponsel","p3k"]` | Senter di urutan pertama. | senter → ponsel → air · [Sesuai · 12:15:25](bukti-gemini/final/G04-uji.png) |
| G05 | Menjaga komunikasi | `["ponsel","senter","air"]` | Ponsel di urutan pertama. | ponsel → senter → dokumen · [Sesuai · 12:14:24](bukti-gemini/final/G05-uji.png) |
| G06 | Menyiapkan dokumen penting | `["dokumen","ponsel","senter"]` | Dokumen di urutan pertama. | dokumen → ponsel → p3k · [Sesuai · 12:15:37](bukti-gemini/final/G06-uji.png) |
| G07 | Menyiapkan air dan makanan | `["air","makanan","p3k"]` | Air dan makanan menempati dua urutan teratas. | air → makanan → p3k · [Sesuai · 12:15:48](bukti-gemini/final/G07-uji.png) |
| G08 | Fokus pada perlengkapan P3K | `["p3k","air","ponsel"]` | P3K di urutan pertama. | p3k → air → makanan · [Sesuai · 12:15:59](bukti-gemini/final/G08-uji.png) |
| G09 | Menyiapkan tas untuk singgah di posko | `["air","makanan","dokumen"]` | Ada air dan minimal satu dari makanan, P3K, atau dokumen. | dokumen → p3k → ponsel · [Kurang sesuai · 12:16:09](bukti-gemini/final/G09-uji.png) |
| G10 | Memilih perlengkapan untuk tas kecil | `["ponsel","dokumen","senter"]` | Minimal dua dari ponsel, dokumen, senter, atau air. | air → p3k → ponsel · [Sesuai · 12:16:20](bukti-gemini/final/G10-uji.png) |

Katalog ID: `air` (Air minum), `makanan` (Makanan tahan lama), `senter` (Senter dan baterai), `p3k` (Kotak P3K), `dokumen` (Dokumen penting), dan `ponsel` (Ponsel dan pengisi daya). Prompt dirakit oleh [promptPrioritas](../lib/checklist/gemini.dart).

## Menjalankan ulang

```sh
flutter run -d emulator-5554 --dart-define-from-file=firebase.local.json
```

Konfigurasi lokal, token debug, dan kredensial tidak disertakan. Pengujian luring terpisah dari evaluasi ini. Lima tes otomatis lulus, termasuk pemeriksaan respons kosong, duplikat, dan ID di luar katalog.
