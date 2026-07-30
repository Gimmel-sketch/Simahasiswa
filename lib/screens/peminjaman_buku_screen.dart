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
      appBar: AppBar(
        title: const Text('Peminjaman Buku'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: FutureBuilder(
        future: _data,
        builder: (_, snap) {
          if (snap.connectionState == ConnectionState.waiting) return const LoadingWidget(message: 'Memuat data peminjaman...');
          if (snap.hasError) return ErrorMessageWidget(message: snap.error.toString(), onRetry: () => setState(() => _data = context.read<AuthProvider>().getPeminjamanBuku()));
          final list = snap.data as List;
          if (list.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.menu_book, size: 80, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'Tidak ada peminjaman buku',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Riwayat peminjaman Anda kosong',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey[500]),
                  ),
                ],
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () async => setState(() => _data = context.read<AuthProvider>().getPeminjamanBuku()),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: list.length,
              itemBuilder: (_, i) {
                final b = list[i];
                Color statusColor;
                IconData statusIcon;
                switch (b.statusPinjam) {
                  case 'Dipinjam':
                    statusColor = Colors.orange.shade700;
                    statusIcon = Icons.hourglass_empty;
                    break;
                  case 'Dikembalikan':
                    statusColor = Colors.green.shade700;
                    statusIcon = Icons.check_circle;
                    break;
                  case 'Terlambat':
                    statusColor = Colors.red.shade700;
                    statusIcon = Icons.error;
                    break;
                  default:
                    statusColor = Colors.grey.shade700;
                    statusIcon = Icons.info;
                }
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    leading: CircleAvatar(
                      backgroundColor: statusColor.withOpacity(0.1),
                      child: Icon(statusIcon, color: statusColor),
                    ),
                    title: Text(b.judulBuku ?? b.kodeBuku, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text('Pinjam: ${b.tanggalPinjam}', style: Theme.of(context).textTheme.bodyMedium),
                        Text('Tenggat: ${b.tanggalTenggat}', style: Theme.of(context).textTheme.bodyMedium),
                        if (b.denda != null && b.denda! > 0) ...[
                          const SizedBox(height: 4),
                          Text('Denda: Rp ${b.denda!.toStringAsFixed(0)}', style: Theme.of(context).textTheme.titleSmall?.copyWith(color: Colors.red.shade700, fontWeight: FontWeight.bold)),
                        ],
                      ],
                    ),
                    trailing: Chip(
                      label: Text(b.statusPinjam, style: TextStyle(fontSize: 12, color: statusColor, fontWeight: FontWeight.bold)),
                      backgroundColor: statusColor.withOpacity(0.1),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    isThreeLine: true,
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
