import 'package:flutter/material.dart';

import '../models/energy_record.dart';
import '../services/energy_service.dart';
import '../utils/ui.dart';
import 'energy_form_screen.dart';

/// Read (ListView.builder), Update (tap item), Delete (AlertDialog).
class HistoryScreen extends StatefulWidget {
  final VoidCallback onChanged;
  const HistoryScreen({super.key, required this.onChanged});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _service = EnergyService();
  final _searchC = TextEditingController();
  late Future<List<EnergyRecord>> _future;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _future = _service.fetchAll();
  }

  @override
  void dispose() {
    _searchC.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    setState(() => _future = _service.fetchAll());
    await _future;
  }

  Future<void> _edit(EnergyRecord r) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => EnergyFormScreen(record: r)),
    );
    if (changed == true) widget.onChanged();
  }

  /// Delete dengan konfirmasi AlertDialog.
  Future<void> _delete(EnergyRecord r) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus data?'),
        content: Text(
            'Catatan "${r.deviceName}" tanggal ${formatTanggal(r.recordDate)} akan dihapus permanen.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal')),
          FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Hapus')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await _service.delete(r.id!);
      if (!mounted) return;
      showSnack(context, 'Data berhasil dihapus');
      widget.onChanged();
    } catch (e) {
      if (mounted) showSnack(context, 'Gagal menghapus: $e', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Pencatatan')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              controller: _searchC,
              decoration: InputDecoration(
                hintText: 'Cari nama perangkat...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchC.clear();
                          setState(() => _query = '');
                        },
                      ),
              ),
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<EnergyRecord>>(
              future: _future,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snap.hasError) {
                  return Center(child: Text('Gagal memuat data:\n${snap.error}'));
                }
                final all = snap.data ?? [];
                final items = all
                    .where((r) => r.deviceName.toLowerCase().contains(_query))
                    .toList();

                if (items.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: _reload,
                    child: ListView(children: const [
                      SizedBox(height: 120),
                      Icon(Icons.inbox_outlined, size: 64, color: Colors.grey),
                      SizedBox(height: 8),
                      Center(child: Text('Belum ada data pencatatan')),
                    ]),
                  );
                }

                return RefreshIndicator(
                  onRefresh: _reload,
                  child: ListView.builder(
                    padding: const EdgeInsets.only(bottom: 88, top: 8),
                    itemCount: items.length,
                    itemBuilder: (context, i) {
                      final r = items[i];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 6),
                        child: ListTile(
                          onTap: () => _edit(r),
                          leading: CircleAvatar(
                            backgroundColor:
                                Theme.of(context).colorScheme.primaryContainer,
                            child: const Icon(Icons.power),
                          ),
                          title: Text(r.deviceName,
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(
                              '${formatAngka(r.powerWatt)} W • ${formatAngka(r.durationHours)} jam\n'
                              '${formatTanggal(r.recordDate)}'),
                          isThreeLine: true,
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(formatAngka(r.energyKwh, digits: 3),
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16)),
                                  const Text('kWh',
                                      style: TextStyle(fontSize: 11)),
                                ],
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline,
                                    color: Colors.red),
                                onPressed: () => _delete(r),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
