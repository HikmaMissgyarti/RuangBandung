import 'package:flutter/material.dart';

class BottomNav extends StatelessWidget {
  const BottomNav({super.key, required this.tab, required this.onTab});
  final int tab;
  final ValueChanged<int> onTab;

  Widget item(BuildContext c, int i, IconData ikon, String label) {
    final warna = tab == i ? Theme.of(c).colorScheme.primary : Theme.of(c).colorScheme.outline;
    return Expanded(
      child: InkWell(
        onTap: () => onTab(i),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(ikon, color: warna),
          Text(label, style: TextStyle(color: warna, fontSize: 12)),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => BottomAppBar(
        height: 72,
        padding: EdgeInsets.zero,
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        color: Theme.of(context).inputDecorationTheme.fillColor,
        child: Row(children: [
          item(context, 0, Icons.home_rounded, 'Home'),
          const SizedBox(width: 112),
          item(context, 1, Icons.event_note_rounded, 'Daftar Agenda'),
        ]),
      );
}
