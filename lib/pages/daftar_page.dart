import 'package:flutter/material.dart';
import '../models/agenda.dart';
import '../theme/app_theme.dart';
import '../widgets/agenda_card.dart';
import '../widgets/category_bar.dart';

class DaftarPage extends StatefulWidget {
  const DaftarPage({super.key, required this.data, required this.filter, required this.onKategori});
  final List<Agenda> data;
  final String? filter;
  final ValueChanged<String> onKategori;
  @override
  State<DaftarPage> createState() => _DaftarPageState();
}

class _DaftarPageState extends State<DaftarPage> {
  String cari = '';

  @override
  Widget build(BuildContext context) {
    final hasil = widget.data.where((a) =>
        a.nama.toLowerCase().contains(cari.toLowerCase()) &&
        (widget.filter == null || a.kategori == widget.filter));
    return ListView(padding: const EdgeInsets.fromLTRB(jarak, jarak, jarak, 72), children: [
      Text('Daftar Agenda', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
      const SizedBox(height: 12),
      TextField(
        decoration: const InputDecoration(hintText: 'Cari nama agenda', prefixIcon: Icon(Icons.search)),
        onChanged: (v) => setState(() => cari = v),
      ),
      const SizedBox(height: 8),
      CategoryBar(terpilih: widget.filter, onPilih: widget.onKategori),
      const SizedBox(height: 8),
      if (hasil.isEmpty)
        const Padding(
          padding: EdgeInsets.all(32),
          child: Text('Agenda tidak ditemukan.', textAlign: TextAlign.center),
        ),
      ...hasil.map((a) => AgendaCard(a, key: ValueKey(a.id), aksi: true)),
    ]);
  }
}
