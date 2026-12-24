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
    // Sem tocar em nada, nenhuma marcação: prévia limpa, igual
    // ao cartão final.
    expect(find.text('Título'), findsNothing);
    // Tocar no título seleciona só ele e a marcação aparece.
    final cartao0 = tester.getRect(find.byType(CartaoNatalArte).first);
    await tester.tapAt(
      Offset(cartao0.center.dx, cartao0.top + cartao0.height * .55),
    );
    await tester.pumpAndSettle();
    expect(find.text('Título'), findsOneWidget);
    // Arrastar o título para cima não quebra nem some.
    await tester.dragFrom(
      Offset(cartao0.center.dx, cartao0.top + cartao0.height * .55),
      const Offset(0, -140),
    );
    await tester.pumpAndSettle();
    expect(find.text('Feliz Natal!'), findsWidgets);
    // Trocar o fundo NÃO reinicia o título: ele fica onde foi
    // colocado.
    final tituloAntes = tester.getRect(
      find.descendant(
        of: find.byType(CartaoNatalArte).first,
        matching: find.text('Feliz Natal!'),
      ),
    );
    await tester.ensureVisible(find.text('Fundo').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fundo').first);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Janela e neve'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Janela e neve'));
    await tester.pumpAndSettle();
    final tituloDepois = tester.getRect(
      find.descendant(
        of: find.byType(CartaoNatalArte).first,
        matching: find.text('Feliz Natal!'),
      ),
    );
    expect(
      (tituloDepois.top - tituloAntes.top).abs(),
      lessThan(6),
      reason: 'trocar o fundo não pode reiniciar o texto',
    );
    // Tocar fora dos blocos limpa a seleção.
    final cartao1 = tester.getRect(find.byType(CartaoNatalArte).first);
    await tester.tapAt(
      Offset(cartao1.center.dx, cartao1.top + cartao1.height * .04),
    );
    await tester.pumpAndSettle();
    expect(find.text('Título'), findsNothing);
    // Pinça de dois dedos sobre o título aumenta o bloco.
    final cartao = tester.getRect(find.byType(CartaoNatalArte).first);
    // Título foi arrastado para cima; pinça sobre ele.
    final centro = Offset(cartao.center.dx, cartao.top + cartao.height * .24);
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
    // Página Texto tem a barrinha da sombra do texto.
    await tester.ensureVisible(find.text('Texto').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Texto').first);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Sombra do texto'));
    await tester.pumpAndSettle();
    expect(find.text('Sombra do texto'), findsOneWidget);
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

  testWidgets('mexer no cartão trava a troca de página', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: shemaTheme(),
        home: const Scaffold(body: StudioScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(studioTocandoCartao.value, isFalse);
    final cartao = tester.getRect(find.byType(CartaoNatalArte).first);
    final dedo = await tester.startGesture(
      Offset(cartao.center.dx, cartao.top + cartao.height * .55),
    );
    await tester.pump();
    // Dedo no cartão: a casca trava o arrasto de trocar de tela.
    expect(studioTocandoCartao.value, isTrue);
    await dedo.moveBy(const Offset(-180, 0));
    await tester.pump();
    expect(studioTocandoCartao.value, isTrue);
    await dedo.up();
    await tester.pumpAndSettle();
    expect(studioTocandoCartao.value, isFalse);
  });

  test('vinheta no máximo é forte e estrela tem pontas', () {
    expect(alfaVinhetaCartao(1), greaterThan(.85));
    expect(alfaVinhetaCartao(.5), greaterThan(.4));
    expect(alfaVinhetaCartao(0), 0);
    final estrela = caminhoEstrelaCartao(const Offset(50, 50), 40);
    final caixa = estrela.getBounds();
    // Cinco pontas: largura cheia e topo na ponta de cima.
    expect(caixa.width, greaterThan(70));
    expect(caixa.top, closeTo(10, 1));
    expect(estrela.contains(const Offset(50, 14)), isTrue);
    // Vale entre pontas fica fora do desenho (não é bolinha).
    expect(estrela.contains(const Offset(50, 88)), isFalse);
  });

  testWidgets('elementos soltos: adicionar, arrastar, pinça, duplicar, remover', (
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
    await tester.pumpAndSettle();
    // Sem seleção, prévia limpa.
    expect(find.byKey(const Key('alca-elemento')), findsNothing);
    // Página Elementos: tocar no sino adiciona ele solto e
    // selecionado, sem fileira de posição fixa.
    await tester.ensureVisible(find.text('Elementos').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Elementos').first);
    await tester.pumpAndSettle();
    expect(find.text('Cantos'), findsNothing);
    await tester.ensureVisible(find.text('Sino'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sino'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('alca-elemento')), findsOneWidget);
    expect(find.text('Remover'), findsOneWidget);
    expect(find.text('Duplicar'), findsOneWidget);
    // Arrastar o elemento move a marcação junto.
    final alcaAntes = tester.getRect(find.byKey(const Key('alca-elemento')));
    await tester.dragFrom(alcaAntes.center, const Offset(-70, 60));
    await tester.pumpAndSettle();
    final alcaDepois = tester.getRect(find.byKey(const Key('alca-elemento')));
    expect(alcaDepois.center.dx, lessThan(alcaAntes.center.dx - 40));
    expect(alcaDepois.center.dy, greaterThan(alcaAntes.center.dy + 30));
    // Pinça de dois dedos aumenta o elemento.
    final centro = alcaDepois.center;
    final dedo1 = await tester.startGesture(centro + const Offset(-20, 0));
    final dedo2 = await tester.startGesture(centro + const Offset(20, 0));
    await tester.pump();
    await dedo1.moveBy(const Offset(-45, 0));
    await dedo2.moveBy(const Offset(45, 0));
    await tester.pump();
    await dedo1.up();
    await dedo2.up();
    await tester.pumpAndSettle();
    final alcaPinca = tester.getRect(find.byKey(const Key('alca-elemento')));
    expect(alcaPinca.width, greaterThan(alcaDepois.width + 20));
    // Trocar o fundo não move o elemento.
    await tester.ensureVisible(find.text('Fundo').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fundo').first);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Janela e neve'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Janela e neve'));
    await tester.pumpAndSettle();
    final alcaFundo = tester.getRect(find.byKey(const Key('alca-elemento')));
    expect((alcaFundo.center - alcaPinca.center).distance, lessThan(2));
    // Duplicar cria outro elemento; remover tira o selecionado
    // e o outro continua no cartão.
    await tester.ensureVisible(find.text('Elementos').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Elementos').first);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Duplicar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Duplicar'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('alca-elemento')), findsOneWidget);
    await tester.tap(find.text('Remover'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('alca-elemento')), findsNothing);
    // O sino original continua: tocar onde ele estava seleciona.
    await tester.tapAt(alcaPinca.center);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('alca-elemento')), findsOneWidget);
    // Tocar fora limpa a seleção.
    final cartao = tester.getRect(find.byType(CartaoNatalArte).first);
    await tester.tapAt(
      Offset(cartao.left + cartao.width * .04, cartao.top + cartao.height * .04),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('alca-elemento')), findsNothing);
  });

  test('elemento solto: toque dentro e fora, estilo semeia livre', () {
    final e = ElementoSoltoCartao(
      id: 1,
      ornamento: OrnamentoCartao.sino,
      centro: const Offset(.5, .5),
    );
    expect(elementoSoltoContem(e, const Offset(.5, .5)), isTrue);
    expect(elementoSoltoContem(e, const Offset(.95, .95)), isFalse);
    final inicial = estilosProntosNatal.first.elementoInicial(7);
    expect(inicial.ornamento, OrnamentoCartao.estrela);
    expect(inicial.centro.dx, inInclusiveRange(0, 1));
    expect(inicial.centro.dy, inInclusiveRange(0, 1));
  });
}
