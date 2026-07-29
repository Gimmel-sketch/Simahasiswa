import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class CreateUktScreen extends StatefulWidget {
  const CreateUktScreen({super.key});

  @override
  State<CreateUktScreen> createState() => _CreateUktScreenState();
}

class _CreateUktScreenState extends State<CreateUktScreen> {
  final _formKey = GlobalKey<FormState>();
  final _jumlahC = TextEditingController();
  final _semesterC = TextEditingController();
  String _metode = 'Transfer Bank';
  DateTime _tglBayar = DateTime.now();
  bool _submitting = false;

  final _metodeList = ['Transfer Bank', 'Virtual Account', 'Tunai'];

  @override
  void dispose() {
    _jumlahC.dispose();
    _semesterC.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _tglBayar,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) setState(() => _tglBayar = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    try {
      await context.read<AuthProvider>().createUkt({
        'tanggal_bayar': _tglBayar.toIso8601String().split('T')[0],
        'jumlah_bayar': double.parse(_jumlahC.text.replaceAll('.', '').replaceAll(',', '.')),
        'semester_dibayar': int.parse(_semesterC.text),
        'metode_pembayaran': _metode,
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pembayaran UKT berhasil dicatat')));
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
      appBar: AppBar(title: const Text('Bayar UKT')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ListTile(
              leading: const Icon(Icons.calendar_today),
              title: const Text('Tanggal Bayar'),
              subtitle: Text(
                '${_tglBayar.day}/${_tglBayar.month}/${_tglBayar.year}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              trailing: const Icon(Icons.edit),
              onTap: _pickDate,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _jumlahC,
              decoration: const InputDecoration(labelText: 'Jumlah Bayar (Rp)', border: OutlineInputBorder(), prefixText: 'Rp '),
              keyboardType: TextInputType.number,
              validator: (v) => v == null || v.isEmpty ? 'Masukkan jumlah' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _semesterC,
              decoration: const InputDecoration(labelText: 'Semester Dibayar', border: OutlineInputBorder()),
              keyboardType: TextInputType.number,
              validator: (v) => v == null || v.isEmpty ? 'Masukkan semester' : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'Metode Pembayaran', border: OutlineInputBorder()),
              value: _metode,
              items: _metodeList.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
              onChanged: (v) => setState(() => _metode = v!),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: _submitting ? null : _submit,
                child: _submitting
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Simpan Pembayaran', style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
