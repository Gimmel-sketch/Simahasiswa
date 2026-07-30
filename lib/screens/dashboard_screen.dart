import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/loading_widget.dart';
import '../widgets/error_widget.dart';
import 'main_screen.dart';
import 'krs_screen.dart';
import 'nilai_screen.dart';
import 'jadwal_screen.dart';
import 'presensi_screen.dart';
import 'ukt_screen.dart';
import 'peminjaman_buku_screen.dart';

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

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 11) return 'Selamat Pagi';
    if (hour < 15) return 'Selamat Siang';
    if (hour < 18) return 'Selamat Sore';
    return 'Selamat Malam';
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final m = auth.mahasiswa;
    return Scaffold(
      appBar: AppBar(
        title: const Text('SiMahasiswa'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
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
              : ErrorMessageWidget(
                  message: 'Gagal memuat data',
                  onRetry: () => context.read<AuthProvider>().getProfile(),
                )
          : RefreshIndicator(
              onRefresh: auth.getProfile,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildProfileHeader(context, m),
                  const SizedBox(height: 24),
                  _buildGreetingSection(context, m),
                  const SizedBox(height: 24),
                  _buildSectionTitle(context, 'Menu Cepat'),
                  const SizedBox(height: 12),
                  _buildQuickMenu(context),
                  const SizedBox(height: 24),
                  _buildSectionTitle(context, 'Ringkasan Akademik'),
                  const SizedBox(height: 12),
                  _buildAcademicSummary(context, m),
                  const SizedBox(height: 24),
                  _buildStatusInfo(context, m),
                ],
              ),
            ),
    );
  }

  Widget _buildProfileHeader(BuildContext context, dynamic m) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Theme.of(context).primaryColor,
            Theme.of(context).primaryColor.withOpacity(0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).primaryColor.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            CircleAvatar(
              radius: 34,
              backgroundColor: Colors.white,
              child: Text(
                m.nama.isNotEmpty ? m.nama[0] : '?',
                style: TextStyle(fontSize: 28, color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    m.nama,
                    style: const TextStyle(fontSize: 20, color: Colors.white, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${m.nim}',
                    style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.9)),
                  ),
                  Text(
                    '${m.prodi ?? "-"}',
                    style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.8)),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGreetingSection(BuildContext context, dynamic m) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${_greeting()}, 👋',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                'Semester ${m.semester ?? "-"} • ${m.angkatan ?? "-"}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: m.status == 'Aktif' ? Colors.green.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.circle,
                size: 10,
                color: m.status == 'Aktif' ? Colors.green : Colors.orange,
              ),
              const SizedBox(width: 6),
              Text(
                m.status ?? '-',
                style: TextStyle(
                  color: m.status == 'Aktif' ? Colors.green : Colors.orange,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildQuickMenu(BuildContext context) {
    final menuItems = [
      {'icon': Icons.book, 'label': 'KRS', 'color': Colors.blue, 'screen': const KrsScreen()},
      {'icon': Icons.grade, 'label': 'Nilai', 'color': Colors.green, 'screen': const NilaiScreen()},
      {'icon': Icons.calendar_month, 'label': 'Jadwal', 'color': Colors.orange, 'screen': const JadwalScreen()},
      {'icon': Icons.check_circle, 'label': 'Presensi', 'color': Colors.purple, 'screen': const PresensiScreen()},
      {'icon': Icons.payments, 'label': 'UKT', 'color': Colors.teal, 'screen': const UktScreen()},
      {'icon': Icons.book_online, 'label': 'Peminjaman', 'color': Colors.pink, 'screen': const PeminjamanBukuScreen()},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.9,
      ),
      itemCount: menuItems.length,
      itemBuilder: (_, index) {
        final item = menuItems[index];
        return Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => item['screen'] as Widget),
              );
            },
            child: Container(
              decoration: BoxDecoration(
                color: (item['color'] as Color).withOpacity(0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: (item['color'] as Color).withOpacity(0.15),
                  width: 1,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: (item['color'] as Color).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(item['icon'] as IconData, color: item['color'] as Color, size: 26),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item['label'] as String,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[800],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAcademicSummary(BuildContext context, dynamic m) {
    final ipk = double.tryParse('${m.ipk ?? "0.00"}') ?? 0.0;
    final ipkProgress = (ipk / 4.0).clamp(0.0, 1.0);
    final rataNilai = double.tryParse('${m.rataNilai ?? "0.00"}') ?? 0.0;
    final rataProgress = (rataNilai / 100.0).clamp(0.0, 1.0);
    final sksLulus = m.totalSksLulus ?? 0;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    SizedBox(
                      width: 90,
                      height: 90,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 90,
                            height: 90,
                            child: CircularProgressIndicator(
                              value: ipkProgress,
                              strokeWidth: 8,
                              backgroundColor: Colors.grey.shade200,
                              valueColor: AlwaysStoppedAnimation(
                                ipk >= 3.5 ? Colors.green : ipk >= 3.0 ? Colors.blue : ipk >= 2.5 ? Colors.orange : Colors.red,
                              ),
                              strokeCap: StrokeCap.round,
                            ),
                          ),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                ipk.toStringAsFixed(2),
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: ipk >= 3.5 ? Colors.green : ipk >= 3.0 ? Colors.blue : ipk >= 2.5 ? Colors.orange : Colors.red,
                                ),
                              ),
                              Text(
                                '/ 4.00',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey[500]),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('IPK', style: Theme.of(context).textTheme.titleSmall?.copyWith(color: Colors.grey[600])),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(Icons.assignment_turned_in, color: Colors.green, size: 30),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '$sksLulus',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    Text('SKS Lulus', style: Theme.of(context).textTheme.titleSmall?.copyWith(color: Colors.grey[600])),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Rata-rata Nilai', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                  Text(
                    rataNilai.toStringAsFixed(2),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: rataNilai >= 75 ? Colors.green : rataNilai >= 50 ? Colors.orange : Colors.red,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: rataProgress,
                  minHeight: 10,
                  backgroundColor: Colors.grey.shade200,
                  valueColor: AlwaysStoppedAnimation(
                    rataNilai >= 75 ? Colors.green : rataNilai >= 50 ? Colors.orange : Colors.red,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('0', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey[500])),
                  Text('100', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey[500])),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatusInfo(BuildContext context, dynamic m) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Informasi Mahasiswa',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const Divider(height: 24, thickness: 1),
          _buildInfoRow(context, 'Fakultas', m.fakultas ?? '-', Icons.school),
          _buildInfoRow(context, 'Semester', '${m.semester ?? "-"}', Icons.calendar_today),
          _buildInfoRow(context, 'Angkatan', m.angkatan ?? '-', Icons.date_range),
          _buildInfoRow(context, 'Email', m.email ?? '-', Icons.email),
        ],
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Theme.of(context).primaryColor.withOpacity(0.7)),
          const SizedBox(width: 12),
          SizedBox(
            width: 80,
            child: Text(label, style: Theme.of(context).textTheme.titleSmall?.copyWith(color: Colors.grey[600])),
          ),
          Expanded(
            child: Text(value, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
