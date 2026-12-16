import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../data/penyimpanan_lokal.dart';
import 'gemini.dart';
import 'item_checklist.dart';

class HalamanChecklist extends StatefulWidget {
  const HalamanChecklist({super.key});

  @override
  State<HalamanChecklist> createState() => _HalamanChecklistState();
}

class _HalamanChecklistState extends State<HalamanChecklist> {
  static const _kunci = 'checklist:dicentang';
  final _penyimpanan = PenyimpananLokal.bersama;
  final _gemini = LayananGemini();

  Set<String> _dicentang = {};
  var _memuat = true;
  var _sudahMuat = false;
  var _menyimpan = false;
  var _memintaSaran = false;
  var _fokus = FokusChecklist.umum;
  List<String> _saran = const [];
  String? _pesanLokal;
  String? _pesanAi;

  @override
  void initState() {
    super.initState();
    _muatChecklist();
  }

  Future<void> _muatChecklist() async {
    setState(() {
      _memuat = true;
      _pesanLokal = null;
    });
    try {
      final tersimpan = await _penyimpanan.baca(_kunci);
      final hasil = tersimpan == null ? const [] : jsonDecode(tersimpan);
      if (hasil is! List) throw const FormatException('Checklist tidak valid.');
      if (!mounted) return;
      setState(() {
        _dicentang = hasil
            .whereType<String>()
            .where(itemChecklist.containsKey)
            .toSet();
        _sudahMuat = true;
      });
    } catch (_) {
      if (mounted) {
        setState(() => _pesanLokal = 'Checklist tersimpan tidak bisa dibaca.');
      }
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  Future<void> _ubahCentang(String id, bool centang) async {
    final berikut = {..._dicentang};
    if (centang) {
      berikut.add(id);
    } else {
      berikut.remove(id);
    }
    setState(() {
      _menyimpan = true;
      _pesanLokal = null;
    });
    try {
      await _penyimpanan.simpan(_kunci, jsonEncode(berikut.toList()));
      if (mounted) setState(() => _dicentang = berikut);
    } catch (_) {
      if (mounted) {
        setState(
          () => _pesanLokal = 'Perubahan gagal disimpan. Coba centang lagi.',
        );
      }
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
  }

  Future<void> _mintaSaran() async {
    setState(() {
      _memintaSaran = true;
      _pesanAi = null;
      _saran = const [];
    });
    try {
      final hasil = await _gemini.sarankan(_fokus);
      if (mounted) setState(() => _saran = hasil);
    } catch (_) {
      if (mounted) {
        setState(
          () => _pesanAi =
              'Saran Gemini tidak tersedia. Checklist tetap bisa dipakai.',
        );
      }
    } finally {
      if (mounted) setState(() => _memintaSaran = false);
    }
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      Text('${_dicentang.length} dari ${itemChecklist.length} siap'),
      const Text('Centang tersimpan di perangkat.'),
      if (_memuat) const LinearProgressIndicator(),
      for (final item in itemChecklist.entries)
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(item.value),
          value: _dicentang.contains(item.key),
          onChanged: !_sudahMuat || _menyimpan
              ? null
              : (nilai) => _ubahCentang(item.key, nilai ?? false),
        ),
      if (_pesanLokal case final pesan?)
        Semantics(liveRegion: true, child: Text(pesan)),
      if (!_memuat && !_sudahMuat)
        TextButton(onPressed: _muatChecklist, child: const Text('Muat ulang')),
      const Divider(),
      Text('Prioritas barang', style: Theme.of(context).textTheme.titleMedium),
      if (!_gemini.dikonfigurasi)
        const Text('Gemini belum dikonfigurasi di build ini.')
      else ...[
        const Text(
          'Gemini memilih tiga barang dari checklist berdasarkan fokus.',
        ),
        DropdownButton<FokusChecklist>(
          value: _fokus,
          isExpanded: true,
          items: [
            for (final fokus in FokusChecklist.values)
              DropdownMenuItem(value: fokus, child: Text(fokus.label)),
          ],
          onChanged: _memintaSaran
              ? null
              : (fokus) {
                  if (fokus == null) return;
                  setState(() {
                    _fokus = fokus;
                    _saran = const [];
                    _pesanAi = null;
                  });
                },
        ),
        OutlinedButton(
          onPressed: _memintaSaran ? null : _mintaSaran,
          child: const Text('Minta saran Gemini'),
        ),
      ],
      if (_memintaSaran) const LinearProgressIndicator(),
      if (_pesanAi case final pesan?)
        Semantics(liveRegion: true, child: Text(pesan)),
      if (_saran.isNotEmpty)
        for (final (index, id) in _saran.indexed)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Text('${index + 1}'),
            title: Text(itemChecklist[id]!),
          ),
    ],
  );
}
