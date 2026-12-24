import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/agenda.dart';

/// Mengembalikan true jika agenda dihapus.
Future<bool> konfirmasiHapus(BuildContext context, Agenda a) async {
  final pesan = ScaffoldMessenger.of(context);
  final ya = await showDialog<bool>(
    context: context,
    builder: (d) => AlertDialog(
      title: const Text('Hapus Agenda?'),
      content: Text('Apakah kamu yakin ingin menghapus agenda ${a.nama}?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Batal')),
        FilledButton(onPressed: () => Navigator.pop(d, true), child: const Text('Hapus')),
      ],
    ),
  );
  if (ya != true) return false;
  await DatabaseHelper.hapus(a.id!);
  pesan.showSnackBar(const SnackBar(content: Text('Agenda berhasil dihapus')));
  return true;
}
