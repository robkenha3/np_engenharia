import 'package:flutter/material.dart';
import 'package:np_engenharia/components/primary_button.dart';
import 'package:np_engenharia/screens/login_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 246, 246, 246),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Image.asset('assets/images/logo.png', height: 250),

              const SizedBox(height: 30),

              const Text(
                'Bem-vindo ao',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const Text(
                'Obra BOX',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 32, color: Colors.black),
              ),

              const SizedBox(height: 8),

              const Text(
                'Organize, acompanhe e valide cada etapa da sua obra com segurança.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Color.fromARGB(185, 0, 0, 0),
                ),
              ),

              const SizedBox(height: 32),

              PrimaryButton(
                text: 'Começar',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const LoginScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
