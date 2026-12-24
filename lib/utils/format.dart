const bulan = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli',
  'Agustus', 'September', 'Oktober', 'November', 'Desember'];

String tgl(String s) {
  final d = DateTime.parse(s);
  return '${d.day} ${bulan[d.month - 1]} ${d.year}';
}

String rupiah(int n) =>
    n == 0 ? 'Gratis' : 'Rp${'$n'.replaceAll(RegExp(r'\B(?=(\d{3})+$)'), '.')}';
