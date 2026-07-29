import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/loading_widget.dart';
import '../widgets/error_widget.dart';

class PeminjamanBukuScreen extends StatefulWidget {
  const PeminjamanBukuScreen({super.key});

  @override
  State<PeminjamanBukuScreen> createState() => _PeminjamanBukuScreenState();
}

class _PeminjamanBukuScreenState extends State<PeminjamanBukuScreen> {
  late Future<List> _data;
  @override
  void initState() {
    super.initState();
    _data = context.read<AuthProvider>().getPeminjamanBuku();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Peminjaman Buku')),
      body: FutureBuilder(
        future: _data,
        builder: (_, snap) {
          if (snap.connectionState == ConnectionState.waiting) return const LoadingWidget(message: 'Memuat data peminjaman...');
          if (snap.hasError) return ErrorMessageWidget(message: snap.error.toString(), onRetry: () => setState(() => _data = context.read<AuthProvider>().getPeminjamanBuku()));
          final list = snap.data as List;
          if (list.isEmpty) return const Center(child: Text('Tidak ada peminjaman buku'));
          return RefreshIndicator(
            onRefresh: () async => setState(() => _data = context.read<AuthProvider>().getPeminjamanBuku()),
            child: ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: list.length,
              itemBuilder: (_, i) {
                final b = list[i];
                Color statusColor;
                switch (b.statusPinjam) {
                  case 'Dipinjam': statusColor = Colors.orange; break;
                  case 'Dikembalikan': statusColor = Colors.green; break;
                  case 'Terlambat': statusColor = Colors.red; break;
                  default: statusColor = Colors.grey;
                }
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: statusColor.withOpacity(0.2),
                      child: Icon(Icons.book, color: statusColor),
                    ),
                    title: Text(b.judulBuku ?? b.kodeBuku),
                    subtitle: Text('Pinjam: ${b.tanggalPinjam}  •  Tenggat: ${b.tanggalTenggat}'),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Chip(label: Text(b.statusPinjam, style: TextStyle(fontSize: 10, color: statusColor))),
                        if (b.denda != null && b.denda! > 0) Text('Denda: Rp ${b.denda!.toStringAsFixed(0)}', style: TextStyle(color: Colors.red, fontSize: 11)),
                      ],
                    ),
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
