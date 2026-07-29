class Krs {
  final int id;
  final String kodeMk;
  final String? namaMk;
  final int? sks;
  final int semesterTempuh;
  final String tahunAkademik;
  final String statusVerifikasi;
  final String? verifiedAt;
  final String? nilaiAkhir;
  final String? nilaiHuruf;

  Krs({
    required this.id,
    required this.kodeMk,
    this.namaMk,
    this.sks,
    required this.semesterTempuh,
    required this.tahunAkademik,
    required this.statusVerifikasi,
    this.verifiedAt,
    this.nilaiAkhir,
    this.nilaiHuruf,
  });

  factory Krs.fromJson(Map<String, dynamic> json) {
    return Krs(
      id: json['id'],
      kodeMk: json['kode_mk'] ?? '',
      namaMk: json['nama_mk'],
      sks: json['sks'],
      semesterTempuh: json['semester_tempuh'],
      tahunAkademik: json['tahun_akademik'] ?? '',
      statusVerifikasi: json['status_verifikasi'] ?? '',
      verifiedAt: json['verified_at'],
      nilaiAkhir: json['nilai_akhir']?.toString(),
      nilaiHuruf: json['nilai_huruf'],
    );
  }
}
