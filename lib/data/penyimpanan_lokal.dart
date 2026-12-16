import 'package:sqflite/sqflite.dart';

class PenyimpananLokal {
  PenyimpananLokal._();

  static final bersama = PenyimpananLokal._();
  Database? _database;

  Future<Database> _buka() async => _database ??= await openDatabase(
    '${await getDatabasesPath()}/siaga_banjir.db',
    version: 1,
    onCreate: (db, _) => db.execute(
      'CREATE TABLE data_lokal (kunci TEXT PRIMARY KEY, nilai TEXT NOT NULL)',
    ),
  );

  Future<String?> baca(String kunci) async {
    final db = await _buka();
    final baris = await db.query(
      'data_lokal',
      columns: ['nilai'],
      where: 'kunci = ?',
      whereArgs: [kunci],
    );
    return baris.isEmpty ? null : baris.single['nilai'] as String;
  }

  Future<void> simpan(String kunci, String nilai) async {
    final db = await _buka();
    await db.insert('data_lokal', {
      'kunci': kunci,
      'nilai': nilai,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
