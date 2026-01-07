import 'package:flutter/foundation.dart';
import '../services/auth_service_supabase.dart';

class AuthProvider with ChangeNotifier {
  final AuthServiceSupabase _service = AuthServiceSupabase();
  bool _isLoggedIn = false;
  bool _isLoading = false;
  String? _userEmail;
  String? _userName;

  bool get isLoggedIn => _isLoggedIn;
  bool get isLoading => _isLoading;
  String? get userEmail => _userEmail;
  String? get userName => _userName;

  Future<void> checkAuthStatus() async {
    _isLoading = true;
    notifyListeners();

    _isLoggedIn = await _service.isLoggedIn();
    if (_isLoggedIn) {
      _userEmail = await _service.getCurrentUserEmail();
      _userName = await _service.getCurrentUserName();
    }

    _isLoading = false;
    notifyListeners();
  }

  String? _lastErrorMessage;

  String? get lastErrorMessage => _lastErrorMessage;

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _lastErrorMessage = null;
    notifyListeners();

    final result = await _service.login(email, password);
    if (result['success'] == true) {
      _isLoggedIn = true;
      _userEmail = await _service.getCurrentUserEmail();
      _userName = await _service.getCurrentUserName();
      _isLoading = false;
      notifyListeners();
      return true;
    } else {
      _lastErrorMessage = result['message'] ?? 'Login gagal';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<Map<String, dynamic>> register(String email, String password, String name) async {
    _isLoading = true;
    _lastErrorMessage = null;
    notifyListeners();

    final result = await _service.register(email, password, name);
    // Tidak auto login setelah registrasi. User harus login manual.
    if (result['success'] != true) {
      _isLoggedIn = false;
      _lastErrorMessage = result['message'] ?? 'Registrasi gagal';
    }

    _isLoading = false;
    notifyListeners();
    return result;
  }

  Future<void> logout() async {
    await _service.logout();
    _isLoggedIn = false;
    _userEmail = null;
    _userName = null;
    notifyListeners();
  }
}

