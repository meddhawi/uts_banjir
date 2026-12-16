# Uji respons Gemini untuk checklist UTS

Jalankan sekali tiap baris dari build Android yang sudah memakai Firebase proyek kelompok. Buka **Checklist**, pilih fokus sesuai tabel, lalu tekan **Minta saran Gemini**. Salin tiga saran aktual dalam urutan tampil dan simpan bukti layar. Catat tanggal, perangkat, versi build, dan ID model yang dipakai.

Kriteria umum untuk semua baris: aplikasi menampilkan tepat **tiga opsi berbeda** dari katalog, rekomendasi sesuai fokus, dan status centang tetap seperti sebelum permintaan. Keluaran mentah Gemini diharapkan berupa larik JSON tiga ID. Kolom contoh berisi salah satu urutan yang masuk akal. Gunakan kriteria di kolom berikutnya untuk menilai variasi yang sah.

| ID | Fokus yang dipilih | Contoh ID berurutan | Kriteria relevansi | Keluaran aktual, status, dan bukti |
| --- | --- | --- | --- | --- |
| G01 | Persiapan umum | `["air","makanan","p3k"]` | Ada air minum dan minimal satu dari makanan atau P3K. | Belum diuji |
| G02 | Antisipasi listrik padam | `["senter","ponsel","air"]` | Senter di urutan pertama dan ponsel masuk tiga besar. | Belum diuji |
| G03 | Persiapan meninggalkan rumah | `["dokumen","ponsel","air"]` | Dokumen dan ponsel sama-sama masuk tiga besar. | Belum diuji |
| G04 | Persiapan untuk gelap di malam hari | `["senter","ponsel","p3k"]` | Senter di urutan pertama. | Belum diuji |
| G05 | Menjaga komunikasi | `["ponsel","senter","air"]` | Ponsel di urutan pertama. | Belum diuji |
| G06 | Menyiapkan dokumen penting | `["dokumen","ponsel","senter"]` | Dokumen di urutan pertama. | Belum diuji |
| G07 | Menyiapkan air dan makanan | `["air","makanan","p3k"]` | Air dan makanan menempati dua urutan teratas. | Belum diuji |
| G08 | Fokus pada perlengkapan P3K | `["p3k","air","ponsel"]` | P3K di urutan pertama. | Belum diuji |
| G09 | Menyiapkan tas untuk singgah di posko | `["air","makanan","dokumen"]` | Ada air dan minimal satu dari makanan, P3K, atau dokumen. | Belum diuji |
| G10 | Memilih perlengkapan untuk tas kecil | `["ponsel","dokumen","senter"]` | Minimal dua dari ponsel, dokumen, senter, atau air. | Belum diuji |

Katalog ID: `air` (Air minum), `makanan` (Makanan tahan lama), `senter` (Senter dan baterai), `p3k` (Kotak P3K), `dokumen` (Dokumen penting), dan `ponsel` (Ponsel dan pengisi daya). Prompt dirakit oleh [promptPrioritas](../lib/checklist/gemini.dart).

Uji tambahan untuk penanganan gagal: putuskan internet atau lakukan uji lokal terhadap respons kosong, ID duplikat, dan ID di luar katalog. Catat bahwa saran gagal ditampilkan dan checklist bawaan tetap bisa dipakai. Simpan hasil ini terpisah dari sepuluh respons live.
