import 'package:material_ui/material_ui.dart';

import 'bmkg.dart';

class HalamanCuaca extends StatefulWidget {
  const HalamanCuaca({super.key});

  @override
  State<HalamanCuaca> createState() => _HalamanCuacaState();
}

class _HalamanCuacaState extends State<HalamanCuaca> {
  final _bmkg = const LayananBmkg();
  Prakiraan? _prakiraan;
  var _sibuk = true;
  var _dariCache = false;
  String? _pesan;

  @override
  void initState() {
    super.initState();
    _muatCache();
  }

  Future<void> _muatCache() async {
    Prakiraan? data;
    String? pesan;
    try {
      data = await _bmkg.bacaCache();
    } catch (_) {
      pesan = 'Prakiraan tersimpan tidak bisa dibaca. Coba perbarui.';
    }
    if (!mounted) return;
    setState(() {
      _prakiraan = data;
      _dariCache = data != null;
      _pesan = pesan;
      _sibuk = false;
    });
  }

  Future<void> _perbarui() async {
    setState(() {
      _sibuk = true;
      _pesan = null;
    });
    try {
      final data = await _bmkg.perbarui();
      if (!mounted) return;
      setState(() {
        _prakiraan = data;
        _dariCache = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _dariCache = _prakiraan != null;
        _pesan = _dariCache
            ? 'Pembaruan gagal. Menampilkan prakiraan terakhir.'
            : 'Prakiraan belum tersedia. Periksa koneksi lalu coba lagi.';
      });
    } finally {
      if (mounted) setState(() => _sibuk = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = _prakiraan;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Kemayoran', style: Theme.of(context).textTheme.titleLarge),
        const Text('Prakiraan cuaca dari BMKG'),
        if (data != null) ...[
          Text(
            'Terbit: ${data.diperbarui.toIso8601String().substring(0, 16).replaceFirst('T', ' ')} UTC',
          ),
          if (_dariCache) const Text('Data tersimpan di perangkat'),
          if (data.entri.last.waktu.isBefore(DateTime.now()))
            const Text('Masa berlaku prakiraan ini sudah lewat.'),
        ],
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _sibuk ? null : _perbarui,
          icon: const Icon(Icons.refresh),
          label: const Text('Perbarui prakiraan'),
        ),
        if (_sibuk) const LinearProgressIndicator(),
        if (_pesan case final pesan?)
          Semantics(liveRegion: true, child: Text(pesan)),
        if (data == null && !_sibuk && _pesan == null)
          const Text(
            'Belum ada prakiraan tersimpan. Tekan Perbarui prakiraan.',
          ),
        if (data != null)
          for (final jam in data.entri)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(jam.kondisi),
              subtitle: Text('${jam.waktuWilayah} WIB'),
              trailing: Text('${jam.suhu} °C'),
            ),
      ],
    );
  }
}
