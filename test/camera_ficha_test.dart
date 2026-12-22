import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shema/camera_ficha.dart';

/// Quadro do sensor (deitado) com uma ficha clara em pé na cena:
/// depois de endireitar, a ficha ocupa o meio do quadro.
Uint8List quadroComFicha({
  double deslocamento = 0,
  bool listras = true,
  int papel = 240,
  int tinta = 30,
  double margem = 0,
}) {
  const largura = 640;
  const altura = 480;
  final quadro = Uint8List(largura * altura);
  for (var i = 0; i < quadro.length; i++) {
    quadro[i] = 45;
  }
  // Em pé, a ficha vai de (0.18,0.12) a (0.82,0.88). No sensor
  // deitado isso é x em [0.12,0.88] da largura e y em [0.18,0.82]
  // invertido da altura.
  for (var y = 0; y < altura; y++) {
    for (var x = 0; x < largura; x++) {
      final px = x / largura - deslocamento;
      final py = 1 - y / altura;
      if (px > 0.12 + margem &&
          px < 0.88 - margem &&
          py > 0.18 + margem &&
          py < 0.82 - margem) {
        var valor = papel;
        // Linhas de texto: faixas de tinta com falhas, como letra.
        if (listras && (px * 480) ~/ 7 % 3 == 0 && (py * 640) ~/ 22 % 2 == 0) {
          valor = tinta;
        }
        quadro[y * largura + x] = valor;
      }
    }
  }
  return quadro;
}

/// Quadro do sensor (deitado) com a ficha sobre tecido claro
/// saturado em gradiente, como a foto real: a luminância do
/// tecido encosta na do papel, a saturação não. Devolve
/// (luminância, RGB) do mesmo quadro.
(Uint8List, Uint8List) quadroCorTecido() {
  const largura = 640;
  const altura = 480;
  final luminancia = Uint8List(largura * altura);
  final rgb = Uint8List(largura * altura * 3);
  for (var y = 0; y < altura; y++) {
    for (var x = 0; x < largura; x++) {
      final px = x / largura;
      final py = 1 - y / altura;
      final dentro = px > 0.12 && px < 0.88 && py > 0.18 && py < 0.82;
      int r, g, b;
      if (dentro) {
        r = 242;
        g = 240;
        b = 236;
        if ((px * 480) ~/ 7 % 3 == 0 && (py * 640) ~/ 22 % 2 == 0) {
          r = 30;
          g = 30;
          b = 30;
        }
      } else {
        final v = 228 + 27 * (px + py) / 2;
        r = v.round();
        g = (v * 0.90).round();
        b = (v * 0.78).round();
      }
      final i = y * largura + x;
      luminancia[i] = (0.299 * r + 0.587 * g + 0.114 * b).round();
      rgb[i * 3] = r;
      rgb[i * 3 + 1] = g;
      rgb[i * 3 + 2] = b;
    }
  }
  return (luminancia, rgb);
}

/// Quadro em pé já (girar90: false), 360×640, papel claro com
/// faixas de tinta (linhas de texto sintéticas, só retângulos
/// em fração do quadro) e falhas de glifo como letra.
Uint8List quadroRegiao(List<Rect> faixas) {
  const largura = 360;
  const altura = 640;
  final quadro = Uint8List(largura * altura)
    ..fillRange(0, largura * altura, 240);
  for (final faixa in faixas) {
    final x0 = (faixa.left * largura).round();
    final x1 = (faixa.right * largura).round();
    final y0 = (faixa.top * altura).round();
    final y1 = (faixa.bottom * altura).round();
    for (var y = y0; y < y1; y++) {
      for (var x = x0; x < x1; x++) {
        if (x % 9 < 6) quadro[y * largura + x] = 35;
      }
    }
  }
  return quadro;
}

/// Linhas de uma coluna de versos entre [x0] e [x1] do quadro.
List<Rect> linhasColuna(double x0, double x1) => [
  for (var i = 0; i < 12; i++)
    Rect.fromLTWH(x0, 0.18 + i * 0.045, x1 - x0, 0.016),
];

/// Alimenta o mesmo quadro estável até o analisador decidir.
QualidadeQuadro alimentar(
  AnalisadorRegiao analisador,
  Uint8List quadro,
  EtapaGuiada etapa,
) {
  late QualidadeQuadro qualidade;
  for (var i = 0; i < 8; i++) {
    qualidade = analisador.analisar(quadro, 360, 640, etapa, girar90: false);
  }
  return qualidade;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('detecta as bordas da ficha no quadro ao vivo', () {
    final cantos = detectarCantosQuadro(quadroComFicha(), 640, 480);
    expect(cantos, isNotNull);
    final esperado = [
      const Offset(0.18, 0.12),
      const Offset(0.82, 0.12),
      const Offset(0.82, 0.88),
      const Offset(0.18, 0.88),
    ];
    for (var i = 0; i < 4; i++) {
      expect((cantos![i] - esperado[i]).distance, lessThan(0.07), reason: '$i');
    }
  });

  test('quadro sem ficha não inventa bordas', () {
    final vazio = Uint8List(640 * 480)..fillRange(0, 640 * 480, 60);
    expect(detectarCantosQuadro(vazio, 640, 480), isNull);
    expect(detectarCantosQuadro(Uint8List(10), 640, 480), isNull);
  });

  test('prévia cobre a tela e a moldura cabe nela', () {
    const tela = Size(390, 844);
    final previa = retanguloPrevia(tela, 3 / 4);
    expect(previa.width, greaterThanOrEqualTo(tela.width));
    expect(previa.height, greaterThanOrEqualTo(tela.height));
    expect(previa.center, const Offset(195, 422));
    final moldura = molduraFicha(tela);
    expect(moldura.left, greaterThan(0));
    expect(moldura.right, lessThan(tela.width));
    expect(moldura.top, greaterThan(0));
    expect(moldura.bottom, lessThan(tela.height));
    // Moldura na razão da ficha de verdade (~1,02), não A4 em pé.
    expect(moldura.width / moldura.height, closeTo(1.02, 0.01));
  });

  testWidgets('câmera do Dabar: moldura, bordas e captura dentro do app', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    ResultadoCameraFicha? resultado;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Center(
            child: ElevatedButton(
              onPressed: () async {
                resultado = await Navigator.of(context)
                    .push<ResultadoCameraFicha>(
                      MaterialPageRoute<ResultadoCameraFicha>(
                        builder: (_) => CameraFichaScreen(
                          previaTeste: Container(
                            color: const Color(0xFF3A3358),
                          ),
                          cantosTeste: const [
                            Offset(0.18, 0.14),
                            Offset(0.82, 0.14),
                            Offset(0.82, 0.86),
                            Offset(0.18, 0.86),
                          ],
                          capturarTeste: () async =>
                              Uint8List.fromList([1, 2, 3]),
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
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('Escaneando a ficha'), findsOneWidget);
    expect(find.text('Procurando a ficha'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Reserva manual discreta embaixo, sem sair do app.
    await tester.tapAt(const Offset(195, 844 - 26 - 29));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(resultado?.bytesFoto, [1, 2, 3]);
    expect(resultado?.cantos, isNotNull);
    expect(resultado?.usarGaleria, isFalse);
  });

  test('analisador aprova só depois de quadros estáveis e nítidos', () {
    final analisador = AnalisadorEscaneamento();
    final quadro = quadroComFicha();
    QualidadeQuadro? qualidade;
    for (var i = 0; i < 5; i++) {
      qualidade = analisador.analisar(quadro, 640, 480);
      expect(qualidade.pronto, isFalse, reason: 'quadro $i');
      expect(qualidade.cantos, isNotNull);
      expect(qualidade.area, greaterThan(0.35));
      expect(qualidade.nitidez, greaterThan(0.4));
    }
    expect(qualidade!.estado, EstadoEscaneamento.quase);
    expect(qualidade.mensagem, 'Quase…');
    expect(qualidade.progresso, greaterThan(0.5));
    // Sexto quadro bom seguido: reconhecida, verde aceso.
    qualidade = analisador.analisar(quadro, 640, 480);
    qualidade = analisador.analisar(quadro, 640, 480);
    expect(qualidade.pronto, isTrue);
    expect(qualidade.estado, EstadoEscaneamento.escaneando);
    expect(qualidade.progresso, 1);
  });

  test('mexendo, desfocado, escuro ou longe: não reconhece', () {
    // Tremendo: cantos pulando entre quadros.
    final tremendo = AnalisadorEscaneamento();
    for (var i = 0; i < 14; i++) {
      final q = tremendo.analisar(
        quadroComFicha(deslocamento: i.isEven ? 0.035 : -0.035),
        640,
        480,
      );
      expect(q.pronto, isFalse, reason: 'tremendo $i');
    }

    // Sem traço nítido (desfoque): pede foco, nunca aprova.
    final desfocado = AnalisadorEscaneamento();
    QualidadeQuadro? q;
    for (var i = 0; i < 10; i++) {
      q = desfocado.analisar(quadroComFicha(listras: false), 640, 480);
    }
    expect(q!.pronto, isFalse);
    expect(q.mensagem, 'Segura firme para focar');

    // Escuro: pede luz.
    final escuro = AnalisadorEscaneamento();
    q = escuro.analisar(quadroComFicha(papel: 88, tinta: 40), 640, 480);
    q = escuro.analisar(quadroComFicha(papel: 88, tinta: 40), 640, 480);
    expect(q.pronto, isFalse);
    expect(q.mensagem, 'Mais luz na ficha');

    // Longe: ficha pequena no quadro.
    final longe = AnalisadorEscaneamento();
    q = longe.analisar(quadroComFicha(margem: 0.17), 640, 480);
    q = longe.analisar(quadroComFicha(margem: 0.17), 640, 480);
    expect(q.pronto, isFalse);
    expect(q.mensagem, 'Chega mais perto');

    // Ficha enchendo a moldura da tela ocupa ~0,25 do quadro
    // do sensor (prévia cover): não pode pedir "chega mais
    // perto" para sempre nem ficar em "procurando".
    final moldura = AnalisadorEscaneamento();
    QualidadeQuadro? qm;
    for (var i = 0; i < 8; i++) {
      qm = moldura.analisar(quadroComFicha(margem: 0.10), 640, 480);
    }
    expect(qm!.area, lessThan(0.26));
    expect(qm.mensagem, isNot('Chega mais perto'));
    expect(qm.pronto, isTrue);

    // Sem ficha: procurando, sequência zerada.
    final perdido = AnalisadorEscaneamento();
    perdido.analisar(quadroComFicha(), 640, 480);
    q = perdido.analisar(
      Uint8List(640 * 480)..fillRange(0, 640 * 480, 60),
      640,
      480,
    );
    expect(q.estado, EstadoEscaneamento.procurando);
    expect(q.cantos, isNull);
    expect(perdido.sequencia, 0);
  });

  testWidgets('sem foto automática: verde indica, botão manual fotografa', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    ResultadoCameraFicha? resultado;
    final quadro = quadroComFicha();
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Center(
            child: ElevatedButton(
              onPressed: () async {
                resultado = await Navigator.of(context)
                    .push<ResultadoCameraFicha>(
                      MaterialPageRoute<ResultadoCameraFicha>(
                        builder: (_) => CameraFichaScreen(
                          previaTeste: Container(
                            color: const Color(0xFF3A3358),
                          ),
                          capturarTeste: () async =>
                              Uint8List.fromList([4, 5, 6]),
                          quadrosTeste: [
                            for (var i = 0; i < 12; i++) (quadro, 640, 480),
                          ],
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
    // Quadros estáveis só acendem o verde: nada de foto sozinha.
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 60));
    }
    expect(find.text('Verde: toca para fotografar'), findsOneWidget);
    expect(resultado, isNull);
    // A foto é manual, no botão focado.
    await tester.tap(find.bySemanticsLabel('Fotografar ficha'));
    for (var i = 0; i < 30 && resultado == null; i++) {
      await tester.pump(const Duration(milliseconds: 60));
    }
    expect(resultado?.bytesFoto, [4, 5, 6]);
    expect(resultado?.cantos, isNotNull);
    expect(tester.takeException(), isNull);
  });

  test('ao vivo com cor: saturação separa papel de tecido claro', () {
    final (luminancia, rgb) = quadroCorTecido();
    final esperado = [
      const Offset(0.18, 0.12),
      const Offset(0.82, 0.12),
      const Offset(0.82, 0.88),
      const Offset(0.18, 0.88),
    ];
    final comCor = detectarCantosQuadro(luminancia, 640, 480, rgb: rgb);
    expect(comCor, isNotNull);
    for (var i = 0; i < 4; i++) {
      expect(
        (comCor![i] - esperado[i]).distance,
        lessThan(0.04),
        reason: 'com cor $i',
      );
    }
    // Sem os planos de cor, o Otsu cola no tecido: ou não acha,
    // ou erra feio — é por isso que a cor manda no fluxo.
    final semCor = detectarCantosQuadro(luminancia, 640, 480);
    final erroSemCor = semCor == null
        ? 1.0
        : [for (var i = 0; i < 4; i++) (semCor[i] - esperado[i]).distance]
              .reduce((a, b) => a > b ? a : b);
    expect(erroSemCor, greaterThan(0.08));

    // E o analisador reconhece (verde) nesse cenário.
    final analisador = AnalisadorEscaneamento();
    QualidadeQuadro? qualidade;
    for (var i = 0; i < 8; i++) {
      qualidade = analisador.analisar(luminancia, 640, 480, rgb: rgb);
    }
    expect(qualidade!.pronto, isTrue);
    expect(qualidade.cantos, isNotNull);
  });

  test('recorte da moldura na foto com prévia transbordando (cover)', () {
    const tela = Size(390, 844);
    // Prévia 3:4 cobrindo a tela: transborda dos dois lados.
    final previa = retanguloPrevia(tela, 3 / 4);
    expect(previa.left, lessThan(0));
    expect(previa.right, greaterThan(tela.width));
    final fracao = EtapaGuiada.colunaEsquerda.molduraFracao;
    final moldura = Rect.fromLTWH(
      fracao.left * tela.width,
      fracao.top * tela.height,
      fracao.width * tela.width,
      fracao.height * tela.height,
    );
    final recorte = recorteMolduraNaFoto(moldura, previa);
    // A moldura ocupa 12%..88% da tela, mas só o miolo da foto:
    // o que transborda da prévia não aparece — nem entra no OCR.
    expect(recorte.left, closeTo(0.266, 0.001));
    expect(recorte.right, closeTo(0.734, 0.001));
    expect(recorte.top, closeTo(0.14, 0.001));
    expect(recorte.bottom, closeTo(0.78, 0.001));
  });

  test('recorte prende em 0..1 e aguenta transbordo vertical', () {
    final preso = recorteMolduraNaFoto(
      const Rect.fromLTWH(-50, -20, 500, 900),
      const Rect.fromLTWH(0, 0, 390, 844),
    );
    expect(preso, const Rect.fromLTRB(0, 0, 1, 1));
    final vertical = recorteMolduraNaFoto(
      const Rect.fromLTWH(100, 100, 200, 200),
      const Rect.fromLTWH(0, -300, 400, 1000),
    );
    expect(vertical.left, closeTo(0.25, 0.0001));
    expect(vertical.right, closeTo(0.75, 0.0001));
    expect(vertical.top, closeTo(0.4, 0.0001));
    expect(vertical.bottom, closeTo(0.6, 0.0001));
    expect(
      recorteMolduraNaFoto(const Rect.fromLTWH(0, 0, 10, 10), Rect.zero),
      Rect.zero,
    );
  });

  test('identidade: coluna única aproximada passa', () {
    final qualidade = alimentar(
      AnalisadorRegiao(),
      quadroRegiao(linhasColuna(0.17, 0.83)),
      EtapaGuiada.colunaEsquerda,
    );
    expect(qualidade.pronto, isTrue);
    expect(qualidade.mensagem, 'Verde: toca para fotografar');
    // Linhas de comprimentos variados (verso curto, verso
    // longo) não inventam calha: nada de reprovar coluna boa.
    final irregular = alimentar(
      AnalisadorRegiao(),
      quadroRegiao([
        for (var i = 0; i < 12; i++)
          Rect.fromLTWH(0.17, 0.18 + i * 0.045, i.isEven ? 0.38 : 0.66, 0.016),
      ]),
      EtapaGuiada.colunaDireita,
    );
    expect(irregular.pronto, isTrue);
  });

  test('identidade: duas colunas no quadro reprova e orienta', () {
    // Ficha inteira de longe na moldura da coluna: tinta dos
    // dois lados, calha vazia no meio.
    final duasColunas = quadroRegiao([
      ...linhasColuna(0.16, 0.455),
      ...linhasColuna(0.545, 0.84),
    ]);
    final esquerda = alimentar(
      AnalisadorRegiao(),
      duasColunas,
      EtapaGuiada.colunaEsquerda,
    );
    expect(esquerda.pronto, isFalse);
    expect(esquerda.mensagem, 'Aproxime mais: só a coluna esquerda');
    final direita = alimentar(
      AnalisadorRegiao(),
      duasColunas,
      EtapaGuiada.colunaDireita,
    );
    expect(direita.pronto, isFalse);
    expect(direita.mensagem, 'Aproxime mais: só a coluna direita');
    // Calha estreita (2,5% da largura do quadro) também é
    // duas colunas: a vizinha encostando já contamina.
    final calhaEstreita = alimentar(
      AnalisadorRegiao(),
      quadroRegiao([
        ...linhasColuna(0.16, 0.4875),
        ...linhasColuna(0.5125, 0.84),
      ]),
      EtapaGuiada.colunaEsquerda,
    );
    expect(calhaEstreita.pronto, isFalse);
    expect(calhaEstreita.mensagem, 'Aproxime mais: só a coluna esquerda');
  });

  test('identidade: título e referência passam no cabeçalho', () {
    final qualidade = alimentar(
      AnalisadorRegiao(),
      quadroRegiao(const [
        // Título grande e referência embaixo, resto vazio.
        Rect.fromLTWH(0.22, 0.26, 0.56, 0.045),
        Rect.fromLTWH(0.34, 0.335, 0.32, 0.022),
      ]),
      EtapaGuiada.cabecalho,
    );
    expect(qualidade.pronto, isTrue);
    expect(qualidade.mensagem, 'Verde: toca para fotografar');
  });

  test('identidade: título com versos entrando reprova', () {
    final qualidade = alimentar(
      AnalisadorRegiao(),
      quadroRegiao([
        const Rect.fromLTWH(0.22, 0.225, 0.56, 0.04),
        const Rect.fromLTWH(0.34, 0.28, 0.32, 0.02),
        // Versos das duas colunas enchendo a moldura.
        for (var i = 0; i < 7; i++) ...[
          Rect.fromLTWH(0.10, 0.32 + i * 0.032, 0.36, 0.014),
          Rect.fromLTWH(0.54, 0.32 + i * 0.032, 0.36, 0.014),
        ],
      ]),
      EtapaGuiada.cabecalho,
    );
    expect(qualidade.pronto, isFalse);
    expect(qualidade.mensagem, 'Aproxime só do título, sem os versos');
  });

  testWidgets('conferir recebe o recorte e repetir não tem teto', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final recortes = <Rect?>[];
    await tester.pumpWidget(
      MaterialApp(
        home: CameraFichaScreen(
          previaTeste: Container(color: const Color(0xFF3A3428)),
          etapasGuiadas: EtapaGuiada.values,
          capturarTeste: () async => Uint8List.fromList([1]),
          etapaTeste: EtapaGuiada.colunaEsquerda,
          conferirEtapa: (etapa, bytes, cantos, {recorte}) async {
            recortes.add(recorte);
            return const DecisaoEtapa(
              repetir: true,
              mensagem: 'Repasse a coluna',
            );
          },
        ),
      ),
    );
    await tester.pump();
    // Quatro capturas pedindo repasse: continua na mesma etapa
    // (antes, na terceira aceitava sem clareza e avançava).
    for (var i = 0; i < 4; i++) {
      await tester.tapAt(const Offset(195, 844 - 26 - 29));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(recortes, hasLength(4));
    expect(find.text('3/4 · Coluna esquerda'), findsOneWidget);
    // Recorte da moldura na foto: prévia de teste 9:16
    // transborda dos lados, então a moldura é o miolo da foto.
    for (final recorte in recortes) {
      expect(recorte, isNotNull);
      expect(recorte!.left, closeTo(0.188, 0.001));
      expect(recorte.right, closeTo(0.812, 0.001));
      expect(recorte.top, closeTo(0.14, 0.001));
      expect(recorte.bottom, closeTo(0.78, 0.001));
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('ficha inteira confere sem recorte e avança', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final recortes = <Rect?>[];
    await tester.pumpWidget(
      MaterialApp(
        home: CameraFichaScreen(
          previaTeste: Container(color: const Color(0xFF3A3428)),
          etapasGuiadas: EtapaGuiada.values,
          capturarTeste: () async => Uint8List.fromList([1]),
          etapaTeste: EtapaGuiada.fichaInteira,
          conferirEtapa: (etapa, bytes, cantos, {recorte}) async {
            recortes.add(recorte);
            return const DecisaoEtapa(repetir: false, mensagem: 'Guardei');
          },
        ),
      ),
    );
    await tester.pump();
    await tester.tapAt(const Offset(195, 844 - 26 - 29));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(recortes, [null]);
    expect(find.text('2/4 · Cabeçalho'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('selo verde de clareza só a partir de 0,80', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: CameraFichaScreen(
          previaTeste: Container(color: const Color(0xFF3A3428)),
          etapasGuiadas: EtapaGuiada.values,
          etapaTeste: EtapaGuiada.colunaEsquerda,
          clarezasTeste: const {
            EtapaGuiada.cabecalho: 0.77,
            EtapaGuiada.colunaEsquerda: 0.80,
          },
          conferirEtapa: (etapa, bytes, cantos, {recorte}) async =>
              const DecisaoEtapa(repetir: false, mensagem: 'Guardei'),
        ),
      ),
    );
    await tester.pump();
    // 0,80 ganha o selo; 0,77 (antes verde) fica sem; a que
    // falta coletar continua na ampulheta.
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(find.byIcon(Icons.visibility_off), findsOneWidget);
    expect(find.byIcon(Icons.hourglass_empty), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('identidade: coluna na sombra aprova (papel relativo à luz)', () {
    // Papel mediano ~129 na metade sombreada da ficha real:
    // com limiar fixo "papel > 150" a coluna nunca enchia a
    // moldura e a captura automática nunca disparava.
    const largura = 360;
    const altura = 640;
    final quadro = Uint8List(largura * altura)
      ..fillRange(0, largura * altura, 132);
    for (final faixa in linhasColuna(0.17, 0.83)) {
      final x0 = (faixa.left * largura).round();
      final x1 = (faixa.right * largura).round();
      final y0 = (faixa.top * altura).round();
      final y1 = (faixa.bottom * altura).round();
      for (var y = y0; y < y1; y++) {
        for (var x = x0; x < x1; x++) {
          if (x % 9 < 6) quadro[y * largura + x] = 42;
        }
      }
    }
    final qualidade = alimentar(
      AnalisadorRegiao(),
      quadro,
      EtapaGuiada.colunaDireita,
    );
    expect(qualidade.pronto, isTrue, reason: qualidade.mensagem);
  });
}
