// [screens/home_screen.dart]
// (Com os novos filtros Dropdown)

import 'package:flutter/material.dart';
import 'package:np_engenharia/components/custom_app_bar.dart';
import 'package:np_engenharia/components/custom_bottom_nav_bar.dart';
import 'package:np_engenharia/components/obra_card.dart';
import 'package:np_engenharia/components/primary_button.dart';
import 'package:np_engenharia/data/api/obra_api.dart' as ObraApi; 
import 'package:np_engenharia/model/obra_model.dart'; 
import 'package:np_engenharia/model/user_model.dart'; 
import 'package:np_engenharia/screens/profile_screen.dart';
import 'package:np_engenharia/screens/create_obra_screen.dart';

class HomeScreen extends StatefulWidget {
  final UserModel user;
  
  const HomeScreen({Key? key, required this.user}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Future<List<Obra>> _obrasFuture = ObraApi.readAllObras();
  List<Obra> _obrasCarregADAS = []; 

  int _bottomNavIndex = 0;

  // ---- MUDANÇA NO ESTADO DOS FILTROS ----
  // Trocamos os 'int' por tipos que aceitam nulo
  // 'null' agora significa "Todas" ou "Todos"
  ObraStatus? _selectedStatus; 
  TipoObra? _selectedTipo;    
  // ---- FIM DA MUDANÇA NO ESTADO ----

  Future<void> _loadObras() async {
    setState(() {
      _obrasFuture = ObraApi.readAllObras();
    });
  }

  Future<void> _confirmDelete(Obra obra) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir Obra?'),
        content: Text(
            'Deseja realmente excluir a obra "${obra.nome}"? TODOS os checklists, seções e itens associados a ela serão permanentemente excluídos.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      if (!mounted) return;
      try {
        await ObraApi.deleteObras(obra.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text('Obra "${obra.nome}" excluída.'),
                backgroundColor: Colors.green),
          );
        }
        _loadObras(); 
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text('Erro ao excluir obra: $e'),
                backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  // ---- NOVOS HELPERS (PARA TEXTO DOS DROPDOWNS) ----
  // (Copiados da tela obra_screen.dart para consistência)
  String _getStatusText(ObraStatus status) {
    switch (status) {
      case ObraStatus.ativa: return 'Ativa';
      case ObraStatus.paralisada: return 'Paralisada';
      case ObraStatus.concluida: return 'Concluída';
    }
  }
  String _getTipoObraText(TipoObra tipo) {
    switch (tipo) {
      case TipoObra.residencial: return 'Residencial';
      case TipoObra.comercial: return 'Comercial';
    }
  }
  // ---- FIM DOS NOVOS HELPERS ----

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CustomAppBar(title: '', showBackButton: false),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            Text(
              'Bem-vindo ${widget.user.nome.split(' ')[0]},',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const Text(
              'Qual obra deseja ver hoje?',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 20),
            
            // ---- MUDANÇA AQUI: CHAMANDO O NOVO FILTRO ----
            _buildDropdownFilters(), // Substituindo o _buildFilters()
            // ---- FIM DA MUDANÇA ----
            
            const SizedBox(height: 10),

            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadObras,
                child: FutureBuilder<List<Obra>>(
                  future: _obrasFuture,
                  builder: (BuildContext context,
                      AsyncSnapshot<List<Obra>> snapshot) {
                    if (snapshot.hasError) {
                      return Center(
                        child: Text(
                          'Erro ao carregar obras: ${snapshot.error}',
                        ),
                      );
                    }
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasData) {
                      _obrasCarregADAS = snapshot.data!;
                      
                      // ---- MUDANÇA NA LÓGICA DE FILTRO ----
                      
                      // 1. Filtra por STATUS
                      List<Obra> statusFilteredObras;
                      if (_selectedStatus != null) {
                        statusFilteredObras = _obrasCarregADAS
                            .where((o) => o.status == _selectedStatus)
                            .toList();
                      } else {
                        statusFilteredObras = _obrasCarregADAS;
                      }
                      
                      // 2. Filtra por TIPO (Formato)
                      final List<Obra> obrasFiltradas;
                      if (_selectedTipo != null) {
                        obrasFiltradas = statusFilteredObras
                            .where((o) => o.tipoObra == _selectedTipo)
                            .toList();
                      } else {
                        obrasFiltradas = statusFilteredObras;
                      }
                      // ---- FIM DA MUDANÇA NA LÓGICA ----
                      
                      if (obrasFiltradas.isEmpty) {
                        return const Center(
                          child: Text('Nenhuma obra encontrada para estes filtros.'),
                        );
                      }

                      return ListView.builder(
                        itemCount: obrasFiltradas.length,
                        itemBuilder: (context, index) {
                          return ObraCard(
                            obra: obrasFiltradas[index],
                            user: widget.user, 
                            onObraUpdated: _loadObras,
                            onDeletedRequest: () {
                              _confirmDelete(obrasFiltradas[index]);
                            },
                          );
                        },
                      );
                    }
                    return const Center(
                      child: Text('Nenhuma obra encontrada.'),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: PrimaryButton(
              text: 'Adicionar Nova Obra',
              width: 370,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CreateObraScreen(),
                  ),
                ).then((_) {
                  _loadObras();
                });
              },
            ),
          ),
          CustomBottomNavBar(
            currentIndex: _bottomNavIndex, 
            onTap: (index) {
              if (index == 1) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ProfileScreen(user: widget.user),
                  ),
                );
              } else {
                setState(() {
                  _bottomNavIndex = index;
                });
              }
            },
          ),
        ],
      ),
    );
  }

  // ---- WIDGET DE FILTRO TOTALMENTE NOVO ----
  // Constrói os DOIS dropdowns lado a lado
  Widget _buildDropdownFilters() {
    return Row(
      children: [
        // Coluna 1: Filtro de Status
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Status", style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              _buildStatusDropdown(),
            ],
          ),
        ),
        const SizedBox(width: 16), // Espaço entre os dropdowns
        // Coluna 2: Filtro de Formato
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Formato", style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              _buildTipoDropdown(),
            ],
          ),
        ),
      ],
    );
  }

  // Helper para o Dropdown de Status
  Widget _buildStatusDropdown() {
    return Container(
      height: 40, // Altura menor
      padding: const EdgeInsets.symmetric(horizontal: 12.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(color: Colors.grey.shade400),
        color: Colors.white, // Fundo branco
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<ObraStatus?>(
          isExpanded: true,
          value: _selectedStatus,
          hint: const Text("Todas", style: TextStyle(color: Colors.grey)), // Texto para 'null'
          onChanged: (ObraStatus? newValue) {
            setState(() {
              _selectedStatus = newValue;
            });
          },
          items: [
            // Item "Todas"
            const DropdownMenuItem<ObraStatus?>(
              value: null,
              child: Text("Todas"),
            ),
            // Outros items
            ...ObraStatus.values.map((ObraStatus status) {
              return DropdownMenuItem<ObraStatus?>(
                value: status,
                child: Text(_getStatusText(status)),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  // Helper para o Dropdown de Tipo/Formato
  Widget _buildTipoDropdown() {
    return Container(
      height: 40, // Altura menor
      padding: const EdgeInsets.symmetric(horizontal: 12.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(color: Colors.grey.shade400),
        color: Colors.white, // Fundo branco
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<TipoObra?>(
          isExpanded: true,
          value: _selectedTipo,
          hint: const Text("Todos", style: TextStyle(color: Colors.grey)), // Texto para 'null'
          onChanged: (TipoObra? newValue) {
            setState(() {
              _selectedTipo = newValue;
            });
          },
          items: [
            // Item "Todos"
            const DropdownMenuItem<TipoObra?>(
              value: null,
              child: Text("Todos"),
            ),
            // Outros items
            ...TipoObra.values.map((TipoObra tipo) {
              return DropdownMenuItem<TipoObra?>(
                value: tipo,
                child: Text(_getTipoObraText(tipo)),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }
  // ---- FIM DA ATUALIZAÇÃO DO WIDGET DE FILTRO ----
}