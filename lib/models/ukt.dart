class Ukt {
  final int id;
  final String tanggalBayar;
  final double jumlahBayar;
  final int semesterDibayar;
  final String metodePembayaran;
  final String statusPembayaran;

  Ukt({
    required this.id,
    required this.tanggalBayar,
    required this.jumlahBayar,
    required this.semesterDibayar,
    required this.metodePembayaran,
    required this.statusPembayaran,
  });

  factory Ukt.fromJson(Map<String, dynamic> json) {
    return Ukt(
      id: json['id'],
      tanggalBayar: json['tanggal_bayar'] ?? '',
      jumlahBayar: (json['jumlah_bayar'] as num).toDouble(),
      semesterDibayar: json['semester_dibayar'],
      metodePembayaran: json['metode_pembayaran'] ?? '',
      statusPembayaran: json['status_pembayaran'] ?? '',
    );
  }
}
