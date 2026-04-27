import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static final _client = Supabase.instance.client;

  // 🔑 Login
  static Future<void> login(String email, String password) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      if (response.user == null) {
        throw Exception('Invalid email or password.');
      }
    } catch (e) {
      throw Exception(_parseError(e.toString(), context: 'login'));
    }
  }

  // 🔑 Register
  static Future<void> register(
      String email, String password, String username) async {
    try {
      final response = await _client.auth.signUp(
        email: email,
        password: password,
        data: {'username': username}, // ✅ include username in metadata
      );

      if (response.user != null) {
        await _client.from('profiles').insert({
          'id': response.user!.id,
          'email': response.user!.email,
          'username': username,
        });
      } else {
        throw Exception('Registration failed.');
      }
    } catch (e) {
      throw Exception(_parseError(e.toString(), context: 'register'));
    }
  }

  // 🚪 Sign out
  static Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } catch (e) {
      throw Exception('Sign out failed. Please try again.');
    }
  }

  // 🗑️ Delete account (requires service role or backend function)
  static Future<void> deleteAccount() async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) throw Exception('No user logged in.');

      await _client.from('profiles').delete().eq('id', user.id);
      await _client.auth.signOut();
    } catch (e) {
      throw Exception('Delete account failed. Please try again.');
    }
  }

  // 🔒 Change password
  static Future<void> changePassword(String newPassword) async {
    try {
      await _client.auth.updateUser(UserAttributes(password: newPassword));
    } catch (e) {
      throw Exception('Password change failed. Please try again.');
    }
  }

  // 🧠 Normalize Supabase error messages
  static String _parseError(String raw, {required String context}) {
    final lower = raw.toLowerCase();

    if (lower.contains('anonymous_provider_disabled')) {
      return 'Please enter email, password, and username.';
    }
    if (lower.contains('username')) {
      return 'Username already taken.';
    }
    if (lower.contains('email')) {
      return 'Email already registered.';
    }
    if (lower.contains('invalid login credentials')) {
      return 'Invalid email or password.';
    }
    if (lower.contains('password')) {
      return 'Password is too weak or invalid.';
    }

    return context == 'login'
        ? 'Login failed. Please check your credentials.'
        : 'Registration failed. Please check your input.';
  }
}
