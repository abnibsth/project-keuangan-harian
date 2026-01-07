import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String _keyIsLoggedIn = 'is_logged_in';
  static const String _keyUserId = 'user_id';
  static const String _keyUserEmail = 'user_email';
  static const String _keyUserName = 'user_name';
  static const String _keyUsers = 'users';

  Future<bool> register(String email, String password, String name) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final usersJson = prefs.getString(_keyUsers) ?? '{}';
      
      // Parse existing users
      final Map<String, dynamic> users = {};
      if (usersJson.isNotEmpty) {
        // Simple JSON parsing (for production, use proper JSON library)
        // For now, we'll use a simple format: email:password:name
        final lines = usersJson.split('\n');
        for (var line in lines) {
          if (line.isNotEmpty) {
            final parts = line.split(':');
            if (parts.length >= 3) {
              users[parts[0]] = {
                'password': parts[1],
                'name': parts.sublist(2).join(':'),
              };
            }
          }
        }
      }

      // Check if email already exists
      if (users.containsKey(email)) {
        return false;
      }

      // Add new user
      users[email] = {
        'password': password,
        'name': name,
      };

      // Save users (simple format: email:password:name)
      final usersString = users.entries
          .map((e) => '${e.key}:${e.value['password']}:${e.value['name']}')
          .join('\n');
      await prefs.setString(_keyUsers, usersString);

      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final usersJson = prefs.getString(_keyUsers) ?? '{}';

      if (usersJson.isEmpty) {
        return false;
      }

      // Parse users
      final lines = usersJson.split('\n');
      for (var line in lines) {
        if (line.isNotEmpty) {
          final parts = line.split(':');
          if (parts.length >= 3 && parts[0] == email) {
            if (parts[1] == password) {
              // Login successful
              await prefs.setBool(_keyIsLoggedIn, true);
              await prefs.setString(_keyUserEmail, email);
              await prefs.setString(_keyUserName, parts.sublist(2).join(':'));
              await prefs.setString(_keyUserId, email); // Use email as user ID
              return true;
            }
          }
        }
      }

      return false;
    } catch (e) {
      return false;
    }
  }

  Future<bool> isLoggedIn() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_keyIsLoggedIn) ?? false;
    } catch (e) {
      return false;
    }
  }

  Future<String?> getCurrentUserEmail() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_keyUserEmail);
    } catch (e) {
      return null;
    }
  }

  Future<String?> getCurrentUserName() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_keyUserName);
    } catch (e) {
      return null;
    }
  }

  Future<void> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyIsLoggedIn, false);
      await prefs.remove(_keyUserEmail);
      await prefs.remove(_keyUserName);
      await prefs.remove(_keyUserId);
    } catch (e) {
      // Ignore errors
    }
  }
}

