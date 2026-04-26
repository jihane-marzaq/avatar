import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';

class AuthService {
  final supabase = Supabase.instance.client;

  Future<String?> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      // 🔐 créer compte auth
      final response = await supabase.auth.signUp(
        email: email,
        password: password,
      );

      final user = response.user;

      if (user == null) {
        return "Erreur lors de la création du compte";
      }

      // 🗄️ enregistrer dans table users
      final newUser = UserModel(
        idUser: 00,
        email: email,
        last_name: name,
        first_name: '',
        phone: '00',
        age: 0,
        gender: '',
        password: password,
        createdAt: DateTime.now(),
      );

      await supabase.from('users').insert(newUser.toJson());

      return null; // succès
    } catch (e) {
      return e.toString();
    }
  }
}
