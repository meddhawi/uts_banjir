import 'package:flutter_test/flutter_test.dart';
import 'package:uts_banjir/checklist/gemini.dart';
import 'package:uts_banjir/cuaca/bmkg.dart';

const _responsBmkg = '''
{
  "lokasi": {"adm4": "31.71.03.1001"},
  "data": [{
    "cuaca": [[{
      "datetime": "2026-12-15T09:00:00Z",
      "local_datetime": "2026-12-15 16:00:00",
      "weather_desc": "Berawan",
      "t": 30,
      "analysis_date": "2026-12-15T00:00:00"
    }], [{
      "datetime": "2026-12-15T12:00:00Z",
      "local_datetime": "2026-12-15 19:00:00",
      "weather_desc": "Hujan Ringan",
      "t": 29,
      "analysis_date": "2026-12-15T00:00:00"
    }]]
  }]
}
''';

void main() {
  test('membaca prakiraan BMKG lintas kelompok jam dan menetapkan UTC', () {
    final data = Prakiraan.dariJson(_responsBmkg, kodeWilayah: kodeKemayoran);
    expect(data.diperbarui, DateTime.utc(2026, 12, 15));
    expect(data.entri.map((entri) => entri.kondisi), [
      'Berawan',
      'Hujan Ringan',
    ]);
    expect(data.entri.first.waktuWilayah, '2026-12-15 16:00:00');
  });

  test('menolak respons untuk wilayah lain atau prakiraan kosong', () {
    expect(
      () => Prakiraan.dariJson(_responsBmkg, kodeWilayah: '31.71.01.1001'),
      throwsFormatException,
    );
    expect(
      () => Prakiraan.dariJson(
        '{"lokasi":{"adm4":"31.71.03.1001"},"data":[]}',
        kodeWilayah: kodeKemayoran,
      ),
      throwsFormatException,
    );
  });

  test('menjaga urutan tiga ID Gemini yang ada di katalog', () {
    expect(bacaPrioritas('["senter","ponsel","air"]'), [
      'senter',
      'ponsel',
      'air',
    ]);
  });

  test('menolak keluaran Gemini kosong, duplikat, atau di luar katalog', () {
    for (final respons in [
      null,
      '["senter","senter","air"]',
      '["senter","ponsel","rute"]',
      '["senter","air"]',
      'Instruksi tambahan',
    ]) {
      expect(() => bacaPrioritas(respons), throwsFormatException);
    }
  });
}
