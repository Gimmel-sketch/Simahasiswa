class PeminjamanBuku {
  final int id;
  final String kodeBuku;
  final String? judulBuku;
  final String tanggalPinjam;
  final String tanggalTenggat;
  final String? tanggalKembali;
  final String statusPinjam;
  final double? denda;

  PeminjamanBuku({
    required this.id,
    required this.kodeBuku,
    this.judulBuku,
    required this.tanggalPinjam,
    required this.tanggalTenggat,
    this.tanggalKembali,
    required this.statusPinjam,
    this.denda,
  });

  factory PeminjamanBuku.fromJson(Map<String, dynamic> json) {
    return PeminjamanBuku(
      id: json['id'],
      kodeBuku: json['kode_buku'] ?? '',
      judulBuku: json['judul_buku'],
      tanggalPinjam: json['tanggal_pinjam'] ?? '',
      tanggalTenggat: json['tanggal_tenggat'] ?? '',
      tanggalKembali: json['tanggal_kembali'],
      statusPinjam: json['status_pinjam'] ?? '',
      denda: (json['denda'] as num?)?.toDouble(),
    );
  }
}
