import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/loading_widget.dart';
import '../widgets/error_widget.dart';
import '../widgets/card_widget.dart';
import 'main_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthProvider>().getProfile();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final m = auth.mahasiswa;
    return Scaffold(
      appBar: AppBar(
        title: const Text('SiMahasiswa'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await auth.logout();
              if (!context.mounted) return;
              Navigator.of(context).pushReplacementNamed('/login');
            },
          ),
        ],
      ),
      drawer: const AppDrawer(),
      body: m == null
          ? auth.isLoading
              ? const LoadingWidget(message: 'Memuat data...')
              : const ErrorMessageWidget(message: 'Gagal memuat data')
          : RefreshIndicator(
              onRefresh: auth.getProfile,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 36,
                            backgroundColor: Theme.of(context).primaryColor,
                            child: Text(
                              m.nama.isNotEmpty ? m.nama[0] : '?',
                              style: const TextStyle(fontSize: 28, color: Colors.white),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(m.nama, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                          Text('${m.nim}  •  ${m.prodi ?? "-"}', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: InfoCard(title: 'Semester', value: '${m.semester ?? "-"}', icon: Icons.school)),
                      const SizedBox(width: 8),
                      Expanded(child: InfoCard(title: 'Status', value: m.status ?? "-", icon: Icons.circle, color: m.status == 'Aktif' ? Colors.green : Colors.orange)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(child: InfoCard(title: 'IPK', value: '${m.ipk ?? "0.00"}', icon: Icons.star, color: Colors.amber)),
                      const SizedBox(width: 8),
                      Expanded(child: InfoCard(title: 'SKS Lulus', value: '${m.totalSksLulus ?? 0}', icon: Icons.assignment_turned_in, color: Colors.green)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  InfoCard(title: 'Rata-rata Nilai', value: '${m.rataNilai ?? "0.00"}', icon: Icons.trending_up, color: Colors.blue),
                ],
              ),
            ),
    );
  }
}
