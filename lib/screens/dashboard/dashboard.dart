import 'package:flutter/material.dart';
import 'package:flutter_application_1/screens/alertes/alertes_screen.dart';
import 'package:logger/logger.dart';
import '../../services/supabase_service.dart';
import '../../models/physio_data.dart';
import '../../models/predict_model.dart';
import 'dart:async';
import '../../screens/profil/profil_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final service = SupabaseService();
  final logger = Logger();

  PhysioData? physio;
  PredictResult? prediction;
  String? errorMessage;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    loadInitialData();
    startPolling();
  }

  @override
  void dispose() {
    _timer?.cancel(); // ← important : arrêter le timer
    super.dispose();
  }

  void startPolling() {
    // Rafraîchit toutes les 1 secondes
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      loadInitialData();
      logger.d('🔄 Polling — rafraîchissement des données');
    });
  }

  void loadInitialData() async {
    logger.d('🚀 loadInitialData started');
    try {
      physio = await service.getLatestPhysio();
      logger.d('✅ physio = $physio');

      prediction = await service.getLatestPrediction();
      logger.d('✅ prediction = $prediction');

      setState(() => errorMessage = null);
    } catch (e) {
      logger.e('❌ Error loadInitialData: $e');
      setState(() => errorMessage = e.toString());
    }
  }

  // ✅ Convertit le texte en score numérique
  double getRiskScore(String? status_predict) {
    switch (status_predict) {
      case 'NORMAL':
        return 0.2;
      case 'CRITICAL':
        return 0.5;
      case 'WARNING':
        return 0.8;
      default:
        return 0.0;
    }
  }

  Color getRiskColor(double score) {
    if (score < 0.4) return Colors.green;
    if (score < 0.65) return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    // ✅ Toujours un double
    final double risk = getRiskScore(prediction?.status_predict);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Dashboard AVATAR"),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ProfilScreen(userId: 1), // ← ton id_user
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AlertesScreen()),
            ),
          ),
        ],
      ),
      body: physio == null
          ? Center(
              child: errorMessage != null
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error, size: 48, color: Colors.red),
                        const SizedBox(height: 16),
                        Text(
                          "Erreur de chargement",
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            errorMessage!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: loadInitialData,
                          child: const Text("Réessayer"),
                        ),
                      ],
                    )
                  : const CircularProgressIndicator(),
            )
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // 🔥 RISK CARD
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: getRiskColor(risk),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          "Risk Score",
                          style: TextStyle(color: Colors.white),
                        ),
                        Text(
                          risk.toStringAsFixed(2), // ✅ double garanti
                          style: const TextStyle(
                            fontSize: 30,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          prediction?.status_predict ??
                              'Normal', // ✅ texte réel
                          style: const TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.bloodtype, color: Colors.blue),
                      title: const Text("SpO2"),
                      trailing: Text(
                        "${physio!.spo2}%",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.favorite, color: Colors.red),
                      title: const Text("Heart Rate"),
                      trailing: Text(
                        "${physio!.heartRate} bpm",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.air, color: Colors.green),
                      title: const Text("Respiratory Rate"),
                      trailing: Text(
                        "${physio!.respiratoryRate} rpm",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
