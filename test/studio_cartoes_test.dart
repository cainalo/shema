import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shema/studio_cartoes.dart';
import 'package:shema/theme.dart';

void main() {
  testWidgets('studio abre o editor e troca de modelo', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: shemaTheme(),
        home: const Scaffold(body: StudioScreen()),
      ),
    );
    expect(find.text('Cartões de Natal'), findsOneWidget);
    await tester.tap(find.text('Cartões de Natal'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Compartilhar'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Compartilhar'), findsOneWidget);
    expect(find.text('Salvar'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Vitral da Igreja'),
      -300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Vitral da Igreja'));
    await tester.pump();
    expect(find.text('Feliz Natal!'), findsWidgets);
  });

  test('tema de natal tem seis modelos distintos', () {
    expect(temasStudio.single.modelos.length, 6);
    expect(temasStudio.single.modelos.toSet().length, 6);
  });

  test('studio tem fundos, texturas, molduras e estilos ricos', () {
    expect(FundoCartao.values.length, 12);
    expect(FundoCartao.values.where((f) => f.asset != null).length, 6);
    expect(TexturaCartao.values.length, greaterThanOrEqualTo(7));
    expect(MolduraCartao.values.length, greaterThanOrEqualTo(8));
    expect(OrnamentoCartao.values.length, greaterThanOrEqualTo(10));
    expect(estilosProntosNatal.length, greaterThanOrEqualTo(9));
    expect(
      estilosProntosNatal.map((e) => e.nome).toSet().length,
      estilosProntosNatal.length,
    );
    expect(fontesCartao.length, greaterThanOrEqualTo(10));
    expect(fontesCartao.map((f) => f.nome).toSet().length, fontesCartao.length);
    expect(
      fontesCartao.where((f) => f.familia != null).length,
      greaterThanOrEqualTo(10),
    );
    for (final estilo in estilosProntosNatal) {
      expect(fontesCartao.map((f) => f.nome), contains(estilo.fonteTitulo));
      expect(fontesCartao.map((f) => f.nome), contains(estilo.fonteMensagem));
    }
  });
}
