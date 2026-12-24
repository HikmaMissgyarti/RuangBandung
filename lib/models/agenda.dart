class Agenda {
  const Agenda({this.id, required this.nama, required this.kategori, required this.lokasi,
      required this.tanggal, required this.harga, required this.deskripsi});

  final int? id;
  final String nama, kategori, lokasi, tanggal, deskripsi;
  final int harga;

  factory Agenda.fromMap(Map<String, Object?> m) => Agenda(
        id: m['id'] as int,
        nama: '${m['nama']}',
        kategori: '${m['kategori']}',
        lokasi: '${m['lokasi']}',
        tanggal: '${m['tanggal']}',
        harga: m['harga'] as int,
        deskripsi: '${m['deskripsi']}',
      );

  Map<String, Object?> toMap() => {
        'nama': nama, 'kategori': kategori, 'lokasi': lokasi,
        'tanggal': tanggal, 'harga': harga, 'deskripsi': deskripsi,
      };
}
