import 'package:flutter/material.dart';
import '../../models/alerte_model.dart';
import '../../services/supabase_service.dart';

class AlertesScreen extends StatefulWidget {
  const AlertesScreen({Key? key}) : super(key: key);

  @override
  State<AlertesScreen> createState() => _AlertesScreenState();
}

class _AlertesScreenState extends State<AlertesScreen> {
  final service = SupabaseService();
  List<Alerte> alertes = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadAlertes();
  }

  void loadAlertes() async {
    try {
      final data = await service.getAlertes();
      setState(() {
        alertes = data.map((e) => Alerte.fromJson(e)).toList();
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  Color getAlertColor(String? status) {
    switch (status) {
      case 'WARNING':
        return Colors.red;
      case 'CRITICAL':
        return Colors.orange;
      case 'NORMAL':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  IconData getAlertIcon(String? status) {
    switch (status) {
      case 'WARNING':
        return Icons.warning_rounded;
      case 'CRITICAL':
        return Icons.info_rounded;
      case 'NORMAL':
        return Icons.check_circle_rounded;
      default:
        return Icons.help_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Alertes")),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
          ? Center(child: Text('❌ $errorMessage'))
          : alertes.isEmpty
          ? const Center(child: Text('Aucune alerte'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: alertes.length,
              itemBuilder: (context, index) {
                final alerte = alertes[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: Icon(
                      getAlertIcon(alerte.statusPredict),
                      color: getAlertColor(alerte.statusPredict),
                      size: 36,
                    ),
                    title: Text(
                      alerte.statusPredict ?? 'NORMAL',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: getAlertColor(alerte.statusPredict),
                      ),
                    ),
                    subtitle: Text(
                      alerte.timeOfAlert.toString().substring(0, 16),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
