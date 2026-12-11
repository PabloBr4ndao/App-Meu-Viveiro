import 'dart:convert';
import 'package:http/http.dart' as http;

class DadosClima {
  final double temperatura;
  final int umidade;
  final bool previsaoChuva;
  final String recomendacaoHidrica;
  final String janelaIdeal;

  DadosClima({
    required this.temperatura,
    required this.umidade,
    required this.previsaoChuva,
    required this.recomendacaoHidrica,
    required this.janelaIdeal,
  });
}

class ClimaService {
  // Substitua pela sua chave da OpenWeather API
  static const String _apiKey = '8fbeb967a6aaf270d482b62badc6f370';

  Future<DadosClima> obterClimaLocal({double lat = -4.9708, double lon = -39.0153}) async {
    // Coordenadas padrão: Quixadá - CE
    final url = Uri.parse(
      'https://api.openweathermap.org/data/2.5/weather?lat=$lat&lon=$lon&appid=$_apiKey&units=metric&lang=pt_br',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final double temp = (data['main']['temp'] as num).toDouble();
      final int umidade = data['main']['humidity'] as int;
      final String condicao = data['weather'][0]['main'].toString().toLowerCase();

      final bool vaiChover = condicao.contains('rain') || condicao.contains('drizzle');
      
      String recomendacao;
      String janela = 'Início da manhã (06h–08h) ou final da tarde (após 17h)';

      if (vaiChover) {
        recomendacao = 'Previsão de chuva detectada! Rega suspensa para economia de água.';
      } else if (temp >= 31.0 && umidade < 45) {
        recomendacao = 'Alta Evapotranspiração ($temp°C | $umidade% UR). Evite regar ao sol; use cobertura morta (mulching).';
      } else {
        recomendacao = 'Condições estáveis ($temp°C). Siga o ciclo normal nas janelas térmicas amenas.';
      }

      return DadosClima(
        temperatura: temp,
        umidade: umidade,
        previsaoChuva: vaiChover,
        recomendacaoHidrica: recomendacao,
        janelaIdeal: janela,
      );
    } else {
      throw Exception('Falha ao consultar OpenWeather API');
    }
  }
}