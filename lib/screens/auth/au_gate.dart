import 'package:flutter/material.dart';
import 'package:flutter_application_1/pages/login_page.dart';
import 'package:flutter_application_1/screens/dashboard/dashboard.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      // Listen to auth state changes:
      stream: Supabase
          .instance
          .client
          .auth
          .onAuthStateChange, // un Stream qui surveille en temps réel si un utilisateur est connecté ou non.
      //build appropriate page based on auth state:
      builder: (context, snapshot) {
        // Loading ..
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // check if there is a valid session currently :
        final session = snapshot.hasData ? snapshot.data!.session : null;

        if (session != null) {
          return DashboardScreen();
        } else {
          return const LoginPage();
        }
      },
    );
  }
}
