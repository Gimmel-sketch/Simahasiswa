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
      appBar: AppBar(title: const Text('Pembayaran UKT')),
      floatingActionButton: FloatingActionButton(
        heroTag: 'add_ukt',
        onPressed: () async {
          final result = await Navigator.of(context).push<bool>(
            MaterialPageRoute(builder: (_) => const CreateUktScreen()),
          );
          if (result == true) setState(() => _data = context.read<AuthProvider>().getUkt());
        },
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder(
        future: _data,
        builder: (_, snap) {
          if (snap.connectionState == ConnectionState.waiting) return const LoadingWidget(message: 'Memuat data UKT...');
          if (snap.hasError) return ErrorMessageWidget(message: snap.error.toString(), onRetry: () => setState(() => _data = context.read<AuthProvider>().getUkt()));
          final list = snap.data as List;
          if (list.isEmpty) return const Center(child: Text('Belum ada pembayaran UKT'));
          return RefreshIndicator(
            onRefresh: () async => setState(() => _data = context.read<AuthProvider>().getUkt()),
            child: ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: list.length,
              itemBuilder: (_, i) {
                final u = list[i];
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: u.statusPembayaran == 'Lunas' ? Colors.green.withOpacity(0.2) : Colors.orange.withOpacity(0.2),
                      child: Icon(
                        u.statusPembayaran == 'Lunas' ? Icons.check_circle : Icons.pending,
                        color: u.statusPembayaran == 'Lunas' ? Colors.green : Colors.orange,
                      ),
                    ),
                    title: Text('Semester ${u.semesterDibayar}'),
                    subtitle: Text('Rp ${_format(u.jumlahBayar)}  •  ${u.tanggalBayar}'),
                    trailing: Chip(label: Text(u.statusPembayaran)),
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
