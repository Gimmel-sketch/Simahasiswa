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
      appBar: AppBar(title: const Text('Profile')),
      body: m == null
          ? const LoadingWidget(message: 'Memuat profile...')
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Center(
                  child: CircleAvatar(
                    radius: 40,
                    backgroundColor: Theme.of(context).primaryColor,
                    child: Text(m.nama.isNotEmpty ? m.nama[0] : '?', style: const TextStyle(fontSize: 32, color: Colors.white)),
                  ),
                ),
                const SizedBox(height: 16),
                _item(context, 'NIM', m.nim),
                _item(context, 'Nama', m.nama),
                _item(context, 'Fakultas', m.fakultas ?? '-'),
                _item(context, 'Prodi', m.prodi ?? '-'),
                _item(context, 'Semester', '${m.semester ?? "-"}'),
                _item(context, 'Angkatan', m.angkatan ?? '-'),
                _item(context, 'Status', m.status ?? '-'),
                _item(context, 'Email', m.email ?? '-'),
                _item(context, 'No. HP', m.noHp ?? '-'),
                _item(context, 'Tempat Lahir', m.tempatLahir ?? '-'),
                _item(context, 'Tanggal Lahir', m.tanggalLahir ?? '-'),
                _item(context, 'Jenis Kelamin', m.jenisKelamin ?? '-'),
                _item(context, 'Agama', m.agama ?? '-'),
                _item(context, 'NIK', m.nik ?? '-'),
                _item(context, 'Alamat', m.alamat ?? '-'),
              ],
            ),
    );
  }

  Widget _item(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 120, child: Text(label, style: const TextStyle(fontWeight: FontWeight.w500, color: Colors.grey))),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
