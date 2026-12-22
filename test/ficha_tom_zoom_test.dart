import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:shema/cantos_caminho.dart';
import 'package:shema/ficha_canto.dart';
import 'package:shema/theme.dart';

const _digital = FichaDigital(
  titulo: 'CANTO DE TESTE',
  colunas: [
    [
      BlocoDigital(
        indicacao: 'S.',
        linhas: [
          LinhaDigital(
            texto: 'Verso um do canto,',
            acordes: [
              AcordeDigital(texto: 'Lá-'),
              AcordeDigital(texto: 'Mi7', posicao: .6),
            ],
          ),
          LinhaDigital(
            texto: 'verso dois do canto.',
            acordes: [
              AcordeDigital(texto: 'Ré-'),
              AcordeDigital(texto: 'Dó/Sol', posicao: .5),
              AcordeDigital(texto: 'Fá#dim', posicao: .8),
            ],
          ),
        ],
      ),
    ],
  ],
);

List<String> _notas(FichaDigital ficha) => [
  for (final coluna in ficha.colunas)
    for (final bloco in coluna)
      for (final linha in bloco.linhas)
        for (final acorde in linha.acordes) acorde.texto,
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('transpor acorde preserva sufixo, baixo e grafia', () {
    // Lá menor para Mi menor: +7 semitons (ou -5).
    expect(transporAcorde('Lá-', 7), 'Mi-');
    expect(transporAcorde('Lá-', -5), 'Mi-');
    expect(transporAcorde('La-', 7), 'Mi-');
    expect(transporAcorde('Mi7', 7), 'Si7');
    expect(transporAcorde('Ré-', 7), 'Lá-');
    expect(transporAcorde('Dó/Sol', 2), 'Ré/Lá');
    expect(transporAcorde('Fá#dim', 1), 'Soldim');
    expect(transporAcorde('Sib', 2), 'Do');
    expect(transporAcorde('Sol', -2), 'Fa');
    expect(transporAcorde('Do7M', 5), 'Fa7M');
    expect(transporAcorde('não é nota', 3), 'não é nota');
    expect(transporAcorde('Lá-', 12), 'Lá-');
  });

  test('ficha transposta muda todas as notas e volta ao original', () {
    final emMi = _digital.transpostaPara(7);
    expect(_notas(emMi.exibida), ['Mi-', 'Si7', 'Lá-', 'Sol/Ré', 'Dó#dim']);
    // Guardadas, as notas continuam as originais.
    expect(_notas(emMi), _notas(_digital));
    expect(emMi.semitonsTransposicao, 7);
    // Mudar de novo transpõe só a diferença, sem recriar.
    final deVolta = emMi.transpostaPara(0);
    expect(_notas(deVolta), _notas(_digital));
    expect(deVolta.semitonsTransposicao, 0);
  });

  test('braçadeira marca sem mexer nas notas e persiste no JSON', () {
    final marcada = _digital.transpostaPara(2).comBracadeira(3);
    expect(marcada.bracadeira, 3);
    expect(_notas(marcada), _notas(_digital.transpostaPara(2)));
    final lida = FichaDigital.fromJsonString(marcada.toJsonString())!;
    expect(lida.bracadeira, 3);
    expect(lida.semitonsTransposicao, 2);
    expect(_notas(lida), _notas(marcada));
    expect(_notas(lida.exibida), _notas(marcada.exibida));
    // JSON antigo, sem os campos novos, continua abrindo.
    final antiga = FichaDigital.fromJsonString(
      '{"titulo":"X","colunas":[[{"linhas":[]}]]}',
    )!;
    expect(antiga.bracadeira, 0);
    expect(antiga.semitonsTransposicao, 0);
  });

  Future<Directory> montarPainel(
    WidgetTester tester, {
    required Directory base,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final foto = img.Image(width: 200, height: 200);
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
            child: FichaCantoPainel(
              canto: const CantoCaminho(
                nome: 'Canto de teste',
                etapa: 'Pré-catecumenato',
                cor: 'Branco',
              ),
              embutido: true,
              fichaInicial: ficha,
              base: base,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    return base;
  }

  testWidgets('configurar tom e braçadeira salva sem recriar a ficha', (
    tester,
  ) async {
    final base = Directory.systemTemp.createTempSync('ficha_tom');
    addTearDown(() => base.deleteSync(recursive: true));
    Directory('${base.path}/fichas_canto').createSync(recursive: true);
    await montarPainel(tester, base: base);

    // Sem barra na página: tom abre pelas configurações.
    expect(find.bySemanticsLabel('Tom e braçadeira'), findsNothing);
    tester
        .state<FichaCantoPainelState>(find.byType(FichaCantoPainel))
        .configurarTom()
        .ignore();
    await tester.pumpAndSettle();
    expect(find.text('Tom original'), findsOneWidget);
    expect(find.text('Lá- para Lá-'), findsOneWidget);
    // Sobe 7 semitons: Lá menor vira Mi menor.
    for (var i = 0; i < 7; i++) {
      await tester.tap(find.bySemanticsLabel('Subir o tom'));
      await tester.pump();
    }
    expect(find.text('+7 semitons'), findsOneWidget);
    expect(find.text('Lá- para Mi-'), findsOneWidget);
    await tester.tap(find.text('2ª'));
    await tester.pump();
    await tester.tap(find.text('Salvar'));
    // Salvar grava no aparelho: IO de verdade fora da zona falsa.
    for (var i = 0; i < 30; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump(const Duration(milliseconds: 100));
      if (find.textContaining('Braçadeira').evaluate().isNotEmpty) break;
    }
    await tester.pumpAndSettle();

    // Cai na Digital já transposta e marcada.
    expect(find.textContaining('Braçadeira'), findsOneWidget);
    expect(find.textContaining('2º Traste'), findsOneWidget);
    expect(find.textContaining('+7 semitons'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tocar na escaneada e na digital expande com zoom', (
    tester,
  ) async {
    final base = Directory.systemTemp.createTempSync('ficha_zoom');
    addTearDown(() => base.deleteSync(recursive: true));
    await montarPainel(tester, base: base);

    // Escaneada: toque abre só a imagem, em tela cheia.
    await tester.tap(find.bySemanticsLabel('Expandir ficha escaneada'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Fechar ficha expandida'), findsOneWidget);
    expect(find.byType(InteractiveViewer), findsOneWidget);
    // Toque duplo amplia.
    final centro = tester.getCenter(find.byType(InteractiveViewer));
    await tester.tapAt(centro);
    await tester.pump(const Duration(milliseconds: 60));
    await tester.tapAt(centro);
    await tester.pumpAndSettle();
    final ampliado = tester.widget<InteractiveViewer>(
      find.byType(InteractiveViewer),
    );
    expect(
      ampliado.transformationController!.value.getMaxScaleOnAxis(),
      greaterThan(1.5),
    );
    await tester.tap(find.bySemanticsLabel('Fechar ficha expandida'));
    await tester.pumpAndSettle();

    // Digital: toque abre só a folha.
    await tester.tap(find.text('Digital'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byWidgetPredicate(
        (w) => w is Semantics && w.properties.label == 'Expandir ficha digital',
      ),
    );
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Fechar ficha expandida'), findsOneWidget);
    expect(find.byType(FichaDigitalView), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Fechar ficha expandida'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('transcrita agrupa estrofes da mesma cor no mesmo card', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const digital = FichaDigital(
      titulo: 'CANTO DE TESTE',
      colunas: [
        [
          BlocoDigital(
            indicacao: 'S.',
            linhas: [LinhaDigital(texto: 'Primeira estrofe do salmista.')],
          ),
          BlocoDigital(
            indicacao: 'S.',
            linhas: [LinhaDigital(texto: 'Segunda estrofe do salmista.')],
          ),
          BlocoDigital(
            indicacao: 'A.',
            linhas: [
              LinhaDigital(texto: 'REFRÃO DA ASSEMBLEIA', destaque: true),
            ],
          ),
          BlocoDigital(
            indicacao: 'A.',
            linhas: [LinhaDigital(texto: 'OUTRA RESPOSTA DA ASSEMBLEIA')],
          ),
          BlocoDigital(
            indicacao: 'S.',
            linhas: [LinhaDigital(texto: 'Terceira estrofe do salmista.')],
          ),
        ],
      ],
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: shemaTheme(),
        home: Scaffold(
          body: FundoShema(
            child: VersosEstilizados(
              ficha: const FichaGuardada(texto: '', digital: digital),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    // Azul (2 estrofes), amarelo (2), azul (1): três cards só.
    final cards = tester.widgetList<ShemaCard>(find.byType(ShemaCard)).toList();
    expect(cards, hasLength(3));
    for (final card in cards) {
      expect(card.alpha, .26);
      expect(card.bordaLargura, 1.4);
      expect(card.bordaCor, isNotNull);
    }
    expect(cards[0].bordaCor, ShemaColors.azul);
    expect(cards[1].bordaCor, const Color(0xFFFFD21F));
    expect(cards[2].bordaCor, ShemaColors.azul);
    expect(find.text('S.'), findsNWidgets(2));
    expect(find.text('A. · Refrão'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('escanear sem escolher canto: recorta, reconstrói e '
      'transcreve direto na revisão; ferramentas antes de salvar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final base = Directory.systemTemp.createTempSync('ficha_scan');
    addTearDown(() => base.deleteSync(recursive: true));
    final foto = img.Image(width: 400, height: 400);
    img.fill(foto, color: img.ColorRgb8(90, 80, 70));
    img.fillRect(
      foto,
      x1: 60,
      y1: 60,
      x2: 340,
      y2: 340,
      color: img.ColorRgb8(246, 241, 226),
    );
    final bytes = Uint8List.fromList(img.encodeJpg(foto));
    CantoCaminho? destinoSalvo;
    await tester.pumpWidget(
      MaterialApp(
        theme: shemaTheme(),
        home: Builder(
          builder: (context) => Center(
            child: ElevatedButton(
              onPressed: () async {
                destinoSalvo = await Navigator.of(context).push<CantoCaminho>(
                  MaterialPageRoute<CantoCaminho>(
                    builder: (_) => EscanearFichaQualquerScreen(
                      base: base,
                      seletorFoto: (_) async => bytes,
                      catalogo: const [
                        CantoCaminho(
                          nome: 'Canto de teste',
                          etapa: 'Pré-catecumenato',
                          cor: 'Branco',
                        ),
                      ],
                      reconstrutorIa: (tratada, {aoStatus}) async =>
                          const ResultadoIaFicha(
                            digital: _digital,
                            poema: 'versos',
                          ),
                    ),
                  ),
                );
              },
              child: const Text('abrir'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Escanear'));
    await tester.pumpAndSettle();
    // Sem recorte automático: logo depois de escanear ele
    // ajusta os quatro cantos; só depois a IA reconstrói.
    expect(find.text('Ajusta os cantos · 1/4'), findsOneWidget);
    expect(find.text('4,5×'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Aumentar zoom do canto'));
    await tester.pumpAndSettle();
    expect(find.text('5,0×'), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('Próximo canto'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Tratar a ficha'));
    // Tratamento + reconstrução rodam em isolate.
    for (var i = 0; i < 40; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 250)),
      );
      await tester.pump(const Duration(milliseconds: 100));
      if (find.text('Confere a ficha').evaluate().isNotEmpty) break;
    }
    await tester.pumpAndSettle();
    // Na revisão, já reconstruída e reconhecida, sem
    // escolher canto antes.
    expect(find.text('Confere a ficha'), findsOneWidget);
    expect(find.text('Canto reconhecido'), findsOneWidget);
    expect(find.text('Canto de teste'), findsWidgets);
    for (final rotulo in [
      'Corrigir frase',
      'Escanear de novo',
      'Reconstruir com IA',
      'Tom e braçadeira',
      'Apagar ficha',
    ]) {
      expect(find.bySemanticsLabel(rotulo), findsOneWidget);
    }
    expect(find.text('Ajustar cantos'), findsOneWidget);
    expect(find.text('É outro canto'), findsOneWidget);
    expect(find.text('Salvar na página do canto'), findsOneWidget);
    // Nada gravado antes do salvar final.
    expect(
      await tester.runAsync(() => carregarFicha('Canto de teste', base)),
      isNull,
    );
    // Ajuste manual é reserva: volta aos quatro cantos.
    await tester.tap(find.text('Ajustar cantos'));
    await tester.pumpAndSettle();
    expect(find.text('Ajusta os cantos · 1/4'), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('Próximo canto'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Tratar a ficha'));
    for (var i = 0; i < 40; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 250)),
      );
      await tester.pump(const Duration(milliseconds: 100));
      if (find.text('Confere a ficha').evaluate().isNotEmpty) break;
    }
    await tester.pumpAndSettle();
    expect(find.text('Confere a ficha'), findsOneWidget);
    await tester.tap(find.text('Salvar na página do canto'));
    for (var i = 0; i < 40 && destinoSalvo == null; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 250)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(destinoSalvo?.nome, 'Canto de teste');
    final guardada = await tester.runAsync(
      () => carregarFicha('Canto de teste', base),
    );
    expect(guardada?.digital?.titulo, 'CANTO DE TESTE');
    expect(tester.takeException(), isNull);
  });

  test('reconhecimento do recorte: sugere cantos da ficha na foto', () {
    final foto = img.Image(width: 400, height: 500);
    img.fill(foto, color: img.ColorRgb8(70, 60, 50));
    img.fillRect(
      foto,
      x1: 50,
      y1: 60,
      x2: 350,
      y2: 440,
      color: img.ColorRgb8(246, 241, 226),
    );
    final bytes = Uint8List.fromList(img.encodeJpg(foto));
    final reconhecimento = reconhecerRecorteFichaBytes(bytes);
    expect(reconhecimento.automatico, isTrue);
    expect(reconhecimento.confianca, greaterThan(0.7));
    // Cantos dentro do papel, sem a volta.
    expect(reconhecimento.cantos[0].dx, greaterThan(0.11));
    expect(reconhecimento.cantos[0].dx, lessThan(0.16));
    expect(reconhecimento.cantos[2].dx, lessThan(0.89));
    expect(reconhecimento.cantos[2].dx, greaterThan(0.84));
    // Foto sem ficha: sem confiança, ajuste manual reserva.
    final vazia = img.Image(width: 200, height: 200);
    img.fill(vazia, color: img.ColorRgb8(80, 80, 80));
    final semFicha = reconhecerRecorteFichaBytes(
      Uint8List.fromList(img.encodeJpg(vazia)),
    );
    expect(semFicha.automatico, isFalse);
  });

  testWidgets('sem ficha: ícone e texto centralizados', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final base = Directory.systemTemp.createTempSync('ficha_vazia');
    addTearDown(() => base.deleteSync(recursive: true));
    await tester.pumpWidget(
      MaterialApp(
        theme: shemaTheme(),
        home: Scaffold(
          body: FundoShema(
            child: FichaCantoPainel(
              canto: const CantoCaminho(
                nome: 'Canto de teste',
                etapa: 'Pré-catecumenato',
                cor: 'Branco',
              ),
              embutido: true,
              base: base,
            ),
          ),
        ),
      ),
    );
    // Carregar a ficha (vazia) é IO: espera de verdade.
    for (var i = 0; i < 30; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump(const Duration(milliseconds: 100));
      if (find.text('Escaneia a tua ficha').evaluate().isNotEmpty) break;
    }
    expect(find.text('Escaneia a tua ficha'), findsOneWidget);
    expect(tester.getCenter(find.text('Escaneia a tua ficha')).dx, 195);
    expect(tester.getCenter(find.byIcon(Icons.document_scanner).first).dx, 195);
    expect(tester.takeException(), isNull);
  });

  testWidgets('notas perto uma da outra não se sobrepõem', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const digital = FichaDigital(
      titulo: 'CANTO DE TESTE',
      colunas: [
        [
          BlocoDigital(
            indicacao: 'S.',
            linhas: [
              LinhaDigital(
                texto: 'Verso com notas bem juntinhas no começo dele,',
                acordes: [
                  AcordeDigital(texto: 'Lá-'),
                  AcordeDigital(texto: 'Mi7', posicao: .04),
                  AcordeDigital(texto: 'Ré-', posicao: .08),
                  AcordeDigital(texto: 'Fá#dim', posicao: .12),
                ],
              ),
            ],
          ),
        ],
      ],
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: shemaTheme(),
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 350,
              height: 343,
              child: FichaDigitalView(ficha: digital),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    final retangulos = [
      for (final nota in ['Lá-', 'Mi7', 'Ré-', 'Fá#dim'])
        tester.getRect(find.text(nota)),
    ];
    for (var i = 1; i < retangulos.length; i++) {
      expect(
        retangulos[i].left,
        greaterThanOrEqualTo(retangulos[i - 1].right),
        reason: 'nota $i sobrepõe a anterior',
      );
    }
    expect(tester.takeException(), isNull);
  });
}
