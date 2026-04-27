import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth_state.dart' as auth;

class AuthCubit extends Cubit<auth.AuthState> {
  AuthCubit() : super(auth.AuthInitial());

  Future<void> register(String email, String password, String username) async {
    emit(auth.AuthLoading());
    try {
      final response = await Supabase.instance.client.auth.signUp(
        email: email,
        password: password,
        data: {'username': username},
      );
      if (response.user != null) {
        emit(auth.AuthSuccess());
      } else {
        emit(auth.AuthFailure('Registration failed. Please try again.'));
      }
    } on AuthException catch (e) {
      emit(auth.AuthFailure(_parseError(e.message, context: 'register')));
    } catch (_) {
      emit(auth.AuthFailure('Registration failed. Please try again.'));
    }
  }

  Future<void> login(String email, String password) async {
    emit(auth.AuthLoading());
    try {
      final response = await Supabase.instance.client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      if (response.user != null) {
        emit(auth.AuthSuccess());
      } else {
        emit(auth.AuthFailure('Login failed. Please try again.'));
      }
    } on AuthException catch (e) {
      emit(auth.AuthFailure(_parseError(e.message, context: 'login')));
    } catch (_) {
      emit(auth.AuthFailure('Login failed. Please try again.'));
    }
  }

  Future<void> resetPassword(String email) async {
    emit(auth.AuthLoading());
    try {
      await Supabase.instance.client.auth.resetPasswordForEmail(
        email.trim().toLowerCase(),
        redirectTo: 'connectapp://reset', // ✅ Supabase reset link
      );
      emit(auth.AuthSuccess());
    } on AuthException catch (e) {
      emit(auth.AuthFailure(_parseError(e.message, context: 'reset')));
    } catch (_) {
      emit(auth.AuthFailure('Password reset failed. Please try again.'));
    }
  }

  Future<void> signOut() async {
    emit(auth.AuthLoading());
    try {
      await Supabase.instance.client.auth.signOut();
      emit(auth.AuthSuccess());
    } on AuthException catch (e) {
      emit(auth.AuthFailure(_parseError(e.message, context: 'signout')));
    } catch (_) {
      emit(auth.AuthFailure('Sign out failed. Please try again.'));
    }
  }

  /// ✅ New method to fetch the current user's email via RPC
  Future<void> fetchUserEmail() async {
    emit(auth.AuthLoading());
    try {
      final response = await Supabase.instance.client.rpc('get_user_email');
      final email = response.data as String?;
      if (email != null) {
        // You could emit a custom state carrying the email if needed
        emit(auth.AuthSuccess());
        // For now just log it
        print('User email: $email');
      } else {
        emit(auth.AuthFailure('No email found.'));
      }
    } catch (e) {
      emit(auth.AuthFailure('Failed to fetch email.'));
    }
  }

  String _parseError(String raw, {required String context}) {
    final lower = raw.toLowerCase();

    if (context == 'register') {
      if (lower.contains('anonymous_provider_disabled')) {
        return 'Please enter email, password, and username.';
      }
      if (lower.contains('username')) return 'Username already taken.';
      if (lower.contains('email')) return 'Email already registered.';
      if (lower.contains('password')) return 'Password is too weak.';
      return 'Registration failed. Please try again.';
    }

    if (context == 'login') {
      if (lower.contains('invalid login credentials')) {
        return 'Enter valid credentials.';
      }
      if (lower.contains('email')) return 'Email not found or incorrect.';
      if (lower.contains('password')) return 'Incorrect password.';
      return 'Login failed. Please check your credentials.';
    }

    if (context == 'reset') {
      if (lower.contains('email')) return 'Email not found.';
      return 'Password reset failed. Please try again.';
    }

    if (context == 'signout') {
      return 'Sign out failed. Please try again.';
    }

    return 'Something went wrong. Please try again.';
  }
}
