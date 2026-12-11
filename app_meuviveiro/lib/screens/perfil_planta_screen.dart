import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../services/database_service.dart';
import '../models/planta_model.dart';

class PerfilPlantaScreen extends StatefulWidget {
  final PlantaModel planta;
  const PerfilPlantaScreen({super.key, required this.planta});

  @override
  State<PerfilPlantaScreen> createState() => _PerfilPlantaScreenState();
}

class _PerfilPlantaScreenState extends State<PerfilPlantaScreen> {
  final DatabaseService _dbService = DatabaseService();

  static const Color _verdeHeader = Color(0xFF2D5A27);
  static const Color _fundoSalvia = Color(0xFFEBF2EA);
  static const Color _verdeBotao = Color(0xFF109C4B);

  void _registrarAcao(String tipo, String obs) {
    _dbService.registrarEventoTimeline(
      plantaId: widget.planta.id,
      tipo: tipo,
      observacao: obs,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$tipo registrada na timeline!')),
    );
  }

  IconData _iconePorTipo(String tipo) {
    if (tipo.toLowerCase().contains('rega')) return Icons.water_drop;
    if (tipo.toLowerCase().contains('adub')) return Icons.compost;
    if (tipo.toLowerCase().contains('poda')) return Icons.content_cut;
    return Icons.calendar_today;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _fundoSalvia,
      body: Column(
        children: [
          // Cabeçalho Hero com Foto Expandida + Gradiente Escuro + Nome e Nome Científico
          Stack(
            children: [
              SizedBox(
                height: 270,
                width: double.infinity,
                child: Image.network(
                  widget.planta.fotoUrl.isNotEmpty
                      ? widget.planta.fotoUrl
                      : 'https://images.unsplash.com/photo-1459411552884-841db9b3cc2a?auto=format&fit=crop&w=800&q=80',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: _verdeHeader,
                    child: const Icon(Icons.eco, size: 80, color: Colors.white54),
                  ),
                ),
              ),
              Container(
                height: 270,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withOpacity(0.35),
                      Colors.transparent,
                      Colors.black.withOpacity(0.82),
                    ],
                  ),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white, size: 28),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ),
              Positioned(
                bottom: 18,
                left: 20,
                right: 20,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.planta.nome.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.8,
                      ),
                    ),
                    Text(
                      '(${widget.planta.nomeCientifico})',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Bloco SOBRE / BIOMA / NECESSIDADE HÍDRICA
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 14),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'SOBRE',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF1F2937)),
                ),
                const SizedBox(height: 6),
                Text(
                  'BIOMA / ORIGEM: ${widget.planta.origem.toUpperCase()}',
                  style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: Colors.black87),
                ),
                const SizedBox(height: 3),
                Text(
                  'NECESSIDADE HÍDRICA: ${widget.planta.necessidadeHidricaTexto}',
                  style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: _verdeHeader),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Timeline Fenológica Vertical Conectada
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _dbService.listarTimeline(widget.planta.id),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: _verdeHeader));
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('Nenhum evento registrado ainda.'));
                }

                final eventos = snapshot.data!.docs;
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
                  itemCount: eventos.length,
                  itemBuilder: (context, index) {
                    final evento = eventos[index];
                    final DateTime data = (evento['data'] as Timestamp).toDate();
                    final String tipo = evento['tipo'] ?? 'Manejo';
                    final bool isLast = index == eventos.length - 1;

                    return IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Coluna do Ícone Circular + Linha Conectora Vertical
                          Column(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFD5E6D3),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(_iconePorTipo(tipo), color: _verdeHeader, size: 20),
                              ),
                              if (!isLast)
                                Expanded(
                                  child: Container(
                                    width: 2,
                                    color: _verdeHeader.withOpacity(0.5),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(width: 16),

                          // Conteúdo do Evento
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 22, top: 2),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tipo,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF1F2937),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    DateFormat('dd/MM/yyyy • HH:mm').format(data),
                                    style: const TextStyle(fontSize: 13.5, color: Colors.black54),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // Rodapé com Botão Principal "REGISTRAR REGA" e ação secundária de Adubação
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
            decoration: const BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, -2))],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _verdeBotao,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 54),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    elevation: 2,
                  ),
                  onPressed: () => _registrarAcao('Rega', 'Rega manual registrada.'),
                  child: const Text(
                    'REGISTRAR REGA',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: 0.8),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton.icon(
                      icon: const Icon(Icons.compost, size: 18, color: _verdeHeader),
                      label: const Text('Registrar Adubação', style: TextStyle(color: _verdeHeader)),
                      onPressed: () => _registrarAcao('Adubação (NPK / Orgânica)', 'Adubação aplicada.'),
                    ),
                    const Text('•', style: TextStyle(color: Colors.black38)),
                    TextButton.icon(
                      icon: const Icon(Icons.grass, size: 18, color: _verdeHeader),
                      label: const Text('Mulching', style: TextStyle(color: _verdeHeader)),
                      onPressed: () => _registrarAcao('Mulching (Cobertura Morta)', 'Proteção contra evaporação.'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}