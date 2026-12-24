import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/agenda.dart';

class DatabaseHelper {
  static final berubah = ValueNotifier(0);
  static Database? _db;

  static Future<Database> get db async => _db ??= await openDatabase(
        join(await getDatabasesPath(), 'ruangbandung.db'),
        version: 1,
        onCreate: (d, v) async {
          await d.execute('CREATE TABLE agenda(id INTEGER PRIMARY KEY AUTOINCREMENT,'
              'nama TEXT, kategori TEXT, lokasi TEXT, tanggal TEXT, harga INTEGER, deskripsi TEXT)');
          const contoh = [
            Agenda(nama: 'Pertunjukan Angklung', kategori: 'Budaya', lokasi: 'Saung Angklung Udjo', tanggal: '2027-01-20', harga: 75000, deskripsi: 'Contoh data agenda.'),
            Agenda(nama: 'Festival Seni Braga', kategori: 'Festival', lokasi: 'Braga', tanggal: '2027-01-25', harga: 0, deskripsi: 'Contoh data agenda.'),
            Agenda(nama: 'Festival Kuliner Sunda', kategori: 'Kuliner', lokasi: 'Bandung', tanggal: '2027-01-28', harga: 0, deskripsi: 'Contoh data agenda.'),
          ];
          for (final a in contoh) {
            await d.insert('agenda', a.toMap());
          }
        },
      );

  static Future<List<Agenda>> semua() async =>
      (await (await db).query('agenda', orderBy: 'tanggal')).map(Agenda.fromMap).toList();

  static Future<void> simpan(Agenda a) async {
    final d = await db;
    a.id == null
        ? await d.insert('agenda', a.toMap())
        : await d.update('agenda', a.toMap(), where: 'id = ?', whereArgs: [a.id]);
    berubah.value++;
  }

  static Future<void> hapus(int id) async {
    await (await db).delete('agenda', where: 'id = ?', whereArgs: [id]);
    berubah.value++;
  }
}
