import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import '../services/clima_service.dart';
import '../services/database_service.dart';
import '../models/planta_model.dart';
import 'perfil_planta_screen.dart';

class ViveiroScreen extends StatefulWidget {
  const ViveiroScreen({super.key});

  @override
  State<ViveiroScreen> createState() => _ViveiroScreenState();
}

class _ViveiroScreenState extends State<ViveiroScreen> {
  final ClimaService _climaService = ClimaService();
  final DatabaseService _dbService = DatabaseService();
  DadosClima? _dadosClima;
  final Set<String> _selecionadas = {};

  static const Color _verdeHeader = Color(0xFF2D5A27);
  static const Color _fundoSalvia = Color(0xFFEBF2EA);
  static const Color _verdeDestaque = Color(0xFF109C4B);
  static const Color _vermelhoAlerta = Color(0xFFD94E34);

  @override
  void initState() {
    super.initState();
    _carregarClima();
  }

  Future<void> _carregarClima() async {
    try {
      final clima = await _climaService.obterClimaLocal();
      if (mounted) setState(() => _dadosClima = clima);
    } catch (_) {}
  }

  // Modal estilizado para cadastrar nova planta no Meu Viveiro
  void _abrirModalCadastroPlanta() {
    final nomeCtrl = TextEditingController();
    final cientificoCtrl = TextEditingController();
    String origemSelecionada = 'Nativa da Caatinga';
    String faseSelecionada = 'Muda';
    int cicloDias = 2;
    File? fotoEscolhida;
    bool salvando = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            Future<void> selecionarFoto(ImageSource source) async {
              final picker = ImagePicker();
              final XFile? img = await picker.pickImage(source: source, imageQuality: 75);
              if (img != null) {
                setModalState(() => fotoEscolhida = File(img.path));
              }
            }

            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'CADASTRAR NOVA PLANTA',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: _verdeHeader,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Seletor de Foto da Planta
                    GestureDetector(
                      onTap: () => selecionarFoto(ImageSource.camera),
                      child: Container(
                        height: 140,
                        decoration: BoxDecoration(
                          color: _fundoSalvia,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: _verdeHeader.withOpacity(0.3), width: 1.5),
                          image: fotoEscolhida != null
                              ? DecorationImage(image: FileImage(fotoEscolhida!), fit: BoxFit.cover)
                              : null,
                        ),
                        child: fotoEscolhida == null
                            ? Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.add_a_photo, size: 36, color: _verdeHeader),
                                  const SizedBox(height: 6),
                                  const Text(
                                    'Toque para fotografar a muda',
                                    style: TextStyle(fontWeight: FontWeight.w600, color: _verdeHeader),
                                  ),
                                  TextButton.icon(
                                    onPressed: () => selecionarFoto(ImageSource.gallery),
                                    icon: const Icon(Icons.photo_library, size: 16),
                                    label: const Text('Ou escolher da galeria'),
                                  ),
                                ],
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(height: 14),

                    TextField(
                      controller: nomeCtrl,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        labelText: 'Nome Popular (Ex: Umbuzeiro, Catingueira)',
                        filled: true,
                        fillColor: _fundoSalvia.withOpacity(0.5),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(height: 12),

                    TextField(
                      controller: cientificoCtrl,
                      decoration: InputDecoration(
                        labelText: 'Nome Científico (Opcional)',
                        hintText: 'Ex: Spondias tuberosa',
                        filled: true,
                        fillColor: _fundoSalvia.withOpacity(0.5),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: origemSelecionada,
                            decoration: InputDecoration(
                              labelText: 'Origem / Bioma',
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            items: const [
                              DropdownMenuItem(value: 'Nativa da Caatinga', child: Text('Nativa Caatinga')),
                              DropdownMenuItem(value: 'Exótica', child: Text('Exótica')),
                            ],
                            onChanged: (val) => setModalState(() => origemSelecionada = val!),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: faseSelecionada,
                            decoration: InputDecoration(
                              labelText: 'Fase',
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            items: const [
                              DropdownMenuItem(value: 'Muda', child: Text('Muda')),
                              DropdownMenuItem(value: 'Planta Adulta', child: Text('Planta Adulta')),
                            ],
                            onChanged: (val) => setModalState(() => faseSelecionada = val!),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Frequência de Rega:', style: TextStyle(fontWeight: FontWeight.w600)),
                        Text(
                          'A cada $cicloDias ${cicloDias == 1 ? 'dia' : 'dias'}',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: _verdeDestaque),
                        ),
                      ],
                    ),
                    Slider(
                      value: cicloDias.toDouble(),
                      min: 1,
                      max: 7,
                      divisions: 6,
                      activeColor: _verdeDestaque,
                      label: '$cicloDias dias',
                      onChanged: (val) => setModalState(() => cicloDias = val.toInt()),
                    ),
                    const SizedBox(height: 12),

                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _verdeDestaque,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      ),
                      onPressed: salvando
                          ? null
                          : () async {
                              if (nomeCtrl.text.trim().isEmpty) return;
                              setModalState(() => salvando = true);
                              await _dbService.adicionarPlanta(
                                nome: nomeCtrl.text.trim(),
                                nomeCientifico: cientificoCtrl.text.trim().isEmpty
                                    ? 'Espécie catalogada'
                                    : cientificoCtrl.text.trim(),
                                origem: origemSelecionada,
                                fase: faseSelecionada,
                                cicloRegaDias: cicloDias,
                                imagemArquivo: fotoEscolhida,
                              );
                              if (context.mounted) Navigator.pop(context);
                            },
                      child: salvando
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                            )
                          : const Text(
                              'SALVAR NO MEU VIVEIRO',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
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
        elevation: 0,
        title: const Text(
          'MEU VIVEIRO',
          style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.2, fontSize: 20),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, size: 28),
            tooltip: 'Adicionar Planta',
            onPressed: _abrirModalCadastroPlanta,
          ),
        ],
      ),
      body: Column(
        children: [
          // Banner Hidroclimático OpenWeather
          if (_dadosClima != null)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(14, 12, 14, 4),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: _dadosClima!.previsaoChuva ? const Color(0xFFD6EAF8) : const Color(0xFFFEF5E7),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: _dadosClima!.previsaoChuva ? Colors.blue.shade300 : Colors.orange.shade300,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _dadosClima!.previsaoChuva ? Icons.thunderstorm : Icons.wb_sunny,
                    color: _dadosClima!.previsaoChuva ? Colors.blue.shade800 : Colors.orange.shade800,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Quixadá • ${_dadosClima!.temperatura.toStringAsFixed(1)}°C | UR ${_dadosClima!.umidade}%',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                        Text(
                          _dadosClima!.recomendacaoHidrica,
                          style: const TextStyle(fontSize: 12),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

          // Grade de 2 Colunas inspirada no protótipo
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _dbService.listarPlantasViveiro(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: _verdeHeader));
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.spa_outlined, size: 72, color: _verdeHeader.withOpacity(0.4)),
                          const SizedBox(height: 12),
                          const Text(
                            'Seu viveiro ainda está vazio',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _verdeHeader),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Cadastre suas mudas nativas ou escaneie uma folha para começar.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.black54),
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _verdeDestaque,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                            ),
                            icon: const Icon(Icons.add),
                            label: const Text('CADASTRAR PRIMEIRA PLANTA'),
                            onPressed: _abrirModalCadastroPlanta,
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final docs = snapshot.data!.docs;
                return GridView.builder(
                  padding: const EdgeInsets.all(14),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.82,
                  ),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final planta = PlantaModel.fromFirestore(docs[index]);
                    final isSelected = _selecionadas.contains(planta.id);
                    final alertaRega = planta.precisaRega;

                    return GestureDetector(
                      onLongPress: () {
                        setState(() {
                          isSelected ? _selecionadas.remove(planta.id) : _selecionadas.add(planta.id);
                        });
                      },
                      onTap: () {
                        if (_selecionadas.isNotEmpty) {
                          setState(() {
                            isSelected ? _selecionadas.remove(planta.id) : _selecionadas.add(planta.id);
                          });
                        } else {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PerfilPlantaScreen(planta: planta),
                            ),
                          );
                        }
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: isSelected
                              ? Border.all(color: _verdeDestaque, width: 3)
                              : Border.all(color: Colors.black12, width: 0.5),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.06),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Foto superior com faixa de alerta "REGA NECESSÁRIA!" se atrasada
                            Expanded(
                              flex: 6,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  ClipRRect(
                                    borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                                    child: Image.network(
                                      planta.fotoUrl.isNotEmpty
                                          ? planta.fotoUrl
                                          : 'https://images.unsplash.com/photo-1459411552884-841db9b3cc2a?auto=format&fit=crop&w=600&q=80',
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Container(
                                        color: _fundoSalvia,
                                        child: const Icon(Icons.eco, size: 48, color: _verdeHeader),
                                      ),
                                    ),
                                  ),
                                  if (alertaRega)
                                    Positioned(
                                      bottom: 0,
                                      left: 0,
                                      right: 0,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 6),
                                        color: Colors.black.withOpacity(0.72),
                                        child: const Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Icon(Icons.notifications_active, color: _vermelhoAlerta, size: 14),
                                            SizedBox(width: 4),
                                            Flexible(
                                              child: Text(
                                                'REGA NECESSÁRIA!',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  if (isSelected)
                                    Positioned(
                                      top: 8,
                                      right: 8,
                                      child: CircleAvatar(
                                        radius: 14,
                                        backgroundColor: _verdeDestaque,
                                        child: const Icon(Icons.check, color: Colors.white, size: 16),
                                      ),
                                    ),
                                ],
                              ),
                            ),

                            // Nome da Planta + Indicador de Gota
                            Expanded(
                              flex: 3,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      planta.nome.toUpperCase(),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 13.5,
                                        color: Color(0xFF1F2937),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 5),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.water_drop,
                                          size: 16,
                                          color: alertaRega ? _vermelhoAlerta : _verdeDestaque,
                                        ),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            alertaRega ? 'REGA PENDENTE' : 'BEM-REGADA',
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w700,
                                              color: alertaRega ? _vermelhoAlerta : _verdeHeader,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // Botão inferior "REGAR SELECIONADAS" (aparece ao segurar/selecionar cards, como no protótipo)
          if (_selecionadas.isNotEmpty)
            Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
              color: Colors.white,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _verdeHeader,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                icon: const Icon(Icons.water_drop),
                label: Text(
                  'REGAR SELECIONADAS (${_selecionadas.length})',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                onPressed: () async {
                  await _dbService.regarSelecionadas(_selecionadas.toList());
                  setState(() => _selecionadas.clear());
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Rega registrada para as plantas selecionadas!')),
                    );
                  }
                },
              ),
            ),
        ],
      ),
    );
  }
}