import 'package:supabase_flutter/supabase_flutter.dart';

/// Isi dengan data dari Supabase Dashboard > Project Settings > API.
/// Gunakan "anon public key" (BUKAN service_role key).
class SupabaseConfig {
  static const String url = 'https://txujhusercirlokiudtx.supabase.co';
static const String anonKey = 'sb_publishable_xxxxxxxx';
}

SupabaseClient get supabase => Supabase.instance.client;

/// Tarif listrik per kWh (rupiah) untuk estimasi biaya. Sesuaikan dengan tarif PLN Anda.
const double kTarifPerKwh = 1444.70;
