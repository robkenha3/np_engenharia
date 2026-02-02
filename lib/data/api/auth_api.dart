import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../model/user_model.dart';

class AuthApi {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Criação de perfil
  Future<UserModel> registerAndCreateProfile({
    required String nome,
    required String email,
    required String password,
    required String cargo,
  }) async {
    final userCredential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final uid = userCredential.user!.uid;

    final userModel = UserModel(
      uid: uid,
      nome: nome,
      email: email,
      cargo: cargo,
    );

    await _db.collection('usuarios').doc(uid).set(userModel.toMap());

    return userModel;
  }

  // Login
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    final userCredential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return _fetchUserProfile(userCredential.user!.uid);
  }

  // Logout
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // --- FUNÇÕES DE EDIÇÃO ---

  // 1. Atualizar Nome (Apenas Firestore)
  Future<void> updateUserName(String uid, String newName) async {
    await _db.collection('usuarios').doc(uid).update({'nome': newName});
  }

  // 2. Atualizar Senha (Auth)
  Future<void> updatePassword(String newPassword) async {
    User? user = _auth.currentUser;
    if (user != null) {
      await user.updatePassword(newPassword);
    } else {
      throw Exception("Usuário não autenticado.");
    }
  }
  // -------------------------

  // Ler perfil
  Future<UserModel> _fetchUserProfile(String uid) async {
    final docSnapshot = await _db.collection('usuarios').doc(uid).get();
    if (docSnapshot.exists) {
      return UserModel.fromMap(uid, docSnapshot.data()!);
    } else {
      throw Exception('Usuário não encontrado no banco de dados.');
    }
  }
}
