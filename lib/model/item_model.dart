// [model/item_model.dart]

import 'package:cloud_firestore/cloud_firestore.dart';
import 'foto_model.dart';

// Este enum (que já existe) é o status da INSPEÇÃO (Engenheiro)
enum ItemStatus { sim, nao, pendente, naoSeAplica }

// ---- NOVO ENUM ----
// Este é o novo status da VALIDAÇÃO (Gerente)
enum ValidationStatus {
  naoAplicavel, // O item não foi enviado (ex: status 'Pendente', 'Nao', 'N/A')
  pendente,      // O engenheiro marcou "Sim", aguardando gerente
  aprovado,      // O gerente aprovou
  rejeitado,     // O gerente rejeitou
}
// ---- FIM DO NOVO ENUM ----

class Item {
  final String id;
  final String nome;
  final ItemStatus status; // Status da Inspeção (Engenheiro)
  final String? observacao;
  final bool midiaObrigatoria;
  List<Foto>? foto;

  // ---- NOVOS CAMPOS DE VALIDAÇÃO ----
  final ValidationStatus validationStatus;
  final String? validationFeedback; // Comentário do gerente
  final String? managerName;        // Nome do gerente que validou
  final DateTime? validationDate;   // Data da validação
  // ---- FIM DOS NOVOS CAMPOS ----

  Item({
    this.id = "",
    required this.nome,
    this.status = ItemStatus.pendente,
    this.observacao,
    this.midiaObrigatoria = false, // Corrigido de volta (do seu arquivo original)
    this.foto,
    
    // Valores padrão para os novos campos
    this.validationStatus = ValidationStatus.naoAplicavel,
    this.validationFeedback,
    this.managerName,
    this.validationDate,
  });

  factory Item.toObject(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return Item(
      id: doc.id,
      nome: data["nome"] ?? "",
      status: ItemStatus.values.firstWhere(
        (e) => e.name == data["status"],
        orElse: () => ItemStatus.pendente,
      ),
      observacao: data["observacao"],
      midiaObrigatoria: data["midiaObrigatoria"] ?? false,

      // ---- LENDO OS NOVOS CAMPOS DO FIREBASE ----
      validationStatus: ValidationStatus.values.firstWhere(
        (e) => e.name == data["validationStatus"],
        orElse: () => ValidationStatus.naoAplicavel,
      ),
      validationFeedback: data["validationFeedback"],
      managerName: data["managerName"],
      validationDate: (data["validationDate"] as Timestamp?)?.toDate(),
      // ---- FIM DA LEITURA ----
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "nome": nome,
      "status": status.name,
      "observacao": observacao,
      "midiaObrigatoria": midiaObrigatoria,

      // ---- SALVANDO OS NOVOS CAMPOS NO FIREBASE ----
      "validationStatus": validationStatus.name,
      "validationFeedback": validationFeedback,
      "managerName": managerName,
      "validationDate": validationDate != null 
          ? Timestamp.fromDate(validationDate!) 
          : null,
      // ---- FIM DO SALVAMENTO ----
    };
  }
}