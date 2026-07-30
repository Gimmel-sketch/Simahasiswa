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
      appBar: AppBar(
        title: const Text('Jadwal Perkuliahan'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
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
                  margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                  elevation: 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ExpansionTile(
                    tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    title: Text(entry.key, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                    subtitle: Text('${entry.value.length} mata kuliah', style: Theme.of(context).textTheme.bodyMedium),
                    children: entry.value.map((j) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: const Icon(Icons.class_, color: Colors.blueAccent),
                          title: Text(j.namaMk ?? j.kodeMk, style: Theme.of(context).textTheme.titleMedium),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text('${j.jamMulai} - ${j.jamSelesai}', style: Theme.of(context).textTheme.bodyMedium),
                              Text('${j.ruangan ?? "-"} • ${j.dosen ?? "-"}', style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                        ),
                      ),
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
