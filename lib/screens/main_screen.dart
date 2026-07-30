import 'package:flutter/material.dart';
import 'dashboard_screen.dart';
import 'profile_screen.dart';
import 'krs_screen.dart';
import 'nilai_screen.dart';
import 'jadwal_screen.dart';
import 'presensi_screen.dart';
import 'ukt_screen.dart';
import 'peminjaman_buku_screen.dart';
import 'evaluasi_screen.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DashboardScreen();
  }
}

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            margin: EdgeInsets.zero,
            padding: EdgeInsets.zero,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Theme.of(context).primaryColor,
                  Theme.of(context).primaryColor.withOpacity(0.7),
                ],
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Icon(Icons.school, size: 48, color: Colors.white),
                  const SizedBox(height: 8),
                  Text('SiMahasiswa', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
                  Text('Aplikasi Mahasiswa', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white70)),
                ],
              ),
            ),
          ),
          _item(context, Icons.person, 'Profile', const ProfileScreen()),
          _item(context, Icons.book, 'KRS', const KrsScreen()),
          _item(context, Icons.grade, 'Nilai', const NilaiScreen()),
          _item(context, Icons.calendar_month, 'Jadwal', const JadwalScreen()),
          _item(context, Icons.check_circle, 'Presensi', const PresensiScreen()),
          _item(context, Icons.payments, 'UKT', const UktScreen()),
          _item(context, Icons.book_online, 'Peminjaman Buku', const PeminjamanBukuScreen()),
          _item(context, Icons.analytics, 'Evaluasi Fuzzy', const EvaluasiScreen()),
        ],
      ),
    );
  }

  Widget _item(BuildContext context, IconData icon, String label, Widget screen) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      onTap: () {
        Navigator.of(context).pop();
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
      },
    );
  }
}
