import 'dart:convert';

import 'package:http/http.dart' as http;

import '../data/penyimpanan_lokal.dart';

const kodeKemayoran = '31.71.03.1001';

class EntriCuaca {
  const EntriCuaca(this.waktu, this.waktuWilayah, this.kondisi, this.suhu);

  final DateTime waktu;
  final String waktuWilayah;
  final String kondisi;
  final num suhu;
}

class Prakiraan {
  const Prakiraan(this.diperbarui, this.entri);

  final DateTime diperbarui;
  final List<EntriCuaca> entri;

  factory Prakiraan.dariJson(String json, {required String kodeWilayah}) {
    final objek = jsonDecode(json);
    if (objek is! Map<String, dynamic>) {
      throw const FormatException('Respons prakiraan tidak valid.');
    }
    final lokasi = objek['lokasi'];
    final data = objek['data'];
    if (lokasi is! Map || lokasi['adm4'] != kodeWilayah || data is! List) {
      throw const FormatException('Wilayah atau data prakiraan tidak cocok.');
    }

    final entri = <EntriCuaca>[];
    DateTime? diperbarui;
    for (final bagian in data) {
      if (bagian case {'cuaca': List hari}) {
        for (final jam in hari.whereType<List>().expand((baris) => baris)) {
          if (jam case {
            'datetime': String waktuUtc,
            'local_datetime': String waktuWilayah,
            'weather_desc': String kondisi,
            't': num suhu,
            'analysis_date': String waktuProduksi,
          }) {
            final waktu = DateTime.tryParse(waktuUtc);
            // BMKG mengirim analysis_date dalam UTC tanpa sufiks zona waktu.
            final produksi = DateTime.tryParse(
              waktuProduksi.endsWith('Z') ? waktuProduksi : '${waktuProduksi}Z',
            );
            if (waktu == null || produksi == null || kondisi.isEmpty) continue;
            entri.add(EntriCuaca(waktu, waktuWilayah, kondisi, suhu));
            if (diperbarui == null || produksi.isAfter(diperbarui)) {
              diperbarui = produksi;
            }
          }
        }
      }
    }
    if (entri.isEmpty || diperbarui == null) {
      throw const FormatException('Prakiraan BMKG kosong atau tidak valid.');
    }
    entri.sort((a, b) => a.waktu.compareTo(b.waktu));
    return Prakiraan(diperbarui, List.unmodifiable(entri));
  }
}

class LayananBmkg {
  const LayananBmkg({this.kodeWilayah = kodeKemayoran});

  final String kodeWilayah;

  String get _kunci => 'bmkg:$kodeWilayah';

  Future<Prakiraan?> bacaCache() async {
    final json = await PenyimpananLokal.bersama.baca(_kunci);
    return json == null
        ? null
        : Prakiraan.dariJson(json, kodeWilayah: kodeWilayah);
  }

  Future<Prakiraan> perbarui() async {
    final client = http.Client();
    try {
      final url = Uri.https('www.bmkg.go.id', '/publik/cuaca/$kodeWilayah');
      final respons = await client
          .get(url)
          .timeout(const Duration(seconds: 12));
      if (respons.statusCode != 200) {
        throw http.ClientException(
          'BMKG mengembalikan HTTP ${respons.statusCode}',
          url,
        );
      }
      final json = utf8.decode(respons.bodyBytes);
      final prakiraan = Prakiraan.dariJson(json, kodeWilayah: kodeWilayah);
      await PenyimpananLokal.bersama.simpan(_kunci, json);
      return prakiraan;
    } finally {
      client.close();
    }
  }
}
