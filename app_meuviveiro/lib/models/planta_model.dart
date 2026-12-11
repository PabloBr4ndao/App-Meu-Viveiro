import 'package:cloud_firestore/cloud_firestore.dart';

class PlantaModel {
  final String id;
  final String nome;
  final String nomeCientifico;
  final String origem;
  final String fase;
  final int cicloRegaDias;
  final DateTime ultimaRega;
  final String fotoUrl;

  PlantaModel({
    required this.id,
    required this.nome,
    required this.nomeCientifico,
    required this.origem,
    required this.fase,
    required this.cicloRegaDias,
    required this.ultimaRega,
    this.fotoUrl = '',
  });

  bool get precisaRega {
    final diasSemRega = DateTime.now().difference(ultimaRega).inDays;
    return diasSemRega >= cicloRegaDias;
  }

  String get necessidadeHidricaTexto {
    if (cicloRegaDias <= 1) return 'ALTA';
    if (cicloRegaDias <= 3) return 'MÉDIA';
    return 'BAIXA (RESISTENTE À SECA)';
  }

  factory PlantaModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PlantaModel(
      id: doc.id,
      nome: data['nome'] ?? 'Planta sem nome',
      nomeCientifico: data['nomeCientifico'] ?? '',
      origem: data['origem'] ?? 'Nativa da Caatinga',
      fase: data['fase'] ?? 'Muda',
      cicloRegaDias: data['cicloRegaDias'] ?? 2,
      ultimaRega: data['ultimaRega'] != null
          ? (data['ultimaRega'] as Timestamp).toDate()
          : DateTime.now(),
      fotoUrl: data['fotoUrl'] ?? '',
    );
  }
}