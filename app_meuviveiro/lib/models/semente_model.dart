import 'package:cloud_firestore/cloud_firestore.dart';

class SementeModel {
  final String id;
  final String especie;
  final String origem;
  final DateTime dataColeta;
  final int quantidade;
  final String protocoloGerminacao;

  SementeModel({
    required this.id,
    required this.especie,
    required this.origem,
    required this.dataColeta,
    required this.quantidade,
    required this.protocoloGerminacao,
  });

  factory SementeModel.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return SementeModel(
      id: doc.id,
      especie: data['especie'] ?? '',
      origem: data['origem'] ?? '',
      dataColeta: (data['dataColeta'] as Timestamp).toDate(),
      quantidade: data['quantidade'] ?? 0,
      protocoloGerminacao: data['protocoloGerminacao'] ?? '',
    );
  }
}