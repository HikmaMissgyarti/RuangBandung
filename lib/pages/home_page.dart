import 'package:flutter/material.dart';
import '../models/agenda.dart';
import '../theme/app_theme.dart';
import '../widgets/agenda_card.dart';
import '../widgets/bandung_scene.dart';
import '../widgets/category_bar.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.data, required this.onKategori});
  final List<Agenda> data;
  final ValueChanged<String> onKategori;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final terbaru = [...data]..sort((a, b) => b.id!.compareTo(a.id!));
    return ListView(padding: const EdgeInsets.fromLTRB(jarak, jarak, jarak, 72), children: [
      Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Halo, Selamat Datang!'),
            Text('RuangBandung', style: teks.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
          ]),
        ),
        IconButton.filledTonal(
          tooltip: 'Ganti tema',
          icon: Icon(gelap.value ? Icons.light_mode : Icons.dark_mode),
          onPressed: gantiTema,
        ),
      ]),
      const SizedBox(height: jarak),
      ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(96), topRight: Radius.circular(sudut),
          bottomLeft: Radius.circular(sudut), bottomRight: Radius.circular(sudut),
        ),
        child: CustomPaint(
          painter: const BandungScene(),
          child: Container(
            height: 220,
            alignment: Alignment.bottomLeft,
            padding: const EdgeInsets.all(20),
            child: Text('Temukan Cerita dan\nBudaya Bandung',
                style: teks.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
          ),
        ),
      ),
      const SizedBox(height: jarak),
      CategoryBar(terpilih: null, onPilih: onKategori),
      const SizedBox(height: jarak),
      Text('Agenda terbaru', style: teks.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
      const SizedBox(height: 12),
      ...terbaru.take(3).map((a) => AgendaCard(a)),
    ]);
  }
}
