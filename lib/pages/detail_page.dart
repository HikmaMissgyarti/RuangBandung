import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/hapus_dialog.dart';
import 'form_page.dart';

class DetailPage extends StatelessWidget {
  const DetailPage(this.id, {super.key});
  final int id;

  Widget baris(IconData ikon, String label, String isi, Color warna) => ListTile(
        contentPadding: EdgeInsets.zero,
        leading: CircleAvatar(backgroundColor: warna.withAlpha(40), child: Icon(ikon, color: warna)),
        title: Text(label, style: const TextStyle(fontSize: 12)),
        subtitle: Text(isi, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Detail Agenda')),
        body: ValueListenableBuilder(
          valueListenable: DatabaseHelper.berubah,
          builder: (_, __, ___) => FutureBuilder(
            future: DatabaseHelper.semua(),
            builder: (c, s) {
              final ada = s.data?.where((e) => e.id == id);
              if (ada == null || ada.isEmpty) return const SizedBox();
              final a = ada.first;
              final (ikon, warna) = gaya(a.kategori);
              return ListView(padding: const EdgeInsets.all(jarak), children: [
                Container(
                  height: 180,
                  decoration: BoxDecoration(
                    color: warna,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(120), bottom: Radius.circular(sudut)),
                  ),
                  child: Icon(ikon, size: 88, color: Colors.white),
                ),
                const SizedBox(height: jarak),
                Text(a.nama, style: Theme.of(c).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
                baris(ikon, 'Kategori', a.kategori, warna),
                baris(Icons.calendar_month, 'Tanggal', tgl(a.tanggal), warna),
                baris(Icons.place, 'Lokasi', a.lokasi, warna),
                baris(Icons.confirmation_number, 'Harga tiket', rupiah(a.harga), warna),
                const SizedBox(height: 8),
                Text(a.deskripsi, style: const TextStyle(height: 1.6)),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () => Navigator.push(c, MaterialPageRoute(builder: (_) => FormPage(lama: a))),
                  child: const Text('Edit Agenda'),
                ),
                OutlinedButton(
                  onPressed: () async {
                    final nav = Navigator.of(context);
                    if (await konfirmasiHapus(context, a)) nav.pop();
                  },
                  child: const Text('Hapus Agenda'),
                ),
              ]);
            },
          ),
        ),
      );
}
