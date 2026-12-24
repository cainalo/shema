import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shema/studio_cartoes.dart';
import 'package:shema/theme.dart';

void main() {
  testWidgets('studio abre o editor com cartão fixo e ferramentas', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: shemaTheme(),
        home: const Scaffold(body: StudioScreen()),
      ),
    );
    // Studio abre direto no editor, sem página de entrada.
    await tester.pumpAndSettle();
    expect(find.text('Cartões de Natal'), findsNothing);
    expect(find.text('Cartão de Natal'), findsOneWidget);
    // Cartão fixo e botões sempre visíveis, sem rolar a tela.
    expect(find.text('Compartilhar'), findsOneWidget);
    expect(find.text('Salvar'), findsOneWidget);
    expect(find.text('Feliz Natal!'), findsWidgets);
    for (final ferramenta in [
      'Estilos',
      'Fundo',
      'Textura',
      'Moldura',
      'Elementos',
      'Texto',
      'Fontes',
    ]) {
      expect(find.text(ferramenta), findsWidgets, reason: ferramenta);
    }
    // Troca de estilo na página de Estilos.
    await tester.ensureVisible(find.text('Vitral da Igreja'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vitral da Igreja'));
    await tester.pump();
    expect(find.text('Feliz Natal!'), findsWidgets);
    // Página de Fontes: cartão continua visível enquanto escolhe.
    await tester.ensureVisible(find.text('Fontes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fontes').first);
    await tester.pumpAndSettle();
    expect(find.text('Fonte do título'), findsOneWidget);
    expect(find.text('Fonte da mensagem'), findsOneWidget);
    expect(find.text('Feliz Natal!'), findsWidgets);
    expect(find.text('Compartilhar'), findsOneWidget);
    // Título e texto são blocos separados, cada um com sua alça.
    expect(find.text('Título'), findsOneWidget);
    expect(find.text('Texto'), findsWidgets);
    // Arrastar no cartão não quebra nem some.
    await tester.drag(
      find.byType(CartaoNatalArte).first,
      const Offset(0, -140),
    );
    await tester.pumpAndSettle();
    expect(find.text('Feliz Natal!'), findsWidgets);
    // Pinça de dois dedos sobre o título aumenta o bloco.
    final cartao = tester.getRect(find.byType(CartaoNatalArte).first);
    final centro = Offset(cartao.center.dx, cartao.top + cartao.height * .55);
    final dedo1 = await tester.startGesture(centro + const Offset(-30, 0));
    final dedo2 = await tester.startGesture(centro + const Offset(30, 0));
    await tester.pump();
    await dedo1.moveBy(const Offset(-60, 0));
    await dedo2.moveBy(const Offset(60, 0));
    await tester.pump();
    await dedo1.up();
    await dedo2.up();
    await tester.pumpAndSettle();
    expect(find.text('Feliz Natal!'), findsWidgets);
    expect(find.text('Título'), findsOneWidget);
    // Textura/Moldura/Elementos/Fontes: cartãozinhos só com o
    // elemento isolado — o único cartão montado é o fixo em cima.
    for (final pagina in ['Textura', 'Moldura', 'Elementos', 'Fontes']) {
      await tester.ensureVisible(find.text(pagina).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text(pagina).first);
      await tester.pumpAndSettle();
      expect(find.byType(CartaoNatalArte).evaluate().length, 1, reason: pagina);
    }
    expect(find.text('Neve caindo'), findsNothing);
    await tester.ensureVisible(find.text('Textura').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Textura').first);
    await tester.pumpAndSettle();
    expect(find.text('Neve caindo'), findsOneWidget);
  });

  test('bloco de texto fica dentro da área segura da moldura', () {
    for (final moldura in MolduraCartao.values) {
      expect(topoTextoSeguroCartao(.5, -2, moldura, .12), greaterThan(0));
      final topo = topoTextoSeguroCartao(.5, 2, moldura, .24);
      expect(topo + .24, lessThanOrEqualTo(1));
    }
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
