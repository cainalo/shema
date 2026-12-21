// Degradê das pontas da rolagem bem suave (ajuste do Cainã,
// 2026-12-21, pelo print dos Cantos): a sombra do topo estava
// forte demais sobre o primeiro card.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shema/theme.dart';

void main() {
  testWidgets('degradê: sombra presente atrás dos filtros, sem salto', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: DegradeRolagem(child: SizedBox.expand())),
    );

    final faixas = tester
        .widgetList<Container>(find.byType(Container))
        .map((c) => c.decoration! as BoxDecoration)
        .map((d) => d.gradient! as LinearGradient)
        .toList();
    expect(faixas, hasLength(2));
    final topo = faixas.first;
    final base = faixas.last;

    double alfa(Color c) => c.a;
    // Topo com sombra de verdade atrás dos filtros, sem apagar
    // o card que passa por baixo.
    expect(alfa(topo.colors.first), greaterThanOrEqualTo(.40));
    expect(alfa(topo.colors.first), lessThanOrEqualTo(.48));
    // Base um fio mais presente que o topo.
    expect(alfa(base.colors.first), lessThanOrEqualTo(.62));
    expect(alfa(topo.colors.first), lessThan(alfa(base.colors.first)));

    for (final faixa in faixas) {
      // Transição espalhada: várias paradas, caindo aos poucos
      // até sumir, sem degrau brusco entre paradas vizinhas.
      expect(faixa.colors.length, greaterThanOrEqualTo(5));
      expect(faixa.stops, hasLength(faixa.colors.length));
      expect(alfa(faixa.colors.last), 0);
      for (var i = 1; i < faixa.colors.length; i++) {
        final queda = alfa(faixa.colors[i - 1]) - alfa(faixa.colors[i]);
        expect(queda, greaterThan(0));
        expect(queda, lessThanOrEqualTo(.17));
      }
    }
  });

  test('faixas curtas, sem cobrir o primeiro card inteiro', () {
    const degrade = DegradeRolagem(child: SizedBox());
    expect(degrade.alturaTopo, lessThanOrEqualTo(56));
    expect(degrade.alturaBase, lessThanOrEqualTo(84));
  });
}
