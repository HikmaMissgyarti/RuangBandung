import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'db.dart';

const hijau = Color(0xFF1E4D40), bata = Color(0xFFC86D51);
const kategori = ['Wisata', 'Budaya', 'Festival', 'Kuliner'];
const bulan = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];
final gelap = ValueNotifier(false);
typedef Agenda = Map<String, Object?>;

String tgl(Object? s) {
  final d = DateTime.parse('$s');
  return '${d.day} ${bulan[d.month - 1]} ${d.year}';
}

String rupiah(Object? n) =>
    n == 0 ? 'Gratis' : 'Rp${'$n'.replaceAll(RegExp(r'\B(?=(\d{3})+$)'), '.')}';

void buka(BuildContext c, Widget w) =>
    Navigator.push(c, MaterialPageRoute(builder: (_) => w));

void info(BuildContext c, String t) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(t)));

Future<void> konfirmasiHapus(
  BuildContext c,
  Agenda a, {
  bool tutup = false,
}) async {
  final ya = await showDialog<bool>(
    context: c,
    builder: (d) => AlertDialog(
      title: const Text('Hapus Agenda?'),
      content: Text('Apakah kamu yakin ingin menghapus agenda ${a['nama']}?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(d, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(d, true),
          child: const Text('Hapus'),
        ),
      ],
    ),
  );
  if (ya != true) return;
  await hapus(a['id'] as int);
  if (!c.mounted) return;
  info(c, 'Agenda berhasil dihapus');
  if (tutup) Navigator.pop(c);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  initializeDatabaseFactory();

  final p = await SharedPreferences.getInstance();
  gelap.value = p.getBool('gelap') ?? false;

  runApp(const App());
}

ThemeData tema(Brightness b) {
  final t = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: hijau,
      brightness: b,
    ).copyWith(secondary: bata, primary: b == Brightness.light ? hijau : null),
  );
  return t.copyWith(
    textTheme: GoogleFonts.plusJakartaSansTextTheme(t.textTheme),
  );
}

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: gelap,
    builder: (_, g, __) => MaterialApp(
      title: 'RuangBandung',
      debugShowCheckedModeBanner: false,
      theme: tema(Brightness.light),
      darkTheme: tema(Brightness.dark),
      themeMode: g ? ThemeMode.dark : ThemeMode.light,
      home: const Splash(),
    ),
  );
}

class Splash extends StatefulWidget {
  const Splash({super.key});
  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 2), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const Utama()),
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const Scaffold(
    backgroundColor: hijau,
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.temple_hindu, size: 88, color: bata),
          SizedBox(height: 16),
          Text(
            'RuangBandung',
            style: TextStyle(
              fontSize: 30,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Jelajahi Wisata dan Budaya Kota Bandung',
            style: TextStyle(color: Colors.white70),
          ),
        ],
      ),
    ),
  );
}

class Utama extends StatefulWidget {
  const Utama({super.key});
  @override
  State<Utama> createState() => _UtamaState();
}

class _UtamaState extends State<Utama> {
  int tab = 0;
  String cari = '';
  String? filter;
  List<Agenda> data = [];

  @override
  void initState() {
    super.initState();
    muat();
    berubah.addListener(muat);
  }

  @override
  void dispose() {
    berubah.removeListener(muat);
    super.dispose();
  }

  Future<void> muat() async {
    final d = await semua();
    if (mounted) setState(() => data = d);
  }

  Widget chip(String k) => ChoiceChip(
    label: Text(k),
    selected: tab == 1 && filter == k,
    onSelected: (_) => setState(() {
      filter = filter == k && tab == 1 ? null : k;
      tab = 1;
    }),
  );

  Widget kartu(Agenda a, {bool aksi = false}) => Card(
    child: ListTile(
      contentPadding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      title: Text(
        '${a['nama']}',
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Text('${a['kategori']}, ${a['lokasi']}\n${tgl(a['tanggal'])}'),
      onTap: () => buka(context, Detail(a['id'] as int)),
      trailing: aksi
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Edit',
                  icon: const Icon(Icons.edit),
                  onPressed: () => buka(context, Formulir(a)),
                ),
                IconButton(
                  tooltip: 'Hapus',
                  icon: const Icon(Icons.delete),
                  onPressed: () => konfirmasiHapus(context, a),
                ),
              ],
            )
          : const Icon(Icons.chevron_right),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final hasil = data
        .where(
          (a) =>
              '${a['nama']}'.toLowerCase().contains(cari.toLowerCase()) &&
              (filter == null || a['kategori'] == filter),
        )
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(tab == 0 ? 'RuangBandung' : 'Daftar Agenda'),
        actions: [
          IconButton(
            tooltip: 'Ganti tema',
            icon: Icon(gelap.value ? Icons.light_mode : Icons.dark_mode),
            onPressed: () async {
              gelap.value = !gelap.value;
              (await SharedPreferences.getInstance()).setBool(
                'gelap',
                gelap.value,
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (tab == 0) ...[
            const Text('Halo, Selamat Datang!'),
            const SizedBox(height: 12),
            Container(
              height: 160,
              alignment: Alignment.bottomLeft,
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: hijau,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(80),
                  bottomRight: Radius.circular(24),
                ),
              ),
              child: const Text(
                'Temukan Cerita dan\nBudaya Bandung',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Wrap(spacing: 8, children: kategori.map(chip).toList()),
            const SizedBox(height: 16),
            Text(
              'Agenda terbaru',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            ...([...data]
                  ..sort((a, b) => (b['id'] as int).compareTo(a['id'] as int)))
                .take(3)
                .map(kartu),
          ] else ...[
            TextFormField(
              initialValue: cari,
              decoration: const InputDecoration(
                hintText: 'Cari nama agenda',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (v) => setState(() => cari = v),
            ),
            const SizedBox(height: 8),
            Wrap(spacing: 8, children: kategori.map(chip).toList()),
            if (hasil.isEmpty)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'Agenda tidak ditemukan.',
                  textAlign: TextAlign.center,
                ),
              ),
            ...hasil.map((a) => kartu(a, aksi: true)),
          ],
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) =>
            i == 2 ? buka(context, const Formulir()) : setState(() => tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.list), label: 'Daftar Agenda'),
          NavigationDestination(
            icon: Icon(Icons.add_circle),
            label: 'Tambah Agenda',
          ),
        ],
      ),
    );
  }
}

class Detail extends StatelessWidget {
  const Detail(this.id, {super.key});
  final int id;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Detail Agenda')),
    body: ValueListenableBuilder(
      valueListenable: berubah,
      builder: (_, __, ___) => FutureBuilder(
        future: semua(),
        builder: (c, s) {
          final ada = s.data?.where((e) => e['id'] == id);
          if (ada == null || ada.isEmpty) return const SizedBox();
          final a = ada.first;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text('${a['nama']}', style: Theme.of(c).textTheme.headlineMedium),
              const SizedBox(height: 16),
              Text(
                'Kategori: ${a['kategori']}\nTanggal: ${tgl(a['tanggal'])}\n'
                'Lokasi: ${a['lokasi']}\nHarga tiket: ${rupiah(a['harga'])}',
                style: const TextStyle(height: 2),
              ),
              const SizedBox(height: 16),
              Text('${a['deskripsi']}'),
              const SizedBox(height: 32),
              FilledButton(
                onPressed: () => buka(c, Formulir(a)),
                child: const Text('Edit Agenda'),
              ),
              OutlinedButton(
                onPressed: () => konfirmasiHapus(context, a, tutup: true),
                child: const Text('Hapus Agenda'),
              ),
            ],
          );
        },
      ),
    ),
  );
}

class Formulir extends StatefulWidget {
  const Formulir([this.lama, Key? key]) : super(key: key);
  final Agenda? lama;
  @override
  State<Formulir> createState() => _FormulirState();
}

class _FormulirState extends State<Formulir> {
  final form = GlobalKey<FormState>();
  late final nama = isi('nama'),
      lokasi = isi('lokasi'),
      harga = isi('harga'),
      deskripsi = isi('deskripsi'),
      tanggal = TextEditingController(
        text: widget.lama == null ? '' : tgl(widget.lama!['tanggal']),
      );
  late String? pilih = widget.lama?['kategori'] as String?;
  late DateTime? hari = DateTime.tryParse('${widget.lama?['tanggal']}');
  bool proses = false;

  TextEditingController isi(String k) =>
      TextEditingController(text: '${widget.lama?[k] ?? ''}');

  @override
  void dispose() {
    for (final c in [nama, lokasi, harga, deskripsi, tanggal]) {
      c.dispose();
    }
    super.dispose();
  }

  Widget input(
    String label,
    TextEditingController c, {
    int baris = 1,
    TextInputType? tipe,
    VoidCallback? tap,
    String? Function(String?)? cek,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: TextFormField(
      controller: c,
      maxLines: baris,
      keyboardType: tipe,
      readOnly: tap != null,
      onTap: tap,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      validator: cek ?? (v) => v!.trim().isEmpty ? '$label wajib diisi' : null,
    ),
  );

  Future<void> pilihTanggal() async {
    final d = await showDatePicker(
      context: context,
      initialDate: hari ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (d != null) {
      hari = d;
      tanggal.text = tgl(d.toIso8601String());
    }
  }

  Future<void> kirim() async {
    if (proses) return;

    if (!form.currentState!.validate()) {
      info(context, 'Periksa kembali data yang belum lengkap.');
      return;
    }

    if (hari == null) {
      info(context, 'Silakan pilih tanggal agenda.');
      return;
    }

    setState(() => proses = true);

    try {
      await simpan({
        'nama': nama.text.trim(),
        'kategori': pilih,
        'lokasi': lokasi.text.trim(),
        'tanggal': hari!.toIso8601String().substring(0, 10),
        'harga': int.parse(harga.text.trim()),
        'deskripsi': deskripsi.text.trim(),
      }, widget.lama?['id'] as int?);

      if (!mounted) return;

      info(
        context,
        widget.lama == null
            ? 'Agenda berhasil ditambahkan'
            : 'Agenda berhasil diperbarui',
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      info(context, 'Gagal menyimpan agenda: $e');
    } finally {
      if (mounted) {
        setState(() => proses = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.lama == null ? 'Tambah Agenda' : 'Edit Agenda'),
    ),
    body: Form(
      key: form,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            input('Nama agenda', nama),
            DropdownButtonFormField<String>(
              value: pilih,
              decoration: const InputDecoration(
                labelText: 'Kategori',
                border: OutlineInputBorder(),
              ),
              items: [
                for (final k in kategori)
                  DropdownMenuItem(value: k, child: Text(k)),
              ],
              onChanged: (v) => pilih = v,
              validator: (v) => v == null ? 'Kategori harus dipilih' : null,
            ),
            const SizedBox(height: 14),
            input('Lokasi', lokasi),
            input('Tanggal pelaksanaan', tanggal, tap: pilihTanggal),
            input(
              'Harga tiket',
              harga,
              tipe: TextInputType.number,
              cek: (v) => (int.tryParse(v!) ?? -1) < 0
                  ? 'Isi angka, tidak boleh negatif'
                  : null,
            ),
            input('Deskripsi', deskripsi, baris: 4),
            FilledButton(
              onPressed: proses ? null : kirim,
              child: Text(
                proses
                    ? 'Menyimpan...'
                    : widget.lama == null
                    ? 'Simpan'
                    : 'Simpan Perubahan',
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
