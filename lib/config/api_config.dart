import 'package:flutter/foundation.dart';

class ApiConfig {
  static String get baseUrl {
    return 'https://payment-sufferer-vagueness.ngrok-free.dev';
    // if (defaultTargetPlatform == TargetPlatform.android) {
    //   return 'http://10.0.2.2:8000';
    // }
    // return 'http://localhost:8000';
  }

  static const String login = '/api/login';
  static const String register = '/api/register';
  static const String logout = '/api/logout';
  static const String profile = '/api/mahasiswa/profile';
  static const String krs = '/api/mahasiswa/krs';
  static const String storeKrs = '/api/mahasiswa/krs';
  static const String jadwal = '/api/mahasiswa/jadwal';
  static const String presensi = '/api/mahasiswa/presensi';
  static const String nilai = '/api/mahasiswa/nilai';
  static const String ukt = '/api/mahasiswa/ukt';
  static const String storeUkt = '/api/mahasiswa/ukt';
  static const String peminjamanBuku = '/api/mahasiswa/peminjaman-buku';
  static const String evaluasi = '/api/mahasiswa/evaluasi';
  static const String mataKuliah = '/api/mahasiswa/mata-kuliah';
}
