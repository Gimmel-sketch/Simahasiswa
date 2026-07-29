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
      appBar: AppBar(title: const Text('Tambah KRS')),
      body: _loadingMk
          ? const LoadingWidget(message: 'Memuat data mata kuliah...')
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  TextFormField(
                    controller: _semesterC,
                    decoration: const InputDecoration(labelText: 'Semester Tempuh', border: OutlineInputBorder()),
                    keyboardType: TextInputType.number,
                    validator: (v) => v == null || v.isEmpty ? 'Masukkan semester' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _tahunC,
                    decoration: const InputDecoration(labelText: 'Tahun Akademik (contoh: 2024/2025)', border: OutlineInputBorder()),
                    validator: (v) => v == null || v.isEmpty ? 'Masukkan tahun akademik' : null,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(labelText: 'Mata Kuliah', border: OutlineInputBorder()),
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
                    Text(_selectedNamaMk!, style: const TextStyle(color: Colors.grey)),
                  ],
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _ketC,
                    decoration: const InputDecoration(labelText: 'Keterangan (opsional)', border: OutlineInputBorder()),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _submitting ? null : _submit,
                      child: _submitting
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Text('Simpan KRS', style: TextStyle(fontSize: 16)),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
