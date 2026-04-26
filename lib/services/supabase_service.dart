import 'dart:convert';
import 'package:flutter_application_1/models/user_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/physio_data.dart';
import '../models/predict_model.dart';
import 'package:http/http.dart' as http;

class SupabaseService {
  final supabase = Supabase.instance.client;

  // 🔹 GET latest physio

  Future<PhysioData?> getLatestPhysio() async {
    try {
      print('🔄 Appel HTTP direct...');

      const anonKey =
          'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im1naW50amdtZHJkanBtamdleXRhIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzU3NjA0NDQsImV4cCI6MjA5MTMzNjQ0NH0.I3dRB98Fw7xsSkgNPW226GGKxOXnLKN_SmlZoVuyYPw';

      final response = await http.get(
        Uri.parse(
          'https://mgintjgmdrdjpmjgeyta.supabase.co/rest/v1/physio_variables?select=*&order=time_of_record.desc&limit=1',
        ),
        headers: {
          'apikey': anonKey,
          'Authorization': 'Bearer $anonKey',
          'Accept-Profile': 'public', // ← ajoute ça
          'Content-Type': 'application/json',
        },
      );

      print('📦 Status: ${response.statusCode}');
      print('📦 Body: ${response.body}');

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        if (data.isEmpty) {
          print('⚠️ Table vide');
          return null;
        }
        return PhysioData.fromJson(data.first);
      }

      print('❌ Erreur HTTP ${response.statusCode}: ${response.body}');
      return null;
    } catch (e) {
      print('❌ Exception: $e');
      return null;
    }
  }

  // 🔹 GET latest prediction
  Future<PredictResult?> getLatestPrediction() async {
    final response = await supabase
        .from('predic_results')
        .select()
        .order('time_of_creation', ascending: false)
        .limit(1)
        .maybeSingle();

    if (response == null) return null;

    return PredictResult.fromJson(response);
  }

  Future<List<Map<String, dynamic>>> getAlertes() async {
    // Jointure alertes + predic_results pour récupérer le status
    final response = await supabase
        .from('alertes')
        .select('''
        id_alerte,
        id_user,
        id_contact,
        time_of_alert,
        predic_results (
          id_predict,
          status_predict
        )
      ''')
        .order('time_of_alert', ascending: false);

    return List<Map<String, dynamic>>.from(response);
  }

  Future<UserModel?> getUserById(int userId) async {
    final response = await supabase
        .from('users')
        .select()
        .eq('id_user', userId)
        .maybeSingle();

    if (response == null) return null;
    return UserModel.fromJson(response);
  }

  // 🔥 REALTIME STREAM PHYSIO
  Stream<List<Map<String, dynamic>>> physioStream() {
    return supabase.from('physio_variables').stream(primaryKey: ['id']);
  }

  // 🔥 REALTIME STREAM PREDICTION
  Stream<List<Map<String, dynamic>>> predictionStream() {
    return supabase.from('predic_results').stream(primaryKey: ['id']);
  }
}
