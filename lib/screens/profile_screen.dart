import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/loading_widget.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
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
        title: const Text('Profile'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: m == null
          ? const LoadingWidget(message: 'Memuat profile...')
          : RefreshIndicator(
              onRefresh: auth.getProfile,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Center(
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 50, // Slightly larger
                          backgroundColor: Theme.of(context).primaryColor,
                          child: Text(
                            m.nama.isNotEmpty ? m.nama[0] : '?',
                            style: const TextStyle(fontSize: 40, color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          m.nama,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                        Text(
                          m.nim,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.grey[600]),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Informasi Pribadi', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                          const Divider(height: 24, thickness: 1),
                          _buildProfileItem(context, Icons.school, 'Fakultas', m.fakultas ?? '-'),
                          _buildProfileItem(context, Icons.book, 'Prodi', m.prodi ?? '-'),
                          _buildProfileItem(context, Icons.calendar_today, 'Semester', '${m.semester ?? "-"}'),
                          _buildProfileItem(context, Icons.date_range, 'Angkatan', m.angkatan ?? '-'),
                          _buildProfileItem(context, Icons.verified_user, 'Status', m.status ?? '-'),
                          _buildProfileItem(context, Icons.email, 'Email', m.email ?? '-'),
                          _buildProfileItem(context, Icons.phone, 'No. HP', m.noHp ?? '-'),
                          _buildProfileItem(context, Icons.location_on, 'Tempat Lahir', m.tempatLahir ?? '-'),
                          _buildProfileItem(context, Icons.cake, 'Tanggal Lahir', m.tanggalLahir ?? '-'),
                          _buildProfileItem(context, Icons.people, 'Jenis Kelamin', m.jenisKelamin ?? '-'),
                          _buildProfileItem(context, Icons.church, 'Agama', m.agama ?? '-'),
                          _buildProfileItem(context, Icons.credit_card, 'NIK', m.nik ?? '-'),
                          _buildProfileItem(context, Icons.home, 'Alamat', m.alamat ?? '-'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildProfileItem(BuildContext context, IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Theme.of(context).primaryColor),
          const SizedBox(width: 16),
          SizedBox(
            width: 100, // Adjusted width for label
            child: Text(label, style: Theme.of(context).textTheme.titleSmall?.copyWith(color: Colors.grey[700])),
          ),
          Expanded(child: Text(value, style: Theme.of(context).textTheme.titleMedium)),
        ],
      ),
    );
  }
}
