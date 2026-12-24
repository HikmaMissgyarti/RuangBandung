import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class CategoryBar extends StatelessWidget {
  const CategoryBar({super.key, required this.terpilih, required this.onPilih});
  final String? terpilih;
  final ValueChanged<String> onPilih;

  @override
  Widget build(BuildContext context) => Row(children: [
        for (final e in kategori.entries)
          Expanded(
            child: Semantics(
              button: true,
              selected: terpilih == e.key,
              child: InkWell(
                borderRadius: BorderRadius.circular(sudut),
                onTap: () => onPilih(e.key),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: terpilih == e.key ? e.value.$2 : e.value.$2.withAlpha(40),
                      child: Icon(e.value.$1, color: terpilih == e.key ? Colors.white : e.value.$2),
                    ),
                    const SizedBox(height: 6),
                    Text(e.key, style: Theme.of(context).textTheme.labelMedium),
                  ]),
                ),
              ),
            ),
          ),
      ]);
}
