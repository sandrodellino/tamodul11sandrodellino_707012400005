class EnergyRecord {
  final String? id;
  final String deviceName;
  final double powerWatt;
  final double durationHours;
  final double energyKwh;
  final DateTime recordDate;

  EnergyRecord({
    this.id,
    required this.deviceName,
    required this.powerWatt,
    required this.durationHours,
    required this.energyKwh,
    required this.recordDate,
  });

  /// Rumus: kWh = (Watt x Jam) / 1000
  static double hitungKwh(double watt, double jam) => (watt * jam) / 1000;

  factory EnergyRecord.fromMap(Map<String, dynamic> map) {
    return EnergyRecord(
      id: map['id'] as String?,
      deviceName: map['device_name'] as String,
      powerWatt: (map['power_watt'] as num).toDouble(),
      durationHours: (map['duration_hours'] as num).toDouble(),
      energyKwh: (map['energy_kwh'] as num).toDouble(),
      recordDate: DateTime.parse(map['record_date'] as String),
    );
  }

  /// user_id tidak dikirim: diisi otomatis oleh database (default auth.uid()).
  Map<String, dynamic> toMap() {
    return {
      'device_name': deviceName,
      'power_watt': powerWatt,
      'duration_hours': durationHours,
      'energy_kwh': energyKwh,
      'record_date': recordDate.toIso8601String().substring(0, 10),
    };
  }
}
