import 'package:flutter/material.dart';
import 'package:flutter_application_1/pages/register_page.dart';
import 'package:flutter_application_1/screens/auth/signup.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  //get auth service:
  final authService = AuthService();

  // text controllers:
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  // login button pressed:
  void login() async {
    // prepare data :
    final email = emailController.text;
    final password = passwordController.text;

    // attempt login:
    try {
      await authService.signInWithEmailPassword(email, password);
    } catch (e) {
      // show error message:
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Login failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('  Login  ')),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 50.0),

        children: [
          TextField(
            controller: emailController,
            decoration: InputDecoration(labelText: 'Email'),
          ),

          TextField(
            controller: passwordController,
            decoration: InputDecoration(labelText: 'Password'),
          ),

          const SizedBox(height: 12.0),

          ElevatedButton(onPressed: login, child: Text('Login')),

          // go to register page to sign up :
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const RegisterPage()),
              );
            },
            child: const Center(child: Text('Don\'t have an account? ')),
          ),
        ],
      ),
    );
  }
}
