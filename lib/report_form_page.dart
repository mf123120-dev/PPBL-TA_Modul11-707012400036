import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'report_repository.dart';

class ReportFormPage extends StatefulWidget {
  const ReportFormPage({super.key, required this.repo, this.report});
  final ReportRepository repo;
  final Report? report;

  @override
  State<ReportFormPage> createState() => _ReportFormPageState();
}

class _ReportFormPageState extends State<ReportFormPage> {
  final form = GlobalKey<FormState>();
  final title = TextEditingController();
  final location = TextEditingController();
  final desc = TextEditingController();
  String category = categories.first;
  String status = statuses.first;
  DateTime date = DateTime.now();
  bool busy = false;

  @override
  void initState() {
    super.initState();
    final r = widget.report;
    if (r != null) {
      title.text = r['judul'] as String;
      location.text = r['lokasi'] as String;
      desc.text = r['deskripsi'] as String;
      category = r['kategori'] as String;
      status = r['status'] as String;
      date = DateTime.parse(r['tanggal'] as String);
    }
  }

  @override
  void dispose() {
    title.dispose();
    location.dispose();
    desc.dispose();
    super.dispose();
  }

  void msg(String t) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t)));
  }

  String? required(String? v) => (v ?? '').trim().isEmpty ? 'Wajib diisi' : null;

  Future<void> pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (d != null) setState(() => date = d);
  }

  Future<void> save() async {
    if (busy || !form.currentState!.validate()) return;
    setState(() => busy = true);
    final data = <String, dynamic>{
      'judul': title.text.trim(),
      'kategori': category,
      'lokasi': location.text.trim(),
      'deskripsi': desc.text.trim(),
      'tanggal': dateText(date),
      'status': status,
    };
    try {
      final r = widget.report;
      if (r == null) {
        await widget.repo.add(data);
      } else {
        await widget.repo.edit(r['id'] as int, data);
      }
      if (mounted) Navigator.pop(context, true);
    } on PostgrestException catch (e) {
      msg(e.message);
    } on StateError catch (e) {
      msg(e.message.toString());
    } catch (_) {
      msg('Permintaan gagal. Periksa koneksi dan coba lagi.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.report == null ? 'Tambah Laporan' : 'Edit Laporan'),
    ),
    body: Form(key: form, child: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextFormField(
          controller: title, enabled: !busy, maxLength: 100,
          validator: required,
          decoration: const InputDecoration(labelText: 'Judul laporan'),
        ),
        DropdownButtonFormField<String>(
          initialValue: category,
          decoration: const InputDecoration(labelText: 'Kategori'),
          items: categories
              .map((c) => DropdownMenuItem(value: c, child: Text(c)))
              .toList(),
          onChanged: busy ? null : (v) => setState(() => category = v!),
        ),
        TextFormField(
          controller: location, enabled: !busy, maxLength: 200,
          validator: required,
          decoration: const InputDecoration(labelText: 'Lokasi'),
        ),
        TextFormField(
          controller: desc, enabled: !busy, maxLength: 2000, maxLines: 3,
          validator: required,
          decoration: const InputDecoration(labelText: 'Deskripsi'),
        ),
        InkWell(
          onTap: busy ? null : pickDate,
          child: InputDecorator(
            decoration: const InputDecoration(
              labelText: 'Tanggal',
              suffixIcon: Icon(Icons.calendar_today),
            ),
            child: Text(dateText(date)),
          ),
        ),
        // Status hanya bisa diubah saat edit; laporan baru selalu 'Menunggu'.
        if (widget.report != null)
          DropdownButtonFormField<String>(
            initialValue: status,
            decoration: const InputDecoration(labelText: 'Status laporan'),
            items: statuses
                .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                .toList(),
            onChanged: busy ? null : (v) => setState(() => status = v!),
          ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: busy ? null : save,
          child: busy
              ? const SizedBox(
                  height: 20, width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Simpan'),
        ),
      ],
    )),
  );
}
