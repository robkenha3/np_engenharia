// [model/user_model.dart]

class UserModel {
  final String uid;
  final String email;
  final String nome; // <-- CAMPO ADICIONADO
  final String cargo;

  UserModel({
    required this.uid,
    required this.email,
    required this.nome, // <-- CAMPO ADICIONADO
    required this.cargo,
  });

  factory UserModel.fromMap(String uid, Map<String, dynamic> data) {
    return UserModel(
      uid: uid,
      email: data['email'] ?? '',
      nome: data['nome'] ?? '', // <-- CAMPO ADICIONADO
      cargo: data['cargo'] ?? 'engenheiro',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'nome': nome, // <-- CAMPO ADICIONADO
      'cargo': cargo,
    };
  }
}
