import 'package:flutter/material.dart';
import 'report_form_page.dart';
import 'report_repository.dart';

class ReportsPage extends StatelessWidget {
  const ReportsPage({
    super.key,
    required this.repo,
    required this.reports,
    required this.onChanged,
  });
  final ReportRepository repo;
  final Future<List<Report>> reports;
  final VoidCallback onChanged;

  void note(BuildContext c, String t) =>
      ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(t)));

  Future<void> openForm(BuildContext context, [Report? r]) async {
    final ok = await Navigator.push<bool>(context, MaterialPageRoute(
      builder: (_) => ReportFormPage(repo: repo, report: r),
    ));
    if (ok == true && context.mounted) {
      onChanged();
      note(context, r == null ? 'Laporan ditambahkan' : 'Laporan diperbarui');
    }
  }

  Future<void> confirmDelete(BuildContext context, int id) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Hapus laporan ini?'),
        content: const Text('Laporan yang dihapus tidak dapat dikembalikan.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text('Batal')),
          TextButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: const Text('Hapus')),
        ],
      ),
    );
    if (yes != true || !context.mounted) return;
    try {
      await repo.remove(id);
      if (!context.mounted) return;
      onChanged();
      note(context, 'Laporan dihapus');
    } catch (e) {
      if (!context.mounted) return;
      note(context, e is StateError ? e.message.toString() : 'Gagal menghapus laporan.');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Laporan Saya'), actions: [
      IconButton(
          tooltip: 'Muat ulang',
          icon: const Icon(Icons.refresh),
          onPressed: onChanged),
    ]),
    floatingActionButton: FloatingActionButton(
      tooltip: 'Tambah laporan',
      onPressed: () => openForm(context),
      child: const Icon(Icons.add),
    ),
    body: FutureBuilder<List<Report>>(
      future: reports,
      builder: (ctx, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) {
          return const Center(child: Text('Gagal memuat. Tekan Muat ulang.'));
        }
        final rows = snap.data ?? <Report>[];
        if (rows.isEmpty) {
          return const Center(child: Text('Belum ada laporan.'));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: rows.length,
          itemBuilder: (ctx, i) {
            final r = rows[i];
            return Card(child: ListTile(
              isThreeLine: true,
              leading: Icon(Icons.circle, color: statusColor(r['status'])),
              title: Text(r['judul'] as String),
              subtitle: Text(
                  '${r['kategori']} • ${r['lokasi']}\n${r['tanggal']} • ${r['status']}'),
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                IconButton(
                    tooltip: 'Edit',
                    icon: const Icon(Icons.edit),
                    onPressed: () => openForm(context, r)),
                IconButton(
                    tooltip: 'Hapus',
                    icon: const Icon(Icons.delete),
                    onPressed: () => confirmDelete(context, r['id'] as int)),
              ]),
            ));
          },
        );
      },
    ),
  );
}
