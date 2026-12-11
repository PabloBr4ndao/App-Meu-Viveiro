import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  String get _uid => FirebaseAuth.instance.currentUser!.uid;

  // Imagem botânica padrão caso o usuário cadastre sem tirar foto na hora
  static const String _fotoPadrao =
      'https://images.unsplash.com/photo-1459411552884-841db9b3cc2a?auto=format&fit=crop&w=600&q=80';

  // --- MEU VIVEIRO (RF01) ---
  Stream<QuerySnapshot> listarPlantasViveiro() {
    return _db.collection('users').doc(_uid).collection('viveiro').snapshots();
  }

  Future<void> adicionarPlanta({
    required String nome,
    required String nomeCientifico,
    required String origem,
    required String fase,
    required int cicloRegaDias,
    File? imagemArquivo,
  }) async {
    String urlFinal = _fotoPadrao;

    // Faz upload para o Firebase Storage se uma foto foi capturada/escolhida
    if (imagemArquivo != null) {
      try {
        final nomeArquivo = '${DateTime.now().millisecondsSinceEpoch}.jpg';
        final ref = _storage.ref().child('plantas/$_uid/$nomeArquivo');
        await ref.putFile(imagemArquivo);
        urlFinal = await ref.getDownloadURL();
      } catch (_) {
        urlFinal = _fotoPadrao;
      }
    }

    final docRef = await _db.collection('users').doc(_uid).collection('viveiro').add({
      'nome': nome,
      'nomeCientifico': nomeCientifico,
      'origem': origem,
      'fase': fase,
      'cicloRegaDias': cicloRegaDias,
      'ultimaRega': Timestamp.now(),
      'fotoUrl': urlFinal,
    });

    await registrarEventoTimeline(
      plantaId: docRef.id,
      tipo: 'Plantio ($fase)',
      observacao: 'Cadastrada no Meu Viveiro ($origem).',
    );
  }

  // Regar múltiplas plantas selecionadas na tela inicial
  Future<void> regarSelecionadas(List<String> plantaIds) async {
    for (final id in plantaIds) {
      await registrarEventoTimeline(
        plantaId: id,
        tipo: 'Rega',
        observacao: 'Rega em lote realizada no Meu Viveiro.',
      );
    }
  }

  // --- TIMELINE FENOLÓGICA (RF02) ---
  Stream<QuerySnapshot> listarTimeline(String plantaId) {
    return _db
        .collection('users')
        .doc(_uid)
        .collection('viveiro')
        .doc(plantaId)
        .collection('timeline')
        .orderBy('data', descending: true)
        .snapshots();
  }

  Future<void> registrarEventoTimeline({
    required String plantaId,
    required String tipo,
    required String observacao,
  }) async {
    final plantaRef = _db.collection('users').doc(_uid).collection('viveiro').doc(plantaId);

    await plantaRef.collection('timeline').add({
      'tipo': tipo,
      'data': Timestamp.now(),
      'observacao': observacao,
    });

    if (tipo == 'Rega') {
      await plantaRef.update({'ultimaRega': Timestamp.now()});
    }
  }

  // --- SEMENTOTECA (RF06) ---
  Stream<QuerySnapshot> listarSementes() {
    return _db.collection('users').doc(_uid).collection('sementoteca').snapshots();
  }

  Future<void> adicionarLoteSemente({
    required String especie,
    required String origem,
    required int quantidade,
    required String protocoloGerminacao,
  }) async {
    await _db.collection('users').doc(_uid).collection('sementoteca').add({
      'especie': especie,
      'origem': origem,
      'dataColeta': Timestamp.now(),
      'quantidade': quantidade,
      'protocoloGerminacao': protocoloGerminacao,
    });
  }

  Future<void> converterLoteEmMuda(String loteId, Map<String, dynamic> dadosLote) async {
    await adicionarPlanta(
      nome: dadosLote['especie'],
      nomeCientifico: dadosLote['especie'],
      origem: dadosLote['origem'],
      fase: 'Muda',
      cicloRegaDias: 2,
    );
    await _db.collection('users').doc(_uid).collection('sementoteca').doc(loteId).delete();
  }
}