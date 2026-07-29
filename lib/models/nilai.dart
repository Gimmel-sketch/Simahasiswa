class Nilai {
  final String? kodeMk;
  final String? namaMk;
  final int? sks;
  final String? nilaiTugas;
  final String? nilaiUts;
  final String? nilaiUas;
  final String? nilaiAkhir;
  final String? nilaiHuruf;

  Nilai({
    this.kodeMk,
    this.namaMk,
    this.sks,
    this.nilaiTugas,
    this.nilaiUts,
    this.nilaiUas,
    this.nilaiAkhir,
    this.nilaiHuruf,
  });

  factory Nilai.fromJson(Map<String, dynamic> json) {
    return Nilai(
      kodeMk: json['kode_mk'],
      namaMk: json['nama_mk'],
      sks: json['sks'],
      nilaiTugas: json['nilai_tugas']?.toString(),
      nilaiUts: json['nilai_uts']?.toString(),
      nilaiUas: json['nilai_uas']?.toString(),
      nilaiAkhir: json['nilai_akhir']?.toString(),
      nilaiHuruf: json['nilai_huruf'],
    );
  }
}
