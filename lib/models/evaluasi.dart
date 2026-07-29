import 'nilai.dart';

class Evaluasi {
  final dynamic mahasiswa;
  final EvaluasiDetail evaluasi;
  final List<Nilai> nilaiDetail;

  Evaluasi({
    this.mahasiswa,
    required this.evaluasi,
    required this.nilaiDetail,
  });

  factory Evaluasi.fromJson(Map<String, dynamic> json) {
    return Evaluasi(
      mahasiswa: json['mahasiswa'],
      evaluasi: EvaluasiDetail.fromJson(json['evaluasi']),
      nilaiDetail: (json['nilai_detail'] as List)
          .map((e) => Nilai.fromJson(e))
          .toList(),
    );
  }
}

class EvaluasiDetail {
  final double skor;
  final String label;
  final FuzzyDetail? fuzzyDetail;

  EvaluasiDetail({
    required this.skor,
    required this.label,
    this.fuzzyDetail,
  });

  factory EvaluasiDetail.fromJson(Map<String, dynamic> json) {
    return EvaluasiDetail(
      skor: (json['skor'] as num).toDouble(),
      label: json['label'] ?? '',
      fuzzyDetail: json['fuzzy_detail'] != null
          ? FuzzyDetail.fromJson(json['fuzzy_detail'])
          : null,
    );
  }
}

class FuzzyDetail {
  final FuzzyInput? input;
  final Map<String, dynamic>? membership;
  final Map<String, dynamic>? aggregated;

  FuzzyDetail({this.input, this.membership, this.aggregated});

  factory FuzzyDetail.fromJson(Map<String, dynamic> json) {
    return FuzzyDetail(
      input: json['input'] != null ? FuzzyInput.fromJson(json['input']) : null,
      membership: json['membership'],
      aggregated: json['aggregated'],
    );
  }
}

class FuzzyInput {
  final double rataRataNilai;
  final double ipk;
  final int sksLulus;

  FuzzyInput({
    required this.rataRataNilai,
    required this.ipk,
    required this.sksLulus,
  });

  factory FuzzyInput.fromJson(Map<String, dynamic> json) {
    return FuzzyInput(
      rataRataNilai: (json['rata_rata_nilai'] as num).toDouble(),
      ipk: (json['ipk'] as num).toDouble(),
      sksLulus: json['sks_lulus'],
    );
  }
}
