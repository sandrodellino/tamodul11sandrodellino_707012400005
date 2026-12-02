import 'package:flutter/material.dart';

import '../models/energy_record.dart';
import '../services/energy_service.dart';
import '../utils/ui.dart';

/// Form Create (record == null) dan Update (record != null).
/// 5 input: nama perangkat, daya (W), durasi (jam), konsumsi (kWh, otomatis), tanggal.
class EnergyFormScreen extends StatefulWidget {
  final EnergyRecord? record;
  const EnergyFormScreen({super.key, this.record});

  @override
  State<EnergyFormScreen> createState() => _EnergyFormScreenState();
}

class _EnergyFormScreenState extends State<EnergyFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameC = TextEditingController();
  final _powerC = TextEditingController();
  final _durationC = TextEditingController();
  final _energyC = TextEditingController();
  final _service = EnergyService();
  DateTime _date = DateTime.now();
  bool _loading = false;

  bool get _isEdit => widget.record != null;

  @override
  void initState() {
    super.initState();
    final r = widget.record;
    if (r != null) {
      _nameC.text = r.deviceName;
      _powerC.text = formatAngka(r.powerWatt);
      _durationC.text = formatAngka(r.durationHours);
      _date = r.recordDate;
    }
    _powerC.addListener(_recalculate);
    _durationC.addListener(_recalculate);
    _recalculate();
  }

  @override
  void dispose() {
    _nameC.dispose();
    _powerC.dispose();
    _durationC.dispose();
    _energyC.dispose();
    super.dispose();
  }

  double? _parse(String s) => double.tryParse(s.trim().replaceAll(',', '.'));

  /// Konsumsi energi dihitung otomatis: kWh = Watt x Jam / 1000
  void _recalculate() {
    final w = _parse(_powerC.text);
    final h = _parse(_durationC.text);
    if (w != null && h != null) {
      _energyC.text = formatAngka(EnergyRecord.hitungKwh(w, h), digits: 4);
    } else {
      _energyC.text = '';
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final watt = _parse(_powerC.text)!;
    final jam = _parse(_durationC.text)!;
    final record = EnergyRecord(
      deviceName: _nameC.text.trim(),
      powerWatt: watt,
      durationHours: jam,
      energyKwh: EnergyRecord.hitungKwh(watt, jam),
      recordDate: _date,
    );

    setState(() => _loading = true);
    try {
      if (_isEdit) {
        await _service.update(widget.record!.id!, record);
      } else {
        await _service.insert(record);
      }
      if (!mounted) return;
      showSnack(context,
          _isEdit ? 'Data berhasil diperbarui' : 'Data berhasil disimpan');
      Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) showSnack(context, 'Gagal menyimpan: $e', error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Ubah Pencatatan' : 'Tambah Pencatatan')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameC,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Nama perangkat',
                  hintText: 'Contoh: Kulkas, AC, Kipas Angin',
                  prefixIcon: Icon(Icons.devices_other),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Nama perangkat wajib diisi'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _powerC,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Daya listrik (Watt)',
                  prefixIcon: Icon(Icons.flash_on),
                  suffixText: 'W',
                ),
                validator: (v) {
                  final n = _parse(v ?? '');
                  if (n == null) return 'Masukkan angka yang valid';
                  if (n <= 0) return 'Daya harus lebih dari 0';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _durationC,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Durasi penggunaan (jam)',
                  prefixIcon: Icon(Icons.timer_outlined),
                  suffixText: 'jam',
                ),
                validator: (v) {
                  final n = _parse(v ?? '');
                  if (n == null) return 'Masukkan angka yang valid';
                  if (n <= 0) return 'Durasi harus lebih dari 0';
                  if (n > 24) return 'Durasi maksimal 24 jam per hari';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _energyC,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'Konsumsi energi (kWh) - otomatis',
                  helperText: 'kWh = Daya (W) x Durasi (jam) / 1000',
                  prefixIcon: Icon(Icons.calculate_outlined),
                  suffixText: 'kWh',
                  filled: true,
                ),
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Tanggal pencatatan',
                    prefixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(formatTanggal(_date)),
                ),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton.icon(
                  onPressed: _loading ? null : _save,
                  icon: _loading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.save),
                  label: Text(_isEdit ? 'Simpan Perubahan' : 'Simpan'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
