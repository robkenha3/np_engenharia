import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';
import 'package:file_picker/file_picker.dart';

import '../connection/firestore_connections.dart';
import '../../model/foto_model.dart';

final CollectionReference _obrasRef = db;

// O certo é colocar essas infos no .env, mas vou deixar assim
const String CLOUD_NAME = 'dlghgnwox';
const String UPLOAD_PRESET = 'np-engenharia';
const String CLOUDINARY_URL =
    'https://api.cloudinary.com/v1_1/$CLOUD_NAME/image/upload';

Future<String> uploadCapaObraHybrid(String obraId, PlatformFile file) async {
  String fileName = file.name;

  FormData formData = FormData.fromMap({
    'file': MultipartFile.fromBytes(file.bytes!.toList(), filename: fileName),
    'upload_preset': UPLOAD_PRESET,
    'public_id': 'obras/$obraId/capa',
  });

  try {
    final response = await Dio().post(CLOUDINARY_URL, data: formData);

    if (response.statusCode == 200 || response.statusCode == 201) {
      final imageUrl = response.data['secure_url'] as String;
      return imageUrl;
    } else {
      throw Exception('Falha no upload do Cloudinary: ${response.data}');
    }
  } on DioException catch (e) {
    final errorMessage = e.response?.data.toString() ?? e.message;
    print("Erro Cloudinary: $errorMessage");
    throw Exception("Erro ao enviar a foto de capa. Detalhes: $errorMessage");
  }
}

Future<Foto> createFoto({
  required String idObra,
  required String idChecklist,
  required String idSecao,
  required String idItem,
  required String url,
  required String nomeArquivo,
}) async {
  try {
    final CollectionReference fotoRef = _obrasRef
        .doc(idObra)
        .collection("checklists")
        .doc(idChecklist)
        .collection("secoes")
        .doc(idSecao)
        .collection("itens")
        .doc(idItem)
        .collection("fotos");

    final DocumentReference docRef = await fotoRef.add({
      'url': url,
      'nomeArquivo': nomeArquivo,
      'timestamp': FieldValue.serverTimestamp(),
    });

    return Foto(id: docRef.id, url: url);
  } catch (e) {
    print("Erro ao salvar a URL da foto no Firestore. Detalhes: $e");
    rethrow;
  }
}

// Leitura de fotos Firestore
Future<List<Foto>> readAllFotos(
  String idObra,
  String idChecklist,
  String idSecao,
  String idItem,
) async {
  try {
    final CollectionReference fotoRef = _obrasRef
        .doc(idObra)
        .collection("checklists")
        .doc(idChecklist)
        .collection("secoes")
        .doc(idSecao)
        .collection("itens")
        .doc(idItem)
        .collection("fotos");

    final QuerySnapshot fotoSnapshot = await fotoRef.get();

    List<Foto> fotos = fotoSnapshot.docs.map((doc) {
      return Foto.toObject(doc);
    }).toList();
    return fotos;
  } catch (e) {
    print("Erro ao ler as fotos. $e");
    rethrow;
  }
}

// Upar na Web e Mobile
Future<String> uploadFotoItem({
  required String idObra,
  required String idChecklist,
  required String idSecao,
  required String idItem,
  required PlatformFile file,
}) async {
  final fileId = const Uuid().v4();
  final publicIdPath = 'obras/$idObra/itens/$idItem/$fileId';
  final fileName = file.name;

  FormData formData = FormData.fromMap({
    'file': MultipartFile.fromBytes(file.bytes!.toList(), filename: fileName),
    'upload_preset': UPLOAD_PRESET,
    'public_id': publicIdPath,
    'tags': ['item_foto', 'obra_$idObra', 'item_$idItem'],
  });

  try {
    final response = await Dio().post(CLOUDINARY_URL, data: formData);

    if (response.statusCode == 200 || response.statusCode == 201) {
      final imageUrl = response.data['secure_url'] as String;
      return imageUrl;
    } else {
      throw Exception('Falha no upload do Cloudinary: ${response.data}');
    }
  } on DioException catch (e) {
    print("Erro no upload da foto de Item para o Cloudinary: $e");
    throw Exception("Erro ao enviar a foto de Item.");
  }
}

Future<bool> deleteFotoFromFirestore({
  required String idObra,
  required String idChecklist,
  required String idSecao,
  required String idItem,
  required String idFoto,
}) async {
  try {
    await _obrasRef
        .doc(idObra)
        .collection('checklists')
        .doc(idChecklist)
        .collection('secoes')
        .doc(idSecao)
        .collection('itens')
        .doc(idItem)
        .collection('fotos')
        .doc(idFoto)
        .delete();

    print('Foto ID $idFoto deletada com sucesso do Firestore.');
    return true;
  } catch (e) {
    print('Erro ao deletar foto do Firestore. Detalhes: $e');
    throw e;
  }
}
