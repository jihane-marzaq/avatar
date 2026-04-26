import 'package:flutter/material.dart';
import 'package:flutter_application_1/screens/auth/signup.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  //get auth service:
  final authService = AuthService();

  // text controllers:
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  // sign up button pressed:
  void signUp() async {
    // prepare data ;
    final email = emailController.text;
    final password = passwordController.text;
    final confirmPassword = confirmPasswordController.text;

    // check that password and confirm password match:
    if (password != confirmPassword) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Passwords dono\'t match')));
      return;
    }

    // attempt sign up :
    try {
      await authService.signUpWithEmailPassword(email, password);

      // pop this register page:
      Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Sign up failed: $e')));
      }
      // show error message:
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('  Sign Up  ')),
      body: ListView(
        padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 50.0),

        children: [
          TextField(
            controller: emailController,
            decoration: InputDecoration(labelText: 'Email'),
          ),

          TextField(
            controller: passwordController,
            decoration: InputDecoration(labelText: 'Password'),
            obscureText: true,
          ),
          TextField(
            controller: confirmPasswordController,
            decoration: InputDecoration(labelText: 'Confirm Password'),
            obscureText: true,
          ),

          const SizedBox(height: 12.0),

          ElevatedButton(onPressed: signUp, child: Text('Sign Up')),
        ],
      ),
    );
  }
}
