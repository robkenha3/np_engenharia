import 'package:cloud_firestore/cloud_firestore.dart';

class Foto {
  final String id;
  final String? url;

  Foto({this.id = "", this.url});

  factory Foto.toObject(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Foto(id: doc.id, url: data['url'] as String?);
  }

  Map<String, dynamic> toMap() {
    return {"url": url};
  }
}
