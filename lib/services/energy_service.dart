import '../config/supabase_config.dart';
import '../models/energy_record.dart';

class EnergyService {
  static const _table = 'energy_records';

  /// READ: ambil semua data milik pengguna (RLS otomatis memfilter).
  Future<List<EnergyRecord>> fetchAll() async {
    final data = await supabase
        .from(_table)
        .select()
        .order('record_date', ascending: false)
        .order('created_at', ascending: false);
    return (data as List)
        .map((e) => EnergyRecord.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  /// CREATE
  Future<void> insert(EnergyRecord record) async {
    await supabase.from(_table).insert(record.toMap());
  }

  /// UPDATE
  Future<void> update(String id, EnergyRecord record) async {
    await supabase.from(_table).update(record.toMap()).eq('id', id);
  }

  /// DELETE
  Future<void> delete(String id) async {
    await supabase.from(_table).delete().eq('id', id);
  }
}
