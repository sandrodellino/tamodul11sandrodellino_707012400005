import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/supabase_config.dart';

class AuthService {
  /// Registrasi akun baru dengan Supabase Auth.
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    await supabase.auth.signUp(
      email: email,
      password: password,
      data: {'full_name': name},
    );
  }

  /// Login dengan email dan password.
  Future<void> login({required String email, required String password}) async {
    await supabase.auth.signInWithPassword(email: email, password: password);
  }

  /// Logout dan hapus sesi.
  Future<void> logout() async {
    await supabase.auth.signOut();
  }

  /// Pemeriksaan sesi: true jika pengguna masih login.
  bool get hasSession => supabase.auth.currentSession != null;

  User? get currentUser => supabase.auth.currentUser;

  String get displayName {
    final meta = currentUser?.userMetadata;
    return (meta?['full_name'] as String?) ?? currentUser?.email ?? '-';
  }
}
