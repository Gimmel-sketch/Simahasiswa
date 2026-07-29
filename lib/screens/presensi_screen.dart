import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/loading_widget.dart';
import '../widgets/error_widget.dart';

class PresensiScreen extends StatefulWidget {
  const PresensiScreen({super.key});

  @override
  State<PresensiScreen> createState() => _PresensiScreenState();
}

class _PresensiScreenState extends State<PresensiScreen> {
  late Future<List> _data;
  @override
  void initState() {
    super.initState();
    _data = context.read<AuthProvider>().getPresensi();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Presensi')),
      body: FutureBuilder(
        future: _data,
        builder: (_, snap) {
          if (snap.connectionState == ConnectionState.waiting) return const LoadingWidget(message: 'Memuat presensi...');
          if (snap.hasError) return ErrorMessageWidget(message: snap.error.toString(), onRetry: () => setState(() => _data = context.read<AuthProvider>().getPresensi()));
          final list = snap.data as List;
          if (list.isEmpty) return const Center(child: Text('Tidak ada data presensi'));
          return RefreshIndicator(
            onRefresh: () async => setState(() => _data = context.read<AuthProvider>().getPresensi()),
            child: ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: list.length,
              itemBuilder: (_, i) {
                final p = list[i];
                Color statusColor;
                switch (p.status) {
                  case 'Hadir': statusColor = Colors.green; break;
                  case 'Izin': statusColor = Colors.orange; break;
                  case 'Sakit': statusColor = Colors.blue; break;
                  default: statusColor = Colors.red;
                }
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(backgroundColor: statusColor.withOpacity(0.2), child: Icon(Icons.check, color: statusColor)),
                    title: Text(p.namaMk ?? p.kodeMk ?? '-'),
                    subtitle: Text('Pertemuan ${p.pertemuanKe}  •  ${p.tanggal}'),
                    trailing: Chip(label: Text(p.status, style: TextStyle(color: statusColor, fontSize: 12))),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
