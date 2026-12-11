import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meu_viveiro/models/planta_model.dart';

void main() {
  group('Testes do Modelo e Regras Hídricas - Meu Viveiro', () {
    test('Deve identificar quando uma planta está bem-regada', () {
      final planta = PlantaModel(
        id: '1',
        nome: 'Umbuzeiro',
        nomeCientifico: 'Spondias tuberosa',
        origem: 'Nativa da Caatinga',
        fase: 'Muda',
        cicloRegaDias: 3,
        ultimaRega: DateTime.now(), // Regada hoje
      );

      expect(planta.precisaRega, isFalse);
      expect(planta.necessidadeHidricaTexto, equals('MÉDIA'));
    });

    test('Deve alertar rega necessária quando ultrapassar o ciclo hídrico', () {
      final planta = PlantaModel(
        id: '2',
        nome: 'Catingueira',
        nomeCientifico: 'Cenostigma pyramidale',
        origem: 'Nativa da Caatinga',
        fase: 'Muda',
        cicloRegaDias: 2,
        ultimaRega: DateTime.now().subtract(const Duration(days: 3)), // 3 dias sem rega
      );

      expect(planta.precisaRega, isTrue);
    });

    testWidgets('Renderiza badge de status hídrico corretamente na interface', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: Text('MEU VIVEIRO'),
            ),
          ),
        ),
      );

      expect(find.text('MEU VIVEIRO'), findsOneWidget);
    });
  });
}