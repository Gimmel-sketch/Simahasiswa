class Presensi {
  final int id;
  final String? kodeMk;
  final String? namaMk;
  final String tanggal;
  final int pertemuanKe;
  final String status;
  final String? keterangan;

  Presensi({
    required this.id,
    this.kodeMk,
    this.namaMk,
    required this.tanggal,
    required this.pertemuanKe,
    required this.status,
    this.keterangan,
  });

  factory Presensi.fromJson(Map<String, dynamic> json) {
    return Presensi(
      id: json['id'],
      kodeMk: json['kode_mk'],
      namaMk: json['nama_mk'],
      tanggal: json['tanggal'] ?? '',
      pertemuanKe: json['pertemuan_ke'],
      status: json['status'] ?? '',
      keterangan: json['keterangan'],
    );
  }
}
