import 'package:supabase_flutter/supabase_flutter.dart';
import '../../models/user_model.dart';

class AuthService {
  final _supabase = Supabase.instance.client;

  Future<UserModel?> login({
    required String email,
    required String password,
  }) async {
    try {
      //Eksekusi login via Supabase Auth
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      final user = response.user;
      if (user == null) throw Exception('Email atau password salah');

      //Jika login berhasil, ambil data role dari tabel public.users
      final userData = await _supabase
          .from('users')
          .select()
          .eq('id', user.id)
          .single();

      //Kembalikan data dalam bentuk UserModel
      return UserModel.fromJson(userData);
    } on AuthException catch (e) {
      throw Exception('Autentikasi Gagal: ${e.message}');
    } catch (e) {
      throw Exception('Terjadi kesalahan sistem: $e');
    }
  }

  Future<void> logout() async {
    await _supabase.auth.signOut();
  }
}
