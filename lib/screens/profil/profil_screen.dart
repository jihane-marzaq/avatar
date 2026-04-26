import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../services/supabase_service.dart';

class ProfilScreen extends StatefulWidget {
  final int userId;
  const ProfilScreen({Key? key, required this.userId}) : super(key: key);

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  final service = SupabaseService();
  UserModel? user;
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  void loadUser() async {
    try {
      final data = await service.getUserById(widget.userId);
      setState(() {
        user = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  String getGenderLabel(String? gender) {
    switch (gender?.toLowerCase()) {
      case 'male':
      case 'homme':
        return '♂ Homme';
      case 'female':
      case 'femme':
        return '♀ Femme';
      default:
        return gender ?? 'Non renseigné';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil Patient')),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, size: 48, color: Colors.red),
                  const SizedBox(height: 12),
                  Text(
                    errorMessage!,
                    style: const TextStyle(color: Colors.red),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: loadUser,
                    child: const Text('Réessayer'),
                  ),
                ],
              ),
            )
          : user == null
          ? const Center(child: Text('Utilisateur introuvable'))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // ── Avatar ──
                  const SizedBox(height: 16),
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.blue.shade100,
                    child: Text(
                      '${(user?.first_name.isNotEmpty ?? false) ? user!.first_name[0] : '?'}'
                      '${(user?.last_name.isNotEmpty ?? false) ? user!.last_name[0] : '?'}',
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  const SizedBox(height: 4),
                  Text(
                    user!.email ?? '',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                  ),

                  const SizedBox(height: 24),

                  // ── Infos Card ──
                  Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        children: [
                          _InfoTile(
                            icon: Icons.person,
                            label: 'Nom complet',
                            value: '${user!.first_name} ${user!.last_name}',
                          ),
                          const Divider(height: 1, indent: 56),
                          _InfoTile(
                            icon: Icons.cake,
                            label: 'Âge',
                            value: '${user!.age} ans',
                          ),
                          const Divider(height: 1, indent: 56),
                          _InfoTile(
                            icon: Icons.wc,
                            label: 'Genre',
                            value: getGenderLabel(user!.gender),
                          ),
                          const Divider(height: 1, indent: 56),
                          _InfoTile(
                            icon: Icons.phone,
                            label: 'Téléphone',
                            value: user!.phone,
                          ),
                          const Divider(height: 1, indent: 56),
                          _InfoTile(
                            icon: Icons.email,
                            label: 'Email',
                            value: user!.email.isNotEmpty
                                ? user!.email
                                : 'Non renseigné',
                          ),
                          const Divider(height: 1, indent: 56),
                          _InfoTile(
                            icon: Icons.calendar_today,
                            label: 'Membre depuis',
                            value:
                                '${user!.createdAt.day}/${user!.createdAt.month}/${user!.createdAt.year}',
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ── Maladie card (statique pour l'instant) ──
                  Card(
                    color: Colors.blue.shade50,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const ListTile(
                      leading: Icon(
                        Icons.medical_information,
                        color: Colors.blue,
                      ),
                      title: Text(
                        'Maladie suivie',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text('Asthme chronique'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

// ── Widget réutilisable ──
class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: Colors.blue),
      title: Text(
        label,
        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
      ),
      subtitle: Text(
        value,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
      ),
    );
  }
}
