import 'package:supabase_flutter/supabase_flutter.dart';

/// Semua urusan akun lewat Supabase Auth.
class AuthService {
  final GoTrueClient _auth = Supabase.instance.client.auth;

  /// Sesi yang tersimpan di HP (null jika belum login / sudah logout).
  Session? get currentSession => _auth.currentSession;
  User? get currentUser => _auth.currentUser;

  /// Registrasi akun baru. Karena konfirmasi email dimatikan di Supabase,
  /// akun langsung aktif dan sesi langsung dibuat.
  Future<AuthResponse> register(String email, String password) {
    return _auth.signUp(email: email.trim(), password: password);
  }

  Future<AuthResponse> login(String email, String password) {
    return _auth.signInWithPassword(email: email.trim(), password: password);
  }

  Future<void> logout() => _auth.signOut();
}
