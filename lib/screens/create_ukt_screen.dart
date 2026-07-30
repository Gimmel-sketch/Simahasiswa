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
      appBar: AppBar(
        title: const Text('Bayar UKT'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                leading: Icon(Icons.calendar_today, color: Theme.of(context).primaryColor),
                title: const Text('Tanggal Bayar'),
                subtitle: Text(
                  '${_tglBayar.day}/${_tglBayar.month}/${_tglBayar.year}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                trailing: const Icon(Icons.edit),
                onTap: _pickDate,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _jumlahC,
              decoration: InputDecoration(
                labelText: 'Jumlah Bayar (Rp)',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixText: 'Rp ',
                contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
              ),
              keyboardType: TextInputType.number,
              validator: (v) => v == null || v.isEmpty ? 'Masukkan jumlah' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _semesterC,
              decoration: InputDecoration(
                labelText: 'Semester Dibayar',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
              ),
              keyboardType: TextInputType.number,
              validator: (v) => v == null || v.isEmpty ? 'Masukkan semester' : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              decoration: InputDecoration(
                labelText: 'Metode Pembayaran',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
              ),
              value: _metode,
              items: _metodeList.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
              onChanged: (v) => setState(() => _metode = v!),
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
                    : const Text('Simpan Pembayaran'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
