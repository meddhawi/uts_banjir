const itemChecklist = {
  'air': 'Air minum',
  'makanan': 'Makanan tahan lama',
  'senter': 'Senter dan baterai',
  'p3k': 'Kotak P3K',
  'dokumen': 'Dokumen penting',
  'ponsel': 'Ponsel dan pengisi daya',
};

enum FokusChecklist {
  umum('Persiapan umum'),
  listrik('Antisipasi listrik padam'),
  pindah('Persiapan meninggalkan rumah'),
  malam('Persiapan untuk gelap di malam hari'),
  komunikasi('Menjaga komunikasi'),
  dokumen('Menyiapkan dokumen penting'),
  logistik('Menyiapkan air dan makanan'),
  p3k('Fokus pada perlengkapan P3K'),
  posko('Menyiapkan tas untuk singgah di posko'),
  tasKecil('Memilih perlengkapan untuk tas kecil');

  const FokusChecklist(this.label);

  final String label;
}
