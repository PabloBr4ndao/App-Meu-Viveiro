import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/scanner_service.dart';
import '../services/database_service.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  File? _imagemSelecionada;
  bool _isLoading = false;
  bool _salvandoNoViveiro = false;
  ResultadoScanner? _resultado;
  final ScannerService _scannerService = ScannerService();
  final DatabaseService _dbService = DatabaseService();

  static const Color _verdeHeader = Color(0xFF2D5A27);
  static const Color _verdeClaro = Color(0xFFD5E6D3);

  Future<void> _capturarImagem(ImageSource source) async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: source, imageQuality: 80);

    if (image != null) {
      setState(() {
        _imagemSelecionada = File(image.path);
        _isLoading = true;
        _resultado = null;
      });

      try {
        final res = await _scannerService.identificarPlanta(_imagemSelecionada!);
        if (mounted) setState(() => _resultado = res);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Não foi possível identificar: $e')),
          );
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _salvarPlantaEscaneada() async {
    if (_resultado == null) return;
    setState(() => _salvandoNoViveiro = true);
    await _dbService.adicionarPlanta(
      nome: _resultado!.nomePopular,
      nomeCientifico: _resultado!.nomeCientifico,
      origem: _resultado!.nativaCaatinga ? 'Nativa da Caatinga' : 'Exótica',
      fase: 'Muda',
      cicloRegaDias: _resultado!.nativaCaatinga ? 3 : 1,
      imagemArquivo: _imagemSelecionada,
    );
    if (mounted) {
      setState(() => _salvandoNoViveiro = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${_resultado!.nomePopular} adicionada ao Meu Viveiro!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1B241A),
      body: SafeArea(
        child: Stack(
          children: [
            // Fundo com a imagem capturada ou pré-visualização escura
            Positioned.fill(
              child: _imagemSelecionada != null
                  ? Image.file(_imagemSelecionada!, fit: BoxFit.cover)
                  : Container(
                      decoration: const BoxDecoration(
                        gradient: RadialGradient(
                          colors: [Color(0xFF2E3F2C), Color(0xFF141C13)],
                          radius: 0.9,
                        ),
                      ),
                    ),
            ),

            // Barra superior com botão de Galeria
            Positioned(
              top: 12,
              left: 16,
              right: 16,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.black45,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'SCANNER BOTÂNICO IA',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.photo_library_outlined, color: Colors.white, size: 28),
                    tooltip: 'Escolher da Galeria',
                    onPressed: _isLoading ? null : () => _capturarImagem(ImageSource.gallery),
                  ),
                ],
              ),
            ),

            // Mira de Enquadramento Centralizada (igual ao protótipo)
            if (_resultado == null)
              Center(
                child: Container(
                  width: 260,
                  height: 260,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: _verdeClaro.withOpacity(0.85), width: 3),
                    color: Colors.black.withOpacity(0.15),
                  ),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.all(20),
                  child: _isLoading
                      ? const Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(color: _verdeClaro),
                            SizedBox(height: 14),
                            Text(
                              'ANALISANDO ESPÉCIE...',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                            ),
                          ],
                        )
                      : const Text(
                          'ENQUADRE A FOLHA\nOU MUDA AQUI',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                            shadows: [Shadow(color: Colors.black87, blurRadius: 8)],
                          ),
                        ),
                ),
              ),

            // Card de Resultado Pl@ntNet + Botão Salvar no Viveiro
            if (_resultado != null)
              Align(
                alignment: Alignment.center,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 16)],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Icon(
                            _resultado!.nativaCaatinga ? Icons.verified : Icons.info_outline,
                            color: _resultado!.nativaCaatinga ? const Color(0xFF109C4B) : Colors.orange,
                            size: 28,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _resultado!.nomePopular.toUpperCase(),
                                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                                ),
                                Text(
                                  _resultado!.nomeCientifico,
                                  style: const TextStyle(fontStyle: FontStyle.italic, color: Colors.black54),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: _verdeClaro,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${_resultado!.probabilidade.toStringAsFixed(0)}%',
                              style: const TextStyle(fontWeight: FontWeight.bold, color: _verdeHeader),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _resultado!.nativaCaatinga
                              ? const Color(0xFFEBF2EA)
                              : const Color(0xFFFEF5E7),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _resultado!.alertaConservacao,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: _resultado!.nativaCaatinga ? _verdeHeader : Colors.brown.shade800,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF109C4B),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        ),
                        icon: const Icon(Icons.add_circle),
                        label: Text(
                          _salvandoNoViveiro ? 'SALVANDO...' : 'ADICIONAR AO MEU VIVEIRO',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        onPressed: _salvandoNoViveiro ? null : _salvarPlantaEscaneada,
                      ),
                      TextButton(
                        onPressed: () => setState(() {
                          _resultado = null;
                          _imagemSelecionada = null;
                        }),
                        child: const Text('Escanear outra planta', style: TextStyle(color: Colors.black54)),
                      ),
                    ],
                  ),
                ),
              ),

            // Botão Circular Central Inferior "IDENTIFICAR ESPÉCIE" (igual ao protótipo)
            if (_resultado == null)
              Positioned(
                bottom: 24,
                left: 0,
                right: 0,
                child: Center(
                  child: GestureDetector(
                    onTap: _isLoading ? null : () => _capturarImagem(ImageSource.camera),
                    child: Container(
                      width: 118,
                      height: 118,
                      decoration: BoxDecoration(
                        color: _verdeClaro,
                        shape: BoxShape.circle,
                        border: Border.all(color: _verdeHeader, width: 5),
                        boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 12)],
                      ),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.camera_alt, color: _verdeHeader, size: 34),
                          SizedBox(height: 4),
                          Text(
                            'IDENTIFICAR\nESPÉCIE',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: _verdeHeader,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w900,
                              height: 1.15,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}