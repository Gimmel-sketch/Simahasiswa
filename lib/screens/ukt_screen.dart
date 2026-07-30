import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/loading_widget.dart';
import '../widgets/error_widget.dart';
import 'create_ukt_screen.dart';

class UktScreen extends StatefulWidget {
  const UktScreen({super.key});

  @override
  State<UktScreen> createState() => _UktScreenState();
}

class _UktScreenState extends State<UktScreen> {
  late Future<List> _data;
  @override
  void initState() {
    super.initState();
    _data = context.read<AuthProvider>().getUkt();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pembayaran UKT'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_ukt',
        onPressed: () async {
          final result = await Navigator.of(context).push<bool>(
            MaterialPageRoute(builder: (_) => const CreateUktScreen()),
          );
          if (result == true) setState(() => _data = context.read<AuthProvider>().getUkt());
        },
        label: const Text('Bayar UKT'),
        icon: const Icon(Icons.add),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      body: FutureBuilder(
        future: _data,
        builder: (_, snap) {
          if (snap.connectionState == ConnectionState.waiting) return const LoadingWidget(message: 'Memuat data UKT...');
          if (snap.hasError) return ErrorMessageWidget(message: snap.error.toString(), onRetry: () => setState(() => _data = context.read<AuthProvider>().getUkt()));
          final list = snap.data as List;
          if (list.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.account_balance_wallet, size: 80, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'Belum ada pembayaran UKT',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Silakan lakukan pembayaran UKT',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey[500]),
                  ),
                ],
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () async => setState(() => _data = context.read<AuthProvider>().getUkt()),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: list.length,
              itemBuilder: (_, i) {
                final u = list[i];
                final isLunas = u.statusPembayaran == 'Lunas';
                final statusColor = isLunas ? Colors.green.shade700 : Colors.orange.shade700;
                final statusIcon = isLunas ? Icons.check_circle : Icons.pending;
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
                    title: Text('Semester ${u.semesterDibayar}', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text('Rp ${_format(u.jumlahBayar)}', style: Theme.of(context).textTheme.titleSmall),
                        Text(u.tanggalBayar, style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                    trailing: Chip(
                      label: Text(u.statusPembayaran, style: TextStyle(color: statusColor, fontSize: 12, fontWeight: FontWeight.bold)),
                      backgroundColor: statusColor.withOpacity(0.1),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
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

  String _format(double amount) {
    return amount.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
  }
}
