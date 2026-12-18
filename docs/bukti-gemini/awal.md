# Percobaan awal Gemini

Pada 18 Desember 2026, sembilan dari sepuluh fokus memenuhi kriteria saat diuji dengan `gemini-3.5-flash-lite` dan batas waktu 60 detik. Aplikasi memeriksa tiga ID unik setelah menerima respons. Pada tahap ini skema permintaan masih menerima larik teks tanpa membatasi pilihan ID.

G05 gagal validasi tiga kali. Aplikasi menampilkan pesan gagal tanpa mengubah centang. Log menunjukkan `FormatException: Respons prioritas Gemini tidak valid.` Log tidak menjelaskan aturan mana yang dilanggar. Lihat [percobaan pertama](G05-01.png), [kedua](G05-02.png), dan [ketiga](G05-03.png).

Sebelum beralih model, penguji juga mencatat [kendala App Check dan batas waktu Hydrogen](G01.md).

| ID | Fokus | Hasil awal (WIB) |
|---|---|---|
| G01 | Persiapan umum | air → makanan → p3k · [Sesuai · 12:10:46](G01-uji.png) |
| G02 | Antisipasi listrik padam | senter → ponsel → makanan · [Sesuai · 12:10:57](G02-uji.png) |
| G03 | Persiapan meninggalkan rumah | dokumen → ponsel → air · [Sesuai · 12:11:07](G03-uji.png) |
| G04 | Persiapan untuk gelap di malam hari | senter → ponsel → makanan · [Sesuai · 12:11:18](G04-uji.png) |
| G05 | Menjaga komunikasi | [Gagal validasi · 12:11:29](G05-01.png) |
| G06 | Menyiapkan dokumen penting | dokumen → p3k → senter · [Sesuai · 12:12:13](G06-uji.png) |
| G07 | Menyiapkan air dan makanan | air → makanan → p3k · [Sesuai · 12:12:27](G07-uji.png) |
| G08 | Fokus pada perlengkapan P3K | p3k → senter → makanan · [Sesuai · 12:12:38](G08-uji.png) |
| G09 | Menyiapkan tas untuk singgah di posko | dokumen → ponsel → air · [Sesuai · 12:12:49](G09-uji.png) |
| G10 | Memilih perlengkapan untuk tas kecil | dokumen → ponsel → p3k · [Sesuai · 12:12:59](G10-uji.png) |
