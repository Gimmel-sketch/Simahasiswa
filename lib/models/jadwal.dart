class Jadwal {
  final int id;
  final String kodeMk;
  final String? namaMk;
  final int? sks;
  final String? dosen;
  final String? ruangan;
  final String? kelas;
  final String hari;
  final String jamMulai;
  final String jamSelesai;
  final int semester;
  final String tahunAkademik;

  Jadwal({
    required this.id,
    required this.kodeMk,
    this.namaMk,
    this.sks,
    this.dosen,
    this.ruangan,
    this.kelas,
    required this.hari,
    required this.jamMulai,
    required this.jamSelesai,
    required this.semester,
    required this.tahunAkademik,
  });

  factory Jadwal.fromJson(Map<String, dynamic> json) {
    return Jadwal(
      id: json['id'],
      kodeMk: json['kode_mk'] ?? '',
      namaMk: json['nama_mk'],
      sks: json['sks'],
      dosen: json['dosen'],
      ruangan: json['ruangan'],
      kelas: json['kelas'],
      hari: json['hari'] ?? '',
      jamMulai: json['jam_mulai'] ?? '',
      jamSelesai: json['jam_selesai'] ?? '',
      semester: json['semester'],
      tahunAkademik: json['tahun_akademik'] ?? '',
    );
  }
}
