import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

typedef Report = Map<String, dynamic>;

const categories = [
  'Jalan Berlubang', 'Lampu Jalan Mati', 'Trotoar Rusak',
  'Saluran Tersumbat', 'Lainnya',
];
const statuses = ['Menunggu', 'Diproses', 'Selesai'];

String dateText(DateTime d) => '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

Color statusColor(String s) => switch (s) {
  'Selesai' => Colors.green,
  'Diproses' => Colors.orange,
  _ => Colors.red,
};

class ReportRepository {
  final _db = Supabase.instance.client;
  static const _cols = 'id, judul, kategori, lokasi, deskripsi, tanggal, status';

  Future<List<Report>> list() async {
    return await _db.from('laporan').select(_cols)
        .order('created_at', ascending: false)
        .order('id', ascending: false);
  }

  Future<void> add(Report data) async {
    await _db.from('laporan').insert(data);
  }

  Future<void> edit(int id, Report data) async {
    final result = await _db.from('laporan').update(data)
        .eq('id', id).select('id').maybeSingle();
    if (result == null) throw StateError('Laporan tidak dapat diubah.');
  }

  Future<void> remove(int id) async {
    final result = await _db.from('laporan')
        .delete().eq('id', id).select('id').maybeSingle();
    if (result == null) throw StateError('Laporan tidak dapat dihapus.');
  }
}
