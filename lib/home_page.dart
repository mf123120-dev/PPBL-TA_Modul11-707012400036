import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'report_repository.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.reports, required this.onRefresh});
  final Future<List<Report>> reports;
  final VoidCallback onRefresh;

  Widget stat(String label, int n, Color color) => Expanded(
    child: Card(child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(children: [
        Text('$n', style: TextStyle(
            fontSize: 26, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: const TextStyle(fontSize: 12)),
      ]),
    )),
  );

  @override
  Widget build(BuildContext context) {
    final email = Supabase.instance.client.auth.currentUser?.email ?? '';
    return Scaffold(
      appBar: AppBar(title: const Text('SmartReport'), actions: [
        IconButton(
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh),
            onPressed: onRefresh),
      ]),
      body: FutureBuilder<List<Report>>(
        future: reports,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return const Center(child: Text('Gagal memuat. Tekan Muat ulang.'));
          }
          final rows = snap.data ?? <Report>[];
          int count(String s) => rows.where((r) => r['status'] == s).length;
          return ListView(padding: const EdgeInsets.all(16), children: [
            Text('Halo, $email', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 12),
            Row(children: [
              stat('Total', rows.length, Colors.indigo),
              stat('Menunggu', count('Menunggu'), Colors.red),
              stat('Diproses', count('Diproses'), Colors.orange),
              stat('Selesai', count('Selesai'), Colors.green),
            ]),
            const SizedBox(height: 12),
            const Text('Laporan terbaru',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            if (rows.isEmpty) const Text('Belum ada laporan.'),
            ...rows.take(3).map((r) => Card(child: ListTile(
              leading: Icon(Icons.circle, color: statusColor(r['status'])),
              title: Text(r['judul'] as String),
              subtitle: Text('${r['kategori']} • ${r['tanggal']}'),
            ))),
          ]);
        },
      ),
    );
  }
}
