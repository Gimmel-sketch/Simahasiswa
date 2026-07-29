import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/loading_widget.dart';
import '../widgets/error_widget.dart';

class JadwalScreen extends StatefulWidget {
  const JadwalScreen({super.key});

  @override
  State<JadwalScreen> createState() => _JadwalScreenState();
}

class _JadwalScreenState extends State<JadwalScreen> {
  late Future<List> _data;
  static const _hari = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];

  @override
  void initState() {
    super.initState();
    _data = context.read<AuthProvider>().getJadwal();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Jadwal Perkuliahan')),
      body: FutureBuilder(
        future: _data,
        builder: (_, snap) {
          if (snap.connectionState == ConnectionState.waiting) return const LoadingWidget(message: 'Memuat jadwal...');
          if (snap.hasError) return ErrorMessageWidget(message: snap.error.toString(), onRetry: () => setState(() => _data = context.read<AuthProvider>().getJadwal()));
          final semua = snap.data as List;
          if (semua.isEmpty) return const Center(child: Text('Tidak ada jadwal'));
          final grouped = <String, List>{};
          for (final h in _hari) {
            final items = semua.where((j) => j.hari == h).toList();
            if (items.isNotEmpty) grouped[h] = items;
          }
          return RefreshIndicator(
            onRefresh: () async => setState(() => _data = context.read<AuthProvider>().getJadwal()),
            child: ListView(
              padding: const EdgeInsets.all(8),
              children: grouped.entries.map((entry) {
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  child: ExpansionTile(
                    title: Text(entry.key, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${entry.value.length} mata kuliah'),
                    children: entry.value.map((j) => ListTile(
                      title: Text(j.namaMk ?? j.kodeMk),
                      subtitle: Text('${j.jamMulai} - ${j.jamSelesai}  •  ${j.ruangan ?? "-"}  •  ${j.dosen ?? "-"}'),
                    )).toList(),
                  ),
                );
              }).toList(),
            ),
          );
        },
      ),
    );
  }
}
