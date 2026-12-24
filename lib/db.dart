import 'package:sqflite/sqflite.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart' as sqflite_ffi;
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart'
    as sqflite_ffi_web;
import 'package:path/path.dart';
import 'package:flutter/foundation.dart';

final berubah = ValueNotifier(0);
Database? _db;

void initializeDatabaseFactory() {
  if (kIsWeb) {
    sqflite.databaseFactory = sqflite_ffi_web.databaseFactoryFfiWeb;
    return;
  }

  final isDesktop = defaultTargetPlatform == TargetPlatform.windows ||
      defaultTargetPlatform == TargetPlatform.linux ||
      defaultTargetPlatform == TargetPlatform.macOS;
  if (isDesktop) {
    sqflite_ffi.sqfliteFfiInit();
    sqflite.databaseFactory = sqflite_ffi.databaseFactoryFfi;
  }
}

Future<Database> get db async => _db ??= await openDatabase(
      join(await getDatabasesPath(), 'ruangbandung.db'),
      version: 1,
      onCreate: (d, v) async {
        await d.execute('CREATE TABLE agenda(id INTEGER PRIMARY KEY AUTOINCREMENT,'
            'nama TEXT, kategori TEXT, lokasi TEXT, tanggal TEXT, harga INTEGER, deskripsi TEXT)');
        for (final r in [
          ['Pertunjukan Angklung', 'Budaya', 'Saung Angklung Udjo', '2027-01-20', 75000],
          ['Festival Seni Braga', 'Festival', 'Braga', '2027-01-25', 0],
          ['Festival Kuliner Sunda', 'Kuliner', 'Bandung', '2027-01-28', 0],
        ]) {
          await d.insert('agenda', {
            'nama': r[0], 'kategori': r[1], 'lokasi': r[2],
            'tanggal': r[3], 'harga': r[4], 'deskripsi': 'Contoh data agenda.'
          });
        }
      },
    );

Future<List<Map<String, Object?>>> semua() async =>
    (await db).query('agenda', orderBy: 'tanggal');

Future<void> simpan(Map<String, Object?> data, [int? id]) async {
  final d = await db;
  id == null
      ? await d.insert('agenda', data)
      : await d.update('agenda', data, where: 'id = ?', whereArgs: [id]);
  berubah.value++;
}

Future<void> hapus(int id) async {
  await (await db).delete('agenda', where: 'id = ?', whereArgs: [id]);
  berubah.value++;
}
