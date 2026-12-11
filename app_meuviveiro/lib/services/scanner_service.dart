import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class ResultadoScanner {
  final String nomeCientifico;
  final String nomePopular;
  final double probabilidade;
  final bool nativaCaatinga;
  final String alertaConservacao;

  ResultadoScanner({
    required this.nomeCientifico,
    required this.nomePopular,
    required this.probabilidade,
    required this.nativaCaatinga,
    required this.alertaConservacao,
  });
}

class ScannerService {
  // Substitua pela sua chave da Pl@ntNet API
  static const String _apiKey = '2b10xNWab1M1G0tHIyFuXxKe7';

  // Base de referência rápida de espécies nativas da Caatinga
  static const Map<String, String> _especiesCaatinga = {
    'Spondias tuberosa': 'Umbuzeiro (Árvore sagrada do Sertão - raízes armazenam água)',
    'Cenostigma pyramidale': 'Catingueira (Espécie endêmica indicadora de conservação)',
    'Ziziphus joazeiro': 'Juazeiro (Perenifólia nativa resistente à seca extrema)',
    'Anadenanthera colubrina': 'Angico-branco (Nativa importante para recuperação de solo)',
    'Mimosa tenuiflora': 'Jurema-preta (Pioneira nativa da Caatinga)',
    'Myracrodruon urundeuva': 'Aroeira-do-sertão (Espécie nativa protegida - alto valor ecológico)',
  };

  Future<ResultadoScanner> identificarPlanta(File imagem) async {
    final uri = Uri.parse('https://my-api.plantnet.org/v2/identify/all?api-key=$_apiKey&lang=pt');

    var request = http.MultipartRequest('POST', uri);
    request.files.add(await http.MultipartFile.fromPath('images', imagem.path));
    request.fields['organs'] = 'auto';

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List resultados = data['results'] ?? [];
      if (resultados.isEmpty) {
        throw Exception('Nenhuma planta reconhecida na foto. Tente aproximar mais.');
      }
      final melhorResultado = resultados[0];

      final String cientifico = melhorResultado['species']['scientificNameWithoutAuthor'];
      final List nomesComuns = melhorResultado['species']['commonNames'] ?? [];
      final String popular = nomesComuns.isNotEmpty ? nomesComuns[0] : cientifico;
      final double score = (melhorResultado['score'] as num).toDouble() * 100;

      final bool isCaatinga = _especiesCaatinga.containsKey(cientifico);
      final String info = isCaatinga
          ? 'Nativa da Caatinga: ${_especiesCaatinga[cientifico]}'
          : 'Espécie Exótica / Não endêmica da Caatinga. Controle a irrigação para evitar desperdício hídrico.';

      return ResultadoScanner(
        nomeCientifico: cientifico,
        nomePopular: popular,
        probabilidade: score,
        nativaCaatinga: isCaatinga,
        alertaConservacao: info,
      );
    } else {
      throw Exception('Erro na API Pl@ntNet: ${response.body}');
    }
  }
}