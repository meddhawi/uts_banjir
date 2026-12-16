import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

class TitikLokasi {
  const TitikLokasi(this.nama, this.lintang, this.bujur);

  final String nama;
  final double lintang;
  final double bujur;

  String get koordinat =>
      '${lintang.toStringAsFixed(6)}, ${bujur.toStringAsFixed(6)}';
}

const _titikSimulasi = [
  TitikLokasi('Titik simulasi A', -6.164721, 106.845384),
  TitikLokasi('Titik simulasi B', -6.162400, 106.846700),
];

// Diadaptasi dari Buka Lokasi. Nama channel ini juga digunakan MainActivity.
const _channelPeta = MethodChannel('id.ac.unsia.uts_banjir/peta');

class HalamanTitik extends StatelessWidget {
  const HalamanTitik({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      const Text(
        'Wilayah demo: Kemayoran. Titik di bawah adalah data simulasi untuk uji aplikasi.',
      ),
      const SizedBox(height: 12),
      for (final titik in _titikSimulasi)
        ListTile(
          leading: const Icon(Icons.place_outlined),
          title: Text(titik.nama),
          subtitle: Text(titik.koordinat),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.of(
            context,
          ).push(MaterialPageRoute<void>(builder: (_) => _DetailTitik(titik))),
        ),
    ],
  );
}

class _DetailTitik extends StatefulWidget {
  const _DetailTitik(this.titik);

  final TitikLokasi titik;

  @override
  State<_DetailTitik> createState() => _DetailTitikState();
}

class _DetailTitikState extends State<_DetailTitik> {
  var _membuka = false;
  String? _pesan;

  Future<void> _bukaPeta() async {
    setState(() {
      _membuka = true;
      _pesan = null;
    });

    String pesan;
    try {
      final jalur = await _channelPeta.invokeMethod<String>('bukaPeta', {
        'lintang': widget.titik.lintang,
        'bujur': widget.titik.bujur,
      });
      pesan = switch (jalur) {
        'geo' => 'Titik diteruskan ke aplikasi peta.',
        'web' => 'Titik diteruskan ke OpenStreetMap di browser.',
        _ => 'Peta tidak bisa dibuka di perangkat ini.',
      };
    } on PlatformException {
      pesan = 'Android mengalami kendala saat membuka peta.';
    } on MissingPluginException {
      pesan = 'Buka Peta tersedia di Android.';
    }

    if (!mounted) return;
    setState(() {
      _membuka = false;
      _pesan = pesan;
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.titik.nama)),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Data simulasi • Kemayoran'),
        SelectableText(widget.titik.koordinat),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _membuka ? null : _bukaPeta,
          icon: const Icon(Icons.map_outlined),
          label: Text(_membuka ? 'Membuka…' : 'Buka Peta'),
        ),
        const SizedBox(height: 8),
        const Text('Peta web memerlukan koneksi internet.'),
        if (_pesan case final pesan?)
          Semantics(liveRegion: true, child: Text(pesan)),
      ],
    ),
  );
}
