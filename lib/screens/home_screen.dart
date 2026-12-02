import 'package:flutter/material.dart';

import '../config/supabase_config.dart';
import '../models/energy_record.dart';
import '../services/auth_service.dart';
import '../services/energy_service.dart';
import '../utils/ui.dart';

/// Halaman utama: ringkasan konsumsi energi.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<EnergyRecord>> _future;

  @override
  void initState() {
    super.initState();
    _future = EnergyService().fetchAll();
  }

  Future<void> _reload() async {
    setState(() => _future = EnergyService().fetchAll());
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('SmartEnergy')),
      body: FutureBuilder<List<EnergyRecord>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Gagal memuat data:\n${snap.error}',
                    textAlign: TextAlign.center),
              ),
            );
          }
          final data = snap.data ?? [];
          final now = DateTime.now();
          final bulanIni = data
              .where((r) =>
                  r.recordDate.year == now.year &&
                  r.recordDate.month == now.month)
              .toList();

          final totalBulan =
              bulanIni.fold<double>(0, (s, r) => s + r.energyKwh);
          final totalSemua = data.fold<double>(0, (s, r) => s + r.energyKwh);

          // Akumulasi kWh per perangkat (bulan ini) -> 3 terboros
          final perDevice = <String, double>{};
          for (final r in bulanIni) {
            perDevice.update(r.deviceName, (v) => v + r.energyKwh,
                ifAbsent: () => r.energyKwh);
          }
          final top = perDevice.entries.toList()
            ..sort((a, b) => b.value.compareTo(a.value));
          final top3 = top.take(3).toList();
          final maxVal = top3.isEmpty ? 1.0 : top3.first.value;

          return RefreshIndicator(
            onRefresh: _reload,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text('Halo, ${AuthService().displayName} 👋',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 4),
                const Text('Ringkasan konsumsi listrik rumah tangga Anda'),
                const SizedBox(height: 16),
                Card(
                  color: color.primaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Konsumsi bulan ini'),
                        const SizedBox(height: 4),
                        Text('${formatAngka(totalBulan)} kWh',
                            style: Theme.of(context)
                                .textTheme
                                .displaySmall
                                ?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text(
                            'Estimasi biaya: ${formatRupiah(totalBulan * kTarifPerKwh)}'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        icon: Icons.receipt_long,
                        label: 'Total pencatatan',
                        value: '${data.length}',
                      ),
                    ),
                    Expanded(
                      child: _StatCard(
                        icon: Icons.bolt,
                        label: 'Total semua (kWh)',
                        value: formatAngka(totalSemua),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text('Perangkat paling boros (bulan ini)',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                if (top3.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                          'Belum ada data bulan ini. Tekan tombol "Catat" untuk menambahkan.'),
                    ),
                  )
                else
                  ...top3.map((e) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(e.key),
                                Text('${formatAngka(e.value)} kWh'),
                              ],
                            ),
                            const SizedBox(height: 4),
                            LinearProgressIndicator(
                              value: e.value / maxVal,
                              minHeight: 8,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ],
                        ),
                      )),
                const SizedBox(height: 16),
                Card(
                  color: Colors.amber.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Icon(Icons.lightbulb, color: Colors.amber),
                        const SizedBox(width: 12),
                        Expanded(child: Text(_tip(top3))),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Rekomendasi sederhana berdasarkan perangkat terboros.
  String _tip(List<MapEntry<String, double>> top3) {
    if (top3.isEmpty) {
      return 'Catat pemakaian perangkat Anda untuk mendapatkan saran penghematan.';
    }
    return 'Perangkat "${top3.first.key}" paling banyak memakai energi bulan ini. '
        'Kurangi durasi pemakaian atau matikan saat tidak digunakan.';
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _StatCard(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 8),
            Text(value,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold)),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
