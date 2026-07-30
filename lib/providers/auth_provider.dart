import 'package:flutter/material.dart';
import '../config/api_config.dart';
import '../services/api_service.dart';
import '../models/mahasiswa.dart';
import '../models/krs.dart';
import '../models/jadwal.dart';
import '../models/presensi.dart';
import '../models/ukt.dart';
import '../models/peminjaman_buku.dart';
import '../models/evaluasi.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _api = ApiService();
  bool _isLoading = false;
  bool _isLoggedIn = false;
  String? _error;
  Mahasiswa? _mahasiswa;

  bool get isLoading => _isLoading;
  bool get isLoggedIn => _isLoggedIn;
  String? get error => _error;
  Mahasiswa? get mahasiswa => _mahasiswa;

  Future<void> checkLogin() async {
    final token = await _api.token;
    _isLoggedIn = token != null;
    if (_isLoggedIn) {
      try {
        await getProfile();
      } catch (_) {
        _isLoggedIn = false;
        await _api.clearToken();
      }
    }
    notifyListeners();
  }

  Future<bool> register(String name, String email, String password, String passwordConfirmation, String nim) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _api.post(ApiConfig.register, {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
        'nim': nim,
      });
      await _api.setToken(data['token']);
      _isLoggedIn = true;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _api.post(ApiConfig.login, {
        'email': email,
        'password': password,
      });
      await _api.setToken(data['token']);
      _isLoggedIn = true;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    try {
      await _api.postWithAuth(ApiConfig.logout, {});
    } catch (_) {}
    await _api.clearToken();
    _isLoggedIn = false;
    _mahasiswa = null;
    notifyListeners();
  }

  Future<void> getProfile() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await _api.get(ApiConfig.profile);
      _mahasiswa = Mahasiswa.fromJson(data);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<List<Krs>> getKrs() async {
    final data = await _api.get(ApiConfig.krs);
    return (data as List).map((e) => Krs.fromJson(e)).toList();
  }

  Future<List<Jadwal>> getJadwal() async {
    final data = await _api.get(ApiConfig.jadwal);
    return (data as List).map((e) => Jadwal.fromJson(e)).toList();
  }

  Future<List<Presensi>> getPresensi() async {
    final data = await _api.get(ApiConfig.presensi);
    return (data as List).map((e) => Presensi.fromJson(e)).toList();
  }

  Future<Map<String, dynamic>> getNilai() async {
    final data = await _api.get(ApiConfig.nilai);
    return data;
  }

  Future<List<Ukt>> getUkt() async {
    final data = await _api.get(ApiConfig.ukt);
    return (data as List).map((e) => Ukt.fromJson(e)).toList();
  }

  Future<List<PeminjamanBuku>> getPeminjamanBuku() async {
    final data = await _api.get(ApiConfig.peminjamanBuku);
    return (data as List).map((e) => PeminjamanBuku.fromJson(e)).toList();
  }

  Future<Evaluasi> getEvaluasi() async {
    final data = await _api.get(ApiConfig.evaluasi);
    return Evaluasi.fromJson(data);
  }

  Future<List<Map<String, dynamic>>> getMataKuliah() async {
    final data = await _api.get(ApiConfig.mataKuliah);
    return (data as List).cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> createKrs(Map<String, dynamic> body) async {
    final data = await _api.post(ApiConfig.storeKrs, body);
    return data;
  }

  Future<Map<String, dynamic>> createUkt(Map<String, dynamic> body) async {
    final data = await _api.post(ApiConfig.storeUkt, body);
    return data;
  }
}
