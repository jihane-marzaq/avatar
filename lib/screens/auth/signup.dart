// ignore_for_file: unused_import

import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final SupabaseClient = Supabase.instance.client;

  // sign in with email+password:
  Future<AuthResponse> signInWithEmailPassword(
    String email,
    String password,
  ) async {
    final response = await SupabaseClient.auth.signInWithPassword(
      email: email,
      password: password,
    );
    return response;
  }

  // sign up with email password:
  Future<AuthResponse> signUpWithEmailPassword(
    String email,
    String password,
  ) async {
    final response = await SupabaseClient.auth.signUp(
      email: email,
      password: password,
    );
    return response;
  }

  // sign out :
  Future<void> signOut() async {
    await SupabaseClient.auth.signOut();
  }

  // get user email :
  String? getCurrentUserEmail() {
    final Session = SupabaseClient.auth.currentSession;
    final user = Session?.user;
    return user?.email;
  }
}
