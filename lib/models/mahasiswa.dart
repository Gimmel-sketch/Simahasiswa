class Mahasiswa {
  final String nim;
  final String nama;
  final String? alamat;
  final String? tempatLahir;
  final String? tanggalLahir;
  final String? jenisKelamin;
  final String? fakultas;
  final String? prodi;
  final String? angkatan;
  final int? semester;
  final String? email;
  final String? noHp;
  final String? status;
  final String? agama;
  final String? nik;
  final double? rataNilai;
  final double? ipk;
  final int? totalSksLulus;

  Mahasiswa({
    required this.nim,
    required this.nama,
    this.alamat,
    this.tempatLahir,
    this.tanggalLahir,
    this.jenisKelamin,
    this.fakultas,
    this.prodi,
    this.angkatan,
    this.semester,
    this.email,
    this.noHp,
    this.status,
    this.agama,
    this.nik,
    this.rataNilai,
    this.ipk,
    this.totalSksLulus,
  });

  factory Mahasiswa.fromJson(Map<String, dynamic> json) {
    return Mahasiswa(
      nim: json['nim'] ?? '',
      nama: json['nama'] ?? '',
      alamat: json['alamat'],
      tempatLahir: json['tempat_lahir'],
      tanggalLahir: json['tanggal_lahir'],
      jenisKelamin: json['jenis_kelamin'],
      fakultas: json['fakultas'],
      prodi: json['prodi'],
      angkatan: json['angkatan'],
      semester: json['semester'],
      email: json['email'],
      noHp: json['no_hp'],
      status: json['status'],
      agama: json['agama'],
      nik: json['nik'],
      rataNilai: (json['rata_nilai'] as num?)?.toDouble(),
      ipk: (json['ipk'] as num?)?.toDouble(),
      totalSksLulus: json['total_sks_lulus'],
    );
  }
}
