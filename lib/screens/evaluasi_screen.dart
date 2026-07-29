import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/loading_widget.dart';
import '../widgets/error_widget.dart';

class EvaluasiScreen extends StatefulWidget {
  const EvaluasiScreen({super.key});

  @override
  State<EvaluasiScreen> createState() => _EvaluasiScreenState();
}

class _EvaluasiScreenState extends State<EvaluasiScreen> {
  late Future<dynamic> _data;
  @override
  void initState() {
    super.initState();
    _data = context.read<AuthProvider>().getEvaluasi();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Evaluasi Fuzzy')),
      body: FutureBuilder(
        future: _data,
        builder: (_, snap) {
          if (snap.connectionState == ConnectionState.waiting) return const LoadingWidget(message: 'Memuat evaluasi...');
          if (snap.hasError) return ErrorMessageWidget(message: snap.error.toString(), onRetry: () => setState(() => _data = context.read<AuthProvider>().getEvaluasi()));
          final ev = snap.data as dynamic;
          final e = ev.evaluasi;
          final f = e.fuzzyDetail;
          Color perfColor;
          if (e.skor >= 75) perfColor = Colors.green;
          else if (e.skor >= 50) perfColor = Colors.orange;
          else perfColor = Colors.red;

          return RefreshIndicator(
            onRefresh: () async => setState(() => _data = context.read<AuthProvider>().getEvaluasi()),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Text('Performa Akademik', style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 16),
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 120,
                              height: 120,
                              child: CircularProgressIndicator(
                                value: e.skor / 100,
                                strokeWidth: 10,
                                backgroundColor: Colors.grey.shade200,
                                valueColor: AlwaysStoppedAnimation(perfColor),
                              ),
                            ),
                            Column(
                              children: [
                                Text('${e.skor.toStringAsFixed(1)}', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: perfColor)),
                                const Text('/ 100', style: TextStyle(fontSize: 12)),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                          decoration: BoxDecoration(
                            color: perfColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(e.label, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: perfColor)),
                        ),
                      ],
                    ),
                  ),
                ),
                if (f?.input != null) ...[
                  const SizedBox(height: 8),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Input Evaluasi', style: Theme.of(context).textTheme.titleMedium),
                          const Divider(),
                          _row('Rata-rata Nilai', '${f!.input!.rataRataNilai}'),
                          _row('IPK', '${f.input!.ipk}'),
                          _row('SKS Lulus', '${f.input!.sksLulus}'),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Text('Detail Nilai', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                ...(ev.nilaiDetail as List).map((n) => Card(
                  child: ListTile(
                    title: Text(n.namaMk ?? n.kodeMk ?? '-'),
                    subtitle: Text('${n.kodeMk}  •  ${n.sks} SKS'),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(n.nilaiHuruf ?? '-', style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text(n.nilaiAkhir?.toString() ?? '', style: const TextStyle(fontSize: 12)),
                      ],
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
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(label), Text(value, style: const TextStyle(fontWeight: FontWeight.bold))]),
    );
  }
}
