import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/agenda.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';

class FormPage extends StatefulWidget {
  const FormPage({super.key, this.lama});
  final Agenda? lama;
  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  final form = GlobalKey<FormState>();
  late final nama = TextEditingController(text: widget.lama?.nama),
      lokasi = TextEditingController(text: widget.lama?.lokasi),
      harga = TextEditingController(text: widget.lama?.harga.toString()),
      deskripsi = TextEditingController(text: widget.lama?.deskripsi),
      tanggal = TextEditingController(text: widget.lama == null ? '' : tgl(widget.lama!.tanggal));
  late String? pilih = widget.lama?.kategori;
  late DateTime? hari = DateTime.tryParse(widget.lama?.tanggal ?? '');
  bool proses = false;

  @override
  void dispose() {
    for (final c in [nama, lokasi, harga, deskripsi, tanggal]) {
      c.dispose();
    }
    super.dispose();
  }

  void info(String t) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t)));

  Widget input(String label, IconData ikon, TextEditingController c,
          {int baris = 1, TextInputType? tipe, VoidCallback? tap, String? Function(String?)? cek}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: TextFormField(
          controller: c,
          maxLines: baris,
          keyboardType: tipe,
          readOnly: tap != null,
          onTap: tap,
          decoration: InputDecoration(labelText: label, prefixIcon: Icon(ikon)),
          validator: cek ?? (v) => v!.trim().isEmpty ? '$label wajib diisi' : null,
        ),
      );

  Future<void> pilihTanggal() async {
    final d = await showDatePicker(
        context: context, initialDate: hari ?? DateTime.now(),
        firstDate: DateTime(2020), lastDate: DateTime(2035));
    if (d != null) {
      hari = d;
      tanggal.text = tgl(d.toIso8601String());
    }
  }

  Future<void> kirim() async {
    if (proses) return;
    if (!form.currentState!.validate()) {
      info('Periksa kembali data yang belum lengkap.');
      return;
    }
    setState(() => proses = true);
    try {
      await DatabaseHelper.simpan(Agenda(
        id: widget.lama?.id,
        nama: nama.text.trim(),
        kategori: pilih!,
        lokasi: lokasi.text.trim(),
        tanggal: hari!.toIso8601String().substring(0, 10),
        harga: int.parse(harga.text.trim()),
        deskripsi: deskripsi.text.trim(),
      ));
      if (!mounted) return;
      info(widget.lama == null ? 'Agenda berhasil ditambahkan' : 'Agenda berhasil diperbarui');
      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) info('Gagal menyimpan agenda: $e');
    } finally {
      if (mounted) setState(() => proses = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(widget.lama == null ? 'Tambah Agenda' : 'Edit Agenda')),
        body: Form(
          key: form,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(jarak),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              input('Nama agenda', Icons.event, nama),
              DropdownButtonFormField<String>(
                value: pilih,
                decoration: const InputDecoration(labelText: 'Kategori', prefixIcon: Icon(Icons.category)),
                items: [for (final k in kategori.keys) DropdownMenuItem(value: k, child: Text(k))],
                onChanged: (v) => pilih = v,
                validator: (v) => v == null ? 'Kategori harus dipilih' : null,
              ),
              const SizedBox(height: 14),
              input('Lokasi', Icons.place, lokasi),
              input('Tanggal pelaksanaan', Icons.calendar_month, tanggal, tap: pilihTanggal),
              input('Harga tiket', Icons.payments, harga, tipe: TextInputType.number,
                  cek: (v) => (int.tryParse(v!.trim()) ?? -1) < 0 ? 'Isi angka, tidak boleh negatif' : null),
              input('Deskripsi', Icons.notes, deskripsi, baris: 4),
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                onPressed: proses ? null : kirim,
                child: Text(proses ? 'Menyimpan...' : widget.lama == null ? 'Simpan' : 'Simpan Perubahan'),
              ),
            ]),
          ),
        ),
      );
}
