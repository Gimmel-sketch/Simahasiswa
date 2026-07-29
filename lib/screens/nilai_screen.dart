import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/loading_widget.dart';
import '../widgets/error_widget.dart';

class NilaiScreen extends StatefulWidget {
  const NilaiScreen({super.key});

  @override
  State<NilaiScreen> createState() => _NilaiScreenState();
}

class _NilaiScreenState extends State<NilaiScreen> {
  late Future<Map<String, dynamic>> _data;
  @override
  void initState() {
    super.initState();
    _data = context.read<AuthProvider>().getNilai();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nilai')),
      body: FutureBuilder(
        future: _data,
        builder: (_, snap) {
          if (snap.connectionState == ConnectionState.waiting) return const LoadingWidget(message: 'Memuat nilai...');
          if (snap.hasError) return ErrorMessageWidget(message: snap.error.toString(), onRetry: () => setState(() => _data = context.read<AuthProvider>().getNilai()));
          final data = snap.data as Map<String, dynamic>;
          final ringkasan = data['ringkasan'] as Map<String, dynamic>;
          final detail = data['detail'] as List;
          return RefreshIndicator(
            onRefresh: () async => setState(() => _data = context.read<AuthProvider>().getNilai()),
            child: ListView(
              padding: const EdgeInsets.all(8),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Text('Ringkasan', style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 8),
                        _row('Rata-rata Nilai', '${ringkasan['rata_rata_nilai']}'),
                        _row('IPK', '${ringkasan['ipk']}'),
                        _row('Total SKS Lulus', '${ringkasan['total_sks_lulus']}'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text('Detail Nilai', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                ...detail.map((n) => Card(
                  child: ListTile(
                    title: Text(n['nama_mk'] ?? n['kode_mk'] ?? '-'),
                    subtitle: Text('${n['kode_mk']}  •  ${n['sks']} SKS'),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(n['nilai_huruf'] ?? '-', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                        Text(n['nilai_akhir']?.toString() ?? '', style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                    isThreeLine: true,
                    onTap: () => _showDetail(context, n),
                  ),
                )),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label), Text(value, style: const TextStyle(fontWeight: FontWeight.bold))],
      ),
    );
  }

  void _showDetail(BuildContext context, dynamic n) {
    showModalBottomSheet(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(n['nama_mk'] ?? '', style: Theme.of(context).textTheme.titleMedium),
            const Divider(),
            _row('Nilai Tugas', n['nilai_tugas']?.toString() ?? '-'),
            _row('Nilai UTS', n['nilai_uts']?.toString() ?? '-'),
            _row('Nilai UAS', n['nilai_uas']?.toString() ?? '-'),
            _row('Nilai Akhir', n['nilai_akhir']?.toString() ?? '-'),
            _row('Nilai Huruf', n['nilai_huruf'] ?? '-'),
          ],
        ),
      ),
    );
  }
}
