import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/loading_widget.dart';

class CreateKrsScreen extends StatefulWidget {
  const CreateKrsScreen({super.key});

  @override
  State<CreateKrsScreen> createState() => _CreateKrsScreenState();
}

class _CreateKrsScreenState extends State<CreateKrsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _semesterC = TextEditingController();
  final _tahunC = TextEditingController();
  final _ketC = TextEditingController();
  String? _selectedKodeMk;
  String? _selectedNamaMk;
  List<Map<String, dynamic>> _mataKuliah = [];
  bool _loadingMk = true;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _loadMataKuliah();
  }

  @override
  void dispose() {
    _semesterC.dispose();
    _tahunC.dispose();
    _ketC.dispose();
    super.dispose();
  }

  Future<void> _loadMataKuliah() async {
    try {
      final list = await context.read<AuthProvider>().getMataKuliah();
      if (!mounted) return;
      setState(() {
        _mataKuliah = list;
        _loadingMk = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadingMk = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal memuat data: $e')));
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedKodeMk == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pilih mata kuliah')));
      return;
    }
    setState(() => _submitting = true);
    try {
      await context.read<AuthProvider>().createKrs({
        'kode_mk': _selectedKodeMk,
        'semester_tempuh': int.parse(_semesterC.text),
        'tahun_akademik': _tahunC.text,
        'keterangan': _ketC.text.isNotEmpty ? _ketC.text : null,
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('KRS berhasil ditambahkan')));
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah KRS'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white, // Set icon and text color to white
        elevation: 0, // Remove shadow
      ),
      body: _loadingMk
          ? const LoadingWidget(message: 'Memuat data mata kuliah...')
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  TextFormField(
                    controller: _semesterC,
                    decoration: InputDecoration(
                      labelText: 'Semester Tempuh',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (v) => v == null || v.isEmpty ? 'Masukkan semester' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _tahunC,
                    decoration: InputDecoration(
                      labelText: 'Tahun Akademik (contoh: 2024/2025)',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                    ),
                    validator: (v) => v == null || v.isEmpty ? 'Masukkan tahun akademik' : null,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      labelText: 'Mata Kuliah',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                    ),
                    value: _selectedKodeMk,
                    items: _mataKuliah.map<DropdownMenuItem<String>>((mk) {
                      return DropdownMenuItem(
                        value: mk['kode_mk'],
                        child: Text('${mk['kode_mk']} - ${mk['nama_mk']} (${mk['sks']} SKS)'),
                      );
                    }).toList(),
                    onChanged: (v) {
                      setState(() {
                        _selectedKodeMk = v;
                        final mk = _mataKuliah.firstWhere((m) => m['kode_mk'] == v);
                        _selectedNamaMk = mk['nama_mk'];
                      });
                    },
                    validator: (v) => v == null ? 'Pilih mata kuliah' : null,
                  ),
                  if (_selectedNamaMk != null) ...[
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.only(left: 8.0),
                      child: Text(_selectedNamaMk!, style: const TextStyle(color: Colors.grey)),
                    ),
                  ],
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _ketC,
                    decoration: InputDecoration(
                      labelText: 'Keterangan (opsional)',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 52,
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _submitting ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 4,
                        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      child: _submitting
                          ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Text('Simpan KRS'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
