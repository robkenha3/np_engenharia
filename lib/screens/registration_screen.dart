// [screens/registration_screen.dart]

import 'package:flutter/material.dart';
import 'package:np_engenharia/components/custom_app_bar.dart';
import 'package:np_engenharia/components/custom_form_field.dart';
import 'package:np_engenharia/components/primary_button.dart';
import 'package:np_engenharia/components/secondary_button.dart';
import 'package:np_engenharia/data/api/auth_api.dart';
import 'package:np_engenharia/model/user_model.dart'; // IMPORTAR O MODELO
import 'package:np_engenharia/screens/home_screen.dart';
import 'package:np_engenharia/screens/login_screen.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({Key? key}) : super(key: key);

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();
  final _confirmSenhaController = TextEditingController();

  final List<String> _cargos = ['engenheiro', 'gerente'];
  String? _selectedCargo;

  bool _isLoading = false;
  final AuthApi _authApi = AuthApi();

  @override
  void dispose() {
    _nomeController.dispose();
    _emailController.dispose();
    _senhaController.dispose();
    _confirmSenhaController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (_formKey.currentState == null || !_formKey.currentState!.validate()) {
      return;
    }
    if (_senhaController.text != _confirmSenhaController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('As senhas não conferem.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    if (_selectedCargo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor, selecione um cargo.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final userModel = await _authApi.registerAndCreateProfile(
        nome: _nomeController.text.trim(),
        email: _emailController.text.trim(),
        password: _senhaController.text,
        cargo: _selectedCargo!,
      );

      if (mounted) {
        // ---- MUDANÇA AQUI ----
        // Agora passamos o 'userModel' para a HomeScreen
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) =>
                HomeScreen(user: userModel), // Passa o usuário
          ),
          (route) => false,
        );
        // ---- FIM DA MUDANÇA ----
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao cadastrar: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CustomAppBar(title: ''),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Cadastrar-se',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 40),
                CustomFormField(
                  label: 'Nome',
                  hintText: 'Digite seu nome completo',
                  controller: _nomeController,
                  validator: (value) => (value == null || value.isEmpty)
                      ? 'Campo obrigatório'
                      : null,
                ),
                const SizedBox(height: 16),
                CustomFormField(
                  label: 'Email',
                  hintText: 'Digite seu e-mail',
                  controller: _emailController,
                  validator: (value) => (value == null || value.isEmpty)
                      ? 'Campo obrigatório'
                      : null,
                ),
                const SizedBox(height: 16),
                CustomFormField(
                  label: 'Senha',
                  hintText: 'Digite sua senha',
                  type: FormFieldType.password,
                  controller: _senhaController,
                  validator: (value) => (value == null || value.isEmpty)
                      ? 'Campo obrigatório'
                      : null,
                ),
                const SizedBox(height: 16),
                CustomFormField(
                  label: 'Confirmação de senha',
                  hintText: 'Confirme sua senha',
                  type: FormFieldType.password,
                  controller: _confirmSenhaController,
                  validator: (value) => (value == null || value.isEmpty)
                      ? 'Campo obrigatório'
                      : null,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Cargo',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8.0),
                    border: Border.all(color: Colors.grey.shade400),
                    color: Colors.white,
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      value: _selectedCargo,
                      hint: Text(
                        'Selecione seu cargo',
                        style: TextStyle(color: Colors.grey.shade400),
                      ),
                      items: _cargos.map((String cargo) {
                        return DropdownMenuItem<String>(
                          value: cargo,
                          child: Text(
                            cargo[0].toUpperCase() + cargo.substring(1),
                          ),
                        );
                      }).toList(),
                      onChanged: (newValue) {
                        setState(() {
                          _selectedCargo = newValue;
                        });
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                PrimaryButton(
                  text: _isLoading ? 'CADASTRANDO...' : 'Cadastrar',
                  onPressed: _isLoading ? null : _handleRegister,
                ),
                const SizedBox(height: 8),
                SecondaryButton(
                  text: 'Cancelar',
                  onPressed: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LoginScreen(),
                      ),
                      (route) => false,
                    );
                  },
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
