import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:shema/cantos_caminho.dart';
import 'package:shema/ficha_canto.dart';
import 'package:shema/screens.dart';
import 'package:shema/sound.dart';
import 'package:shema/store.dart';
import 'package:shema/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _digital = FichaDigital(
  titulo: 'A CORDEIRA DE DEUS',
  referencia: 'Mateus 1, 18ss',
  colunas: [
    [
      BlocoDigital(
        indicacao: 'S.',
        linhas: [
          LinhaDigital(texto: 'Era a Virgem Maria prometida de José,'),
          LinhaDigital(
            texto:
                'quando antes de viverem juntos, encontrou-se grávida '
                'por obra do Espírito Santo.',
          ),
        ],
      ),
      BlocoDigital(
        indicacao: 'A.',
        linhas: [
          LinhaDigital(texto: 'QUE AMARGA É A ÁGUA, MARIA!'),
          LinhaDigital(texto: 'CORDEIRA DE DEUS, HUMILDE CORDEIRA'),
        ],
      ),
    ],
  ],
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('borda do card transparente segue a cor do canto', () {
    expect(corBordaCanto('Branco'), 0xFFF7F1E3);
    expect(corBordaCanto('Azul'), 0xFF2E9BFF);
    expect(corBordaCanto('Verde'), 0xFF57D977);
    expect(corBordaCanto('Amarelo'), 0xFFFFB81F);
  });

  testWidgets('canto: arrastar troca escaneada/digital/transcrita, ícones '
      'embaixo sem filtro em cima, transcrita justificada', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final foto = img.Image(width: 80, height: 100);
    img.fill(foto, color: img.ColorRgb8(245, 240, 225));
    final ficha = FichaGuardada(
      imagemBytes: Uint8List.fromList(img.encodeJpg(foto)),
      texto: transcricaoDaFichaDigital(_digital),
      digital: _digital,
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: shemaTheme(),
        home: Scaffold(
          body: FundoShema(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Column(
                children: [
                  Expanded(
                    child: FichaCantoPainel(
                      canto: const CantoCaminho(
                        nome: 'A cordeira de Deus',
                        etapa: 'Pré-catecumenato',
                        cor: 'Branco',
                      ),
                      embutido: true,
                      fichaInicial: ficha,
                    ),
                  ),
                  BotaoPrincipal(
                    texto: 'Gravar',
                    icone: Icons.mic,
                    altura: 52,
                    cor: ShemaColors.azul,
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    // Sem filtro em cima; três ícones embaixo, acima do Gravar.
    expect(find.byType(ChoiceChip), findsNothing);
    expect(find.byType(PageView), findsOneWidget);
    for (final rotulo in ['Escaneada', 'Digital', 'Transcrita']) {
      expect(find.text(rotulo), findsOneWidget);
    }
    // Página do canto só tem versões + Gravar: ferramentas
    // ficam na revisão antes de salvar e nas configurações.
    for (final rotulo in [
      'Corrigir frase',
      'Escanear de novo',
      'Reconstruir com IA',
      'Tom e braçadeira',
      'Apagar ficha',
    ]) {
      expect(find.bySemanticsLabel(rotulo), findsNothing);
    }
    expect(find.text('Galeria'), findsNothing);
    final yIcone = tester.getCenter(find.text('Digital')).dy;
    final yGravar = tester.getCenter(find.text('Gravar')).dy;
    expect(yIcone, lessThan(yGravar));
    // Versões em botões de vidro translúcido do app, como a
    // barra inferior; só a escolhida marcada.
    final botoesVersoes = tester
        .widgetList<BotaoPrincipal>(find.byType(BotaoPrincipal))
        .where((b) => ['Escaneada', 'Digital', 'Transcrita'].contains(b.texto))
        .toList();
    expect(botoesVersoes, hasLength(3));
    expect(botoesVersoes.where((b) => b.selecionado), hasLength(1));
    expect(botoesVersoes.first.selecionado, isTrue);

    // Arrastar para o lado: escaneada -> digital -> transcrita.
    await tester.fling(find.byType(PageView), const Offset(-320, 0), 1200);
    await tester.pumpAndSettle();
    expect(find.text('A CORDEIRA DE DEUS'), findsWidgets);
    await tester.fling(find.byType(PageView), const Offset(-320, 0), 1200);
    await tester.pumpAndSettle();
    expect(find.text('A. · Refrão'), findsOneWidget);

    // Transcrita justificada e simétrica, verso corrido no card.
    final textos = tester
        .widgetList<SelectableText>(find.byType(SelectableText))
        .toList();
    expect(textos, isNotEmpty);
    for (final texto in textos) {
      expect(texto.textAlign, TextAlign.justify);
    }
    expect(
      textos.any((t) => t.data!.contains('prometida de José, quando')),
      isTrue,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('transcrita atravessa a tela e rola por baixo dos '
      'botões flutuantes e do Gravar', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final digitalLonga = FichaDigital(
      titulo: 'A CORDEIRA DE DEUS',
      referencia: 'Mateus 1, 18ss',
      colunas: [
        [
          for (var i = 0; i < 14; i++)
            BlocoDigital(
              indicacao: i.isEven ? 'S.' : 'A.',
              linhas: [
                LinhaDigital(
                  texto:
                      'Verso $i da ficha transcrita, justificado e '
                      'simétrico, rolando pela tela inteira do canto.',
                ),
              ],
            ),
        ],
      ],
    );
    final ficha = FichaGuardada(
      texto: transcricaoDaFichaDigital(digitalLonga),
      digital: digitalLonga,
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: shemaTheme(),
        home: Scaffold(
          body: FundoShema(
            seguroTopo: false,
            child: FichaCantoPainel(
              canto: const CantoCaminho(
                nome: 'A cordeira de Deus',
                etapa: 'Pré-catecumenato',
                cor: 'Branco',
              ),
              embutido: true,
              fichaInicial: ficha,
              topo: const Cabecalho(titulo: 'Canto do Caminho'),
              rodape: BotaoPrincipal(
                texto: 'Gravar',
                icone: Icons.mic,
                altura: 52,
                cor: ShemaColors.azul,
                onPressed: () {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Transcrita'));
    await tester.pumpAndSettle();

    final rolagem = find.byType(SingleChildScrollView);
    expect(rolagem, findsOneWidget);
    // Viewport de ponta a ponta: termina embaixo dos botões.
    expect(tester.getRect(rolagem).bottom, 844);
    final topoBotoes = tester.getRect(find.text('Transcrita')).top;
    expect(tester.getRect(rolagem).bottom, greaterThan(topoBotoes));
    final tituloAntes = tester.getRect(find.text('A CORDEIRA DE DEUS')).top;
    await tester.drag(rolagem, const Offset(0, -520));
    await tester.pumpAndSettle();
    // Rolou para cima, passando pela faixa dos botões flutuantes.
    expect(
      tester.getRect(find.text('A CORDEIRA DE DEUS')).top,
      lessThan(tituloAntes - 300),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('lista de cantos: cards transparentes com borda da cor', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final store = ShemaStore();
    await store.carregar();
    await tester.pumpWidget(
      MaterialApp(
        theme: shemaTheme(),
        home: CantosScreen(store: store),
      ),
    );
    await tester.pump();
    final cards = tester
        .widgetList<ShemaCard>(find.byType(ShemaCard))
        .where((c) => c.bordaCor != null)
        .toList();
    expect(cards, isNotEmpty);
    for (final card in cards) {
      expect(card.alpha, .26);
      expect(card.bordaLargura, 1.4);
    }
    // Primeiros cantos são brancos: borda branca.
    expect(cards.first.bordaCor, const Color(0xFFF7F1E3));
    expect(tester.takeException(), isNull);
  });

  testWidgets('som da troca de página também arrastando, sem duplicar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final store = ShemaStore();
    await store.carregar();
    final sons = <String>[];
    ShemaSom.instancia.aoTocarTeste = sons.add;
    addTearDown(() => ShemaSom.instancia.aoTocarTeste = null);
    await tester.pumpWidget(
      MaterialApp(
        theme: shemaTheme(),
        home: HomeScreen(store: store),
      ),
    );
    await tester.pump();
    sons.clear();
    // Arrastar para o lado: uma troca, um som.
    Future<void> assentar() async {
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await tester.fling(
      find.byType(PageView).first,
      const Offset(-320, 0),
      1200,
    );
    await assentar();
    expect(sons, ['abrir_area']);
    // Barra inferior atravessando páginas: continua um som só.
    await tester.tap(find.byTooltip('Bíblia'));
    await assentar();
    expect(sons, ['abrir_area', 'abrir_area']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('livros da Bíblia em cards transparentes', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    await tester.runAsync(() async {
      await tester.pumpWidget(
        MaterialApp(theme: shemaTheme(), home: const BibliaScreen()),
      );
      await Future<void>.delayed(const Duration(seconds: 2));
    });
    await tester.pump();
    expect(find.text('Gênesis'), findsOneWidget);
    final cards = tester.widgetList<ShemaCard>(find.byType(ShemaCard)).toList();
    expect(cards, isNotEmpty);
    for (final card in cards) {
      expect(card.alpha, .26);
    }
    expect(tester.takeException(), isNull);
  });
}
