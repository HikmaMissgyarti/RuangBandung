import 'package:flutter/material.dart';
import '../models/agenda.dart';
import '../pages/detail_page.dart';
import '../pages/form_page.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import 'hapus_dialog.dart';

class AgendaCard extends StatelessWidget {
  const AgendaCard(this.a, {super.key, this.aksi = false});
  final Agenda a;
  final bool aksi;

  @override
  Widget build(BuildContext context) {
    final warna = gaya(a.kategori).$2;
    final teks = Theme.of(context).textTheme;
    final d = DateTime.parse(a.tanggal);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Theme.of(context).inputDecorationTheme.fillColor,
        borderRadius: BorderRadius.circular(sudut),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailPage(a.id!))),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              Container(
                width: 66,
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(color: warna, borderRadius: BorderRadius.circular(14)),
                child: Column(children: [
                  Text('${d.day}', style: teks.headlineSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
                  Text(bulan[d.month - 1].substring(0, 3), style: teks.labelMedium?.copyWith(color: Colors.white)),
                ]),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(a.nama, maxLines: 2, overflow: TextOverflow.ellipsis, style: teks.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Row(children: [
                    Icon(Icons.place_rounded, size: 16, color: warna),
                    const SizedBox(width: 4),
                    Expanded(child: Text(a.lokasi, maxLines: 1, overflow: TextOverflow.ellipsis)),
                  ]),
                  Text(rupiah(a.harga), style: teks.labelLarge),
                ]),
              ),
              if (aksi)
                Column(children: [
                  IconButton(
                    tooltip: 'Edit',
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => FormPage(lama: a))),
                  ),
                  IconButton(
                    tooltip: 'Hapus',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => konfirmasiHapus(context, a),
                  ),
                ]),
            ]),
          ),
        ),
      ),
    );
  }
}
