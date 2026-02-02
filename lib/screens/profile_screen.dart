import 'package:flutter/material.dart';
import 'package:np_engenharia/components/custom_app_bar.dart';
import 'package:np_engenharia/components/custom_bottom_nav_bar.dart';
import 'package:np_engenharia/data/api/auth_api.dart';
import 'package:np_engenharia/model/user_model.dart';
import 'package:np_engenharia/screens/login_screen.dart';

class ProfileScreen extends StatefulWidget {
  final UserModel user;

  const ProfileScreen({Key? key, required this.user}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final int _bottomNavIndex = 1;
  final AuthApi _authApi = AuthApi();

  late UserModel _currentUser;

  @override
  void initState() {
    super.initState();
    _currentUser = widget.user;
  }

  // --- 1. Lógica de Editar APENAS O NOME ---
  void _showEditProfileDialog() {
    final TextEditingController nameController = TextEditingController(
      text: _currentUser.nome,
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Editar Perfil"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: "Nome Completo",
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancelar"),
            ),
            TextButton(
              onPressed: () async {
                final newName = nameController.text.trim();

                if (newName.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("O nome não pode ser vazio.")),
                  );
                  return;
                }

                try {
                  // Atualiza Nome se mudou
                  if (newName != _currentUser.nome) {
                    await _authApi.updateUserName(_currentUser.uid, newName);

                    // Atualiza na Tela Local
                    setState(() {
                      _currentUser = UserModel(
                        uid: _currentUser.uid,
                        email: _currentUser.email,
                        nome: newName,
                        cargo: _currentUser.cargo,
                      );
                    });

                    if (mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Nome atualizado com sucesso!"),
                        ),
                      );
                    }
                  } else {
                    Navigator.pop(context); // Nenhuma mudança feita
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Erro ao atualizar: $e")),
                    );
                  }
                }
              },
              child: const Text(
                "Salvar",
                style: TextStyle(color: Color(0xFFC02827)),
              ),
            ),
          ],
        );
      },
    );
  }

  // --- 2. Lógica de Mudar Senha ---
  void _showChangePasswordDialog() {
    final TextEditingController passwordController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Mudar Senha"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Digite sua nova senha (mínimo 6 caracteres)."),
              const SizedBox(height: 10),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: "Nova Senha",
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancelar"),
            ),
            TextButton(
              onPressed: () async {
                if (passwordController.text.length >= 6) {
                  try {
                    await _authApi.updatePassword(passwordController.text);
                    if (mounted) Navigator.pop(context);

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Senha alterada com sucesso!"),
                      ),
                    );
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("Erro: $e. Tente fazer login novamente."),
                      ),
                    );
                  }
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        "A senha deve ter pelo menos 6 caracteres.",
                      ),
                    ),
                  );
                }
              },
              child: const Text(
                "Salvar",
                style: TextStyle(color: Color(0xFFC02827)),
              ),
            ),
          ],
        );
      },
    );
  }

  // --- 3. Logout ---
  Future<void> _handleLogout() async {
    try {
      await _authApi.signOut();
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao sair: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Sair"),
          content: const Text("Tem a certeza que deseja sair da conta?"),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                "Cancelar",
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _handleLogout();
              },
              child: const Text(
                "Sair",
                style: TextStyle(
                  color: Color(0xFFC02827),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext c) {
    final BuildContext context = this.context;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CustomAppBar(title: ''),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Cabeçalho
              Row(
                children: [
                  const CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.black,
                    child: Icon(Icons.person, color: Colors.white, size: 40),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _currentUser.nome,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _currentUser.cargo,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey.shade500,
                            fontWeight: FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),

              // Configurações
              const Text(
                'Configurações',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 16),
              _buildMenuItem(
                icon: Icons.person_outline,
                text: 'Editar Perfil',
                onTap: _showEditProfileDialog,
              ),
              _buildMenuItem(
                icon: Icons.lock_outline,
                text: 'Mudar Senha',
                onTap: _showChangePasswordDialog,
              ),
              _buildMenuItem(
                icon: Icons.exit_to_app,
                text: 'Sair',
                onTap: _confirmLogout,
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _bottomNavIndex,
        onTap: (index) {
          if (index == 0) {
            Navigator.pop(context);
          }
        },
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String text,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12.0),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFFC02827)),
            const SizedBox(width: 16),
            Text(text, style: const TextStyle(color: Colors.black)),
          ],
        ),
      ),
    );
  }
}
