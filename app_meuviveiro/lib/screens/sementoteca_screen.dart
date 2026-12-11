import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/database_service.dart';
import '../models/semente_model.dart';

class SementotecaScreen extends StatefulWidget {
  const SementotecaScreen({super.key});

  @override
  State<SementotecaScreen> createState() => _SementotecaScreenState();
}

class _SementotecaScreenState extends State<SementotecaScreen> {
  final DatabaseService _dbService = DatabaseService();

  static const Color _verdeHeader = Color(0xFF2D5A27);
  static const Color _fundoSalvia = Color(0xFFEBF2EA);
  static const Color _verdeDestaque = Color(0xFF109C4B);

  void _abrirDialogCadastro() {
    final especieCtrl = TextEditingController();
    final origemCtrl = TextEditingController();
    final qtdCtrl = TextEditingController();
    final protocoloCtrl = TextEditingController(text: 'Quebra de dormência / Escarificação');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'NOVO LOTE DE SEMENTES',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: _verdeHeader),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: especieCtrl,
              decoration: InputDecoration(
                labelText: 'Espécie (Ex: Aroeira-do-sertão)',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: origemCtrl,
              decoration: InputDecoration(
                labelText: 'Local de Coleta (Ex: Serra do Estevão - Quixadá)',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: qtdCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Quantidade de Sementes',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: protocoloCtrl,
              decoration: InputDecoration(
                labelText: 'Protocolo de Germinação',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _verdeDestaque,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              ),
              onPressed: () {
                if (especieCtrl.text.trim().isEmpty) return;
                _dbService.adicionarLoteSemente(
                  especie: especieCtrl.text.trim(),
                  origem: origemCtrl.text.trim().isEmpty ? 'Caatinga - CE' : origemCtrl.text.trim(),
                  quantidade: int.tryParse(qtdCtrl.text) ?? 10,
                  protocoloGerminacao: protocoloCtrl.text.trim(),
                );
                Navigator.pop(context);
              },
              child: const Text('SALVAR LOTE', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _fundoSalvia,
      appBar: AppBar(
        backgroundColor: _verdeHeader,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text(
          'SEMENTOTECA',
          style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.2, fontSize: 20),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, size: 28),
            onPressed: _abrirDialogCadastro,
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _dbService.listarSementes(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: _verdeHeader));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.grain, size: 64, color: _verdeHeader.withOpacity(0.4)),
                  const SizedBox(height: 10),
                  const Text(
                    'Nenhum lote na Sementoteca',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: _verdeHeader),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _verdeDestaque,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    ),
                    icon: const Icon(Icons.add),
                    label: const Text('CADASTRAR LOTE'),
                    onPressed: _abrirDialogCadastro,
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(14),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              final semente = SementeModel.fromFirestore(snapshot.data!.docs[index]);
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 6, offset: const Offset(0, 2)),
                  ],
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: _fundoSalvia,
                      child: const Icon(Icons.grain, color: Color(0xFF795548)),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            semente.especie.toUpperCase(),
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${semente.quantidade} sementes • ${semente.origem}',
                            style: const TextStyle(fontSize: 12.5, color: Colors.black54),
                          ),
                          Text(
                            semente.protocoloGerminacao,
                            style: const TextStyle(fontSize: 12, color: _verdeHeader, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _verdeDestaque,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                      onPressed: () {
                        _dbService.converterLoteEmMuda(semente.id, {
                          'especie': semente.especie,
                          'origem': semente.origem,
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('${semente.especie} germinou e foi movida para o Meu Viveiro!')),
                        );
                      },
                      child: const Text('GERMINOU', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}