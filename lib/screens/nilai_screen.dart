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
      appBar: AppBar(
        title: const Text('Nilai'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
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
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Ringkasan Nilai Akademik', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                        const Divider(height: 24, thickness: 1),
                        _row('Rata-rata Nilai', '${ringkasan['rata_rata_nilai']}'),
                        _row('IPK', '${ringkasan['ipk']}'),
                        _row('Total SKS Lulus', '${ringkasan['total_sks_lulus']}'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Detail Nilai per Mata Kuliah', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ...detail.map((n) => Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      title: Text(n['nama_mk'] ?? n['kode_mk'] ?? '-', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                      subtitle: Text('${n['kode_mk']}  •  ${n['sks']} SKS', style: Theme.of(context).textTheme.bodySmall),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(n['nilai_huruf'] ?? '-', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                          Text(n['nilai_akhir']?.toString() ?? '', style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                      onTap: () => _showDetail(context, n),
                    ),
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
