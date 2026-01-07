import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthServiceSupabase {
  final SupabaseClient _supabase = Supabase.instance.client;
  static const String _keyIsLoggedIn = 'is_logged_in';
  static const String _keyUserEmail = 'user_email';
  static const String _keyUserName = 'user_name';

  Future<Map<String, dynamic>> register(String email, String password, String name) async {
    try {
      // Sign up user dengan Supabase
      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: {
          'name': name,
        },
      );

      if (response.user != null) {
        // Cek apakah email perlu dikonfirmasi
        if (response.session == null) {
          // Email confirmation diperlukan
          return {
            'success': true,
            'needsConfirmation': true,
            'message': 'Silakan cek email untuk konfirmasi akun Anda',
          };
        }
        
        return {
          'success': true,
          'needsConfirmation': false,
          'message': 'Registrasi berhasil',
        };
      }
      return {
        'success': false,
        'message': 'Registrasi gagal',
      };
    } catch (e) {
      print('Register error: $e');
      String errorMessage = 'Registrasi gagal';
      if (e.toString().contains('already registered')) {
        errorMessage = 'Email sudah terdaftar';
      } else if (e.toString().contains('Invalid email')) {
        errorMessage = 'Email tidak valid';
      } else if (e.toString().contains('Password')) {
        errorMessage = 'Password terlalu lemah';
      }
      return {
        'success': false,
        'message': errorMessage,
      };
    }
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user != null && response.session != null) {
        // Simpan status login di SharedPreferences untuk kompatibilitas
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool(_keyIsLoggedIn, true);
        await prefs.setString(_keyUserEmail, email);
        await prefs.setString(_keyUserName, response.user?.userMetadata?['name'] ?? 'User');
        return {
          'success': true,
          'message': 'Login berhasil',
        };
      }
      return {
        'success': false,
        'message': 'Login gagal',
      };
    } catch (e) {
      print('Login error: $e');
      String errorMessage = 'Email atau password salah';
      
      // Handle error spesifik dari Supabase
      final errorString = e.toString().toLowerCase();
      if (errorString.contains('invalid login credentials')) {
        errorMessage = 'Email atau password salah';
      } else if (errorString.contains('email not confirmed')) {
        errorMessage = 'Email belum dikonfirmasi. Silakan cek email Anda';
      } else if (errorString.contains('user not found')) {
        errorMessage = 'Email tidak terdaftar';
      }
      
      return {
        'success': false,
        'message': errorMessage,
      };
    }
  }

  Future<bool> isLoggedIn() async {
    try {
      // Cek session dari Supabase
      final session = _supabase.auth.currentSession;
      if (session != null) {
        return true;
      }
      
      // Fallback ke SharedPreferences untuk kompatibilitas
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_keyIsLoggedIn) ?? false;
    } catch (e) {
      return false;
    }
  }

  Future<String?> getCurrentUserEmail() async {
    try {
      // Ambil dari Supabase session
      final user = _supabase.auth.currentUser;
      if (user != null && user.email != null) {
        return user.email;
      }
      
      // Fallback ke SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_keyUserEmail);
    } catch (e) {
      return null;
    }
  }

  Future<String?> getCurrentUserName() async {
    try {
      // Ambil dari Supabase user metadata
      final user = _supabase.auth.currentUser;
      if (user != null) {
        return user.userMetadata?['name'] as String?;
      }
      
      // Fallback ke SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_keyUserName);
    } catch (e) {
      return null;
    }
  }

  Future<void> logout() async {
    try {
      // Logout dari Supabase
      await _supabase.auth.signOut();
      
      // Clear SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyIsLoggedIn, false);
      await prefs.remove(_keyUserEmail);
      await prefs.remove(_keyUserName);
    } catch (e) {
      print('Logout error: $e');
    }
  }
}

