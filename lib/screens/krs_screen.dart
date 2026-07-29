import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/loading_widget.dart';
import '../widgets/error_widget.dart';
import 'create_krs_screen.dart';

class KrsScreen extends StatefulWidget {
  const KrsScreen({super.key});

  @override
  State<KrsScreen> createState() => _KrsScreenState();
}

class _KrsScreenState extends State<KrsScreen> {
  late Future<List> _data;
  @override
  void initState() {
    super.initState();
    _data = context.read<AuthProvider>().getKrs();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('KRS')),
      floatingActionButton: FloatingActionButton(
        heroTag: 'add_krs',
        onPressed: () async {
          final result = await Navigator.of(context).push<bool>(
            MaterialPageRoute(builder: (_) => const CreateKrsScreen()),
          );
          if (result == true) setState(() => _data = context.read<AuthProvider>().getKrs());
        },
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder(
        future: _data,
        builder: (_, snap) {
          if (snap.connectionState == ConnectionState.waiting) return const LoadingWidget(message: 'Memuat KRS...');
          if (snap.hasError) return ErrorMessageWidget(message: snap.error.toString(), onRetry: () => setState(() => _data = context.read<AuthProvider>().getKrs()));
          final krs = snap.data as List;
          if (krs.isEmpty) return const Center(child: Text('Tidak ada data KRS'));
          return RefreshIndicator(
            onRefresh: () async => setState(() => _data = context.read<AuthProvider>().getKrs()),
            child: ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: krs.length,
              itemBuilder: (_, i) {
                final item = krs[i];
                return Card(
                  child: ListTile(
                    title: Text(item.namaMk ?? item.kodeMk),
                    subtitle: Text('${item.kodeMk}  •  ${item.sks} SKS  •  ${item.statusVerifikasi}'),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(item.nilaiHuruf ?? '-', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                        Text(item.nilaiAkhir ?? '', style: const TextStyle(fontSize: 12)),
                      ],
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
