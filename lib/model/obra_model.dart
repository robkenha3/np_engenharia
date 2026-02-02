// [model/obra_model.dart]

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:np_engenharia/model/checklist_model.dart'; // <-- 1. IMPORTAR CHECKLIST

// Enums (sem mudança)
enum ObraStatus { ativa, paralisada, concluida }
enum TipoObra { residencial, comercial }


class Obra {
  final String id;
  final String nome;
  final String localizacao;
  final ObraStatus status;
  final String imageUrl;
  
  // Novos campos (Cliente/Tipo)
  final String nomeCliente;
  final String telefoneCliente;
  final TipoObra tipoObra;

  // ---- 2. CAMPO 'checklists' RE-ADICIONADO ----
  // Este campo NÃO é 'final' para que a API (obra_api.dart) possa 
  // definir (set) o valor dele. Este é o "setter" que faltava.
  List<Checklist>? checklists; 
  // ---- FIM DA ADIÇÃO ----

  Obra({
    this.id = "",
    required this.nome,
    required this.localizacao,
    required this.status,
    this.imageUrl = "",
    
    // Novos campos
    this.nomeCliente = "",
    this.telefoneCliente = "",
    this.tipoObra = TipoObra.residencial,
    
    // ---- 3. ADICIONAR AO CONSTRUTOR ----
    this.checklists, 
  });

  factory Obra.toObject(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return Obra(
      id: doc.id,
      nome: data["nome"] ?? "",
      localizacao: data["localizacao"] ?? "",
      status: ObraStatus.values.firstWhere(
        (e) => e.name == data["status"],
        orElse: () => ObraStatus.ativa,
      ),
      imageUrl: data["imageUrl"] ?? "",

      // Lendo os novos campos
      nomeCliente: data["nomeCliente"] ?? "",
      telefoneCliente: data["telefoneCliente"] ?? "",
      tipoObra: TipoObra.values.firstWhere(
        (e) => e.name == data["tipoObra"],
        orElse: () => TipoObra.residencial,
      ),
      
      // 'checklists' não é lido daqui, é uma subcoleção buscada na API.
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "nome": nome,
      "localizacao": localizacao,
      "status": status.name,
      "imageUrl": imageUrl,

      // Salvando os novos campos
      "nomeCliente": nomeCliente,
      "telefoneCliente": telefoneCliente,
      "tipoObra": tipoObra.name,
      
      // 'checklists' não é salvo aqui (é uma subcoleção).
    };
  }
}