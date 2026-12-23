import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:shema/cantos_caminho.dart';
import 'package:shema/ficha_canto.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Foto sintética: ficha branca inclinada sobre fundo escuro.
Uint8List fotoSintetica() {
  final foto = img.Image(width: 800, height: 1000);
  img.fill(foto, color: img.ColorRgb8(40, 36, 60));
  img.fillPolygon(
    foto,
    vertices: [
      img.Point(150, 120),
      img.Point(680, 190),
      img.Point(630, 880),
      img.Point(110, 800),
    ],
    color: img.ColorRgb8(245, 240, 225),
  );
  img.drawString(
    foto,
    'CANTO DE TESTE',
    font: img.arial48,
    x: 230,
    y: 380,
    color: img.ColorRgb8(20, 20, 20),
  );
  return Uint8List.fromList(img.encodeJpg(foto, quality: 92));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('slug estável do nome exato', () {
    expect(slugFicha('À vítima pascal'), 'a-vitima-pascal');
    expect(slugFicha('Shemá Israel'), 'shema-israel');
  });

  test('detecta os cantos da ficha inclinada', () {
    final cantos = detectarCantosBytes(fotoSintetica());
    // Cantos verdadeiros normalizados, com folga para o limiar.
    final esperado = [
      const Offset(150 / 800, 120 / 1000),
      const Offset(680 / 800, 190 / 1000),
      const Offset(630 / 800, 880 / 1000),
      const Offset(110 / 800, 800 / 1000),
    ];
    for (var i = 0; i < 4; i++) {
      expect((cantos[i] - esperado[i]).distance, lessThan(0.06), reason: '$i');
    }
  });

  test('recorta no formato da ficha e trata a imagem', () {
    final bytes = fotoSintetica();
    final tratada = processarFicha(bytes, detectarCantosBytes(bytes));
    final imagem = img.decodeImage(tratada)!;
    // Ficha em pé, mais alta que larga, sem o fundo escuro.
    expect(imagem.height, greaterThan(imagem.width));
    final centro = imagem.getPixel(imagem.width ~/ 2, imagem.height * 4 ~/ 5);
    expect(centro.r, greaterThan(200));
  });

  test('guarda, carrega e apaga só no aparelho', () async {
    final base = Directory.systemTemp.createTempSync('shema-ficha');
    addTearDown(() => base.deleteSync(recursive: true));
    expect(await carregarFicha('Shemá Israel', base), isNull);
    await guardarFicha(
      'Shemá Israel',
      Uint8List.fromList([1, 2, 3]),
      'texto da ficha',
      base,
    );
    final ficha = await carregarFicha('Shemá Israel', base);
    expect(ficha?.texto, 'texto da ficha');
    expect(await ficha!.imagem!.exists(), isTrue);
    await apagarFicha('Shemá Israel', base);
    expect(await carregarFicha('Shemá Israel', base), isNull);
  });

  testWidgets('escanear, conferir e guardar a foto tratada da ficha', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final base = Directory.systemTemp.createTempSync('shema-ficha-ui');
    addTearDown(() => base.deleteSync(recursive: true));
    const canto = CantoCaminho(
      nome: 'Shemá Israel',
      etapa: 'Pré-catecumenato',
      cor: 'Branco',
    );
    await tester.runAsync(() async {
      await tester.pumpWidget(
        MaterialApp(
          home: FichaCantoScreen(
            canto: canto,
            base: base,
            seletorFoto: (_) async => fotoSintetica(),
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pump();
    expect(find.text('Escaneia a tua ficha'), findsOneWidget);

    // Espera a tela seguinte aparecer (o CI é mais lento que o local;
    // espera fixa já fez este teste falhar lá).
    Future<void> espera(String texto, {bool contendo = false}) async {
      for (var i = 0; i < 75; i++) {
        final achou =
            (contendo
                ? find.textContaining(texto).evaluate().isNotEmpty
                : find.text(texto).evaluate().isNotEmpty) ||
            find.bySemanticsLabel(texto).evaluate().isNotEmpty;
        if (achou) return;
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 200)),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    // Escanear sai das configurações do canto (método público
    // do painel); a página só mostra versões + Gravar.
    tester
        .state<FichaCantoPainelState>(find.byType(FichaCantoPainel))
        .escanearDeNovo()
        .ignore();
    // Sem recorte automático: ajusta os quatro cantos logo
    // depois de escanear; só depois trata e tenta a IA.
    await espera('Ajusta os cantos · 1/4');
    expect(find.text('Ajusta os cantos · 1/4'), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('Próximo canto'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Tratar a ficha'));
    await espera('Confere a ficha');
    expect(find.text('Confere a ficha'), findsOneWidget);
    expect(find.text('Ajustar cantos'), findsOneWidget);
    expect(find.text('Salvar na página do canto'), findsOneWidget);
    for (final rotulo in [
      'Escanear de novo',
      'Reconstruir com IA',
      'Apagar ficha',
    ]) {
      expect(find.bySemanticsLabel(rotulo), findsOneWidget);
    }
    expect(find.byType(Image), findsWidgets);
    // Nada gravado antes do salvar final.
    expect(
      await tester.runAsync(() => carregarFicha('Shemá Israel', base)),
      isNull,
    );

    await tester.tap(find.text('Salvar na página do canto'));
    await espera('Escaneada');
    // Login único: sem sessão salva, a ficha NÃO pede conta.
    expect(find.text('Conta da IA'), findsNothing);
    expect(find.text('Criar tua conta'), findsNothing);
    // De volta à página: só versões, sem barra de ferramentas.
    expect(find.bySemanticsLabel('Escanear de novo'), findsNothing);
    expect(find.text('Galeria'), findsNothing);
    expect(find.text('Ler o texto'), findsNothing);
    expect(find.byType(Image), findsWidgets);
    final guardada = await tester.runAsync(
      () => carregarFicha('Shemá Israel', base),
    );
    expect(guardada?.imagem, isNotNull);
    expect(guardada?.digital, isNull);
    expect(tester.takeException(), isNull);
  });

  test('reconstrução: papel branco sem sombra, tinta forte, cor viva', () {
    // Recorte com sombra em gradiente: papel claro à esquerda,
    // cinzento à direita; título vermelho e linhas pretas.
    final recorte = img.Image(width: 600, height: 800);
    for (var y = 0; y < 800; y++) {
      for (var x = 0; x < 600; x++) {
        final papel = (245 - 95 * x / 600).round();
        recorte.setPixelRgb(x, y, papel, papel, papel - 8);
      }
    }
    img.fillRect(
      recorte,
      x1: 150,
      y1: 60,
      x2: 450,
      y2: 92,
      color: img.ColorRgb8(190, 30, 30),
    );
    for (var linha = 0; linha < 8; linha++) {
      img.fillRect(
        recorte,
        x1: 60,
        y1: 160 + linha * 70,
        x2: 540,
        y2: 176 + linha * 70,
        color: img.ColorRgb8(35, 35, 35),
      );
    }
    final reconstruida = reconstruirFicha(recorte);
    // Papel branco dos dois lados, mesmo onde havia sombra.
    expect(reconstruida.getPixel(30, 400).r, greaterThan(238));
    expect(reconstruida.getPixel(570, 400).r, greaterThan(238));
    // Tinta preta forte.
    expect(reconstruida.getPixel(300, 168).r, lessThan(70));
    // Título continua vermelho, não vira cinza.
    final titulo = reconstruida.getPixel(300, 76);
    expect(titulo.r, greaterThan(170));
    expect(titulo.g, lessThan(90));
  });

  test('acordes reconhecidos, palavras da letra preservadas', () {
    for (final acorde in [
      'Mi-',
      'La-',
      'Do',
      'Si7',
      'Ré',
      'Sol',
      'Fá#',
      'Dó/Sol',
      'La-7',
      'Mi-7',
      'Sol7',
      'Ré-',
    ]) {
      expect(ehTokenAcorde(acorde), isTrue, reason: acorde);
    }
    expect(ehTokenAcorde('Si7', exigirSufixo: true), isTrue);
    expect(ehTokenAcorde('Do', exigirSufixo: true), isFalse);
    expect(ehTokenAcorde('casa'), isFalse);
    expect(ehTokenAcorde('mim'), isFalse);

    expect(limparLinhaFicha('Mi- La-'), isNull);
    expect(limparLinhaFicha('Do Si7'), isNull);
    expect(limparLinhaFicha('Sol'), isNull);
    expect(limparLinhaFicha('Ré- Fá# Sol7'), isNull);
    // Letra com palavras que parecem acorde: fica inteira.
    expect(limparLinhaFicha('do alto do céu'), 'do alto do céu');
    expect(limparLinhaFicha('de mim para o sol'), 'de mim para o sol');
    expect(limparLinhaFicha('lá lá lá'), 'lá lá lá');
    // Acorde misturado pelo OCR sai, o resto fica.
    expect(limparLinhaFicha('Mi- Louvai do alto'), 'Louvai do alto');
    // Indicação de quem canta sai: só o verso fica.
    expect(limparLinhaFicha('S. Louvai'), 'Louvai');
    expect(limparLinhaFicha('A: Cantai'), 'Cantai');
    expect(limparLinhaFicha('Mi- S. Louvai'), 'Louvai');
    expect(limparLinhaFicha('Do A. Cantai'), 'Cantai');
    expect(limparLinhaFicha('S.Louvai'), 'Louvai');
    expect(limparLinhaFicha('(A.) Cantai'), 'Cantai');
    expect(limparLinhaFicha('S.'), isNull);
    expect(limparLinhaFicha('A.'), isNull);
    // Artigo e abreviatura dentro do verso não são indicação.
    expect(limparLinhaFicha('A luz do Senhor'), 'A luz do Senhor');
    expect(limparLinhaFicha('vem S. Paulo cantar'), 'vem S. Paulo cantar');
    // Indicação depois de frase encerrada vira estrofe nova.
    expect(
      limparLinhaFicha('ele é bom. A. Cantai com alegria'),
      'ele é bom.\n\nCantai com alegria',
    );
  });

  test('transcrição poema: título, referência, versos, duas colunas', () {
    LinhaFichaOcr linha(String texto, double x, double y, double w) =>
        LinhaFichaOcr(texto, caixa: Rect.fromLTWH(x, y, w, 0.03));
    // Estrutura da ficha dele (título, referência, página, S./A.,
    // acordes sobre as linhas, duas colunas) com texto genérico —
    // a letra de verdade fica só no celular dele.
    final linhas = <LinhaFichaOcr>[
      linha('23', 0.90, 0.03, 0.05),
      linha('CANTO DE TESTE', 0.25, 0.04, 0.50),
      linha('(Ap 5, 6-14)', 0.40, 0.095, 0.20),
      // Coluna direita primeiro na lista: a ordem tem de sair da
      // caixa, não da ordem em que o OCR entregou.
      linha('La-', 0.54, 0.16, 0.10),
      linha('A. Cantai um canto novo,', 0.54, 0.20, 0.38),
      linha('Do Si7', 0.54, 0.245, 0.16),
      linha('cantai com alegria,', 0.54, 0.285, 0.34),
      linha('porque ele é bom.', 0.54, 0.33, 0.30),
      linha('Mi- La-', 0.08, 0.16, 0.16),
      linha('S. Louvai ao Senhor,', 0.08, 0.20, 0.38),
      linha('Do Si7', 0.08, 0.245, 0.16),
      linha('louvai do alto do céu,', 0.08, 0.285, 0.38),
      linha('louvai com todo o coração', 0.08, 0.33, 0.38),
      linha('e com toda a alma.', 0.08, 0.375, 0.30),
    ];
    final texto = limparTranscricaoFicha(linhas);
    // Só o poema: cabeçalho, estrofes separadas, sem notas, sem
    // indicações S./A. e sem número de página. Esquerda inteira
    // antes da direita; linha quebrada pela coluna rejuntada.
    expect(
      texto,
      'CANTO DE TESTE\n'
      '(Ap 5, 6-14)\n'
      '\n'
      'Louvai ao Senhor,\n'
      'louvai do alto do céu,\n'
      'louvai com todo o coração\n'
      'e com toda a alma.\n'
      '\n'
      'Cantai um canto novo,\n'
      'cantai com alegria,\n'
      'porque ele é bom.',
    );
  });

  test('transcrição sem caixas mantém a ordem e só os versos', () {
    final texto = limparTranscricaoFicha(const [
      LinhaFichaOcr('CANTO DE TESTE'),
      LinhaFichaOcr('Mateus 1, 18ss; 2, 13s.18'),
      LinhaFichaOcr('Mi-'),
      LinhaFichaOcr('S. Louvai ao Senhor,'),
      LinhaFichaOcr('Do Si7'),
      LinhaFichaOcr('louvai do alto do céu.'),
      LinhaFichaOcr('A. Cantai com alegria,'),
      LinhaFichaOcr('cantai um canto novo.'),
      LinhaFichaOcr('S.'),
      LinhaFichaOcr('Ele é bom e fiel.'),
    ]);
    expect(
      texto,
      'CANTO DE TESTE\n'
      'Mateus 1, 18ss; 2, 13s.18\n'
      '\n'
      'Louvai ao Senhor,\n'
      'louvai do alto do céu.\n'
      '\n'
      'Cantai com alegria,\n'
      'cantai um canto novo.\n'
      '\n'
      'Ele é bom e fiel.',
    );
  });

  test('tecido claro saturado: saturação acha, luminância cola', () {
    // Como a foto real: papel branco dessaturado sobre tecido
    // claro saturado em gradiente, com luminância encostando na
    // do papel — Otsu em luminância cola, a máscara de saturação
    // (V>125, S<0,10) separa. Ficha ~1,02 largura/altura.
    final foto = img.Image(width: 800, height: 950);
    for (var y = 0; y < 950; y++) {
      for (var x = 0; x < 800; x++) {
        final v = 228 + 27 * (x + y) / (800 + 950);
        foto.setPixelRgb(
          x,
          y,
          v.round(),
          (v * 0.90).round(),
          (v * 0.78).round(),
        );
      }
    }
    img.fillRect(
      foto,
      x1: 180,
      y1: 260,
      x2: 620,
      y2: 690,
      color: img.ColorRgb8(242, 240, 236),
    );
    // Título vermelho, acordes vermelho-escuros e texto preto.
    img.fillRect(
      foto,
      x1: 300,
      y1: 285,
      x2: 500,
      y2: 310,
      color: img.ColorRgb8(190, 30, 30),
    );
    for (var linha = 0; linha < 5; linha++) {
      img.fillRect(
        foto,
        x1: 220,
        y1: 350 + linha * 62,
        x2: 360,
        y2: 362 + linha * 62,
        color: img.ColorRgb8(150, 35, 30),
      );
      img.fillRect(
        foto,
        x1: 220,
        y1: 372 + linha * 62,
        x2: 580,
        y2: 388 + linha * 62,
        color: img.ColorRgb8(30, 30, 30),
      );
    }
    final bytes = Uint8List.fromList(img.encodeJpg(foto, quality: 92));
    final esperado = [
      const Offset(180 / 800, 260 / 950),
      const Offset(620 / 800, 260 / 950),
      const Offset(620 / 800, 690 / 950),
      const Offset(180 / 800, 690 / 950),
    ];
    final cantos = detectarCantosBytes(bytes);
    for (var i = 0; i < 4; i++) {
      expect(
        (cantos[i] - esperado[i]).distance,
        lessThan(0.03),
        reason: 'saturação $i',
      );
    }
    // Só luminância, na mesma foto: ou não acha, ou erra feio.
    final decodificada = img.decodeImage(bytes)!;
    final luminancia = Uint8List(decodificada.width * decodificada.height);
    var i = 0;
    for (final pixel in decodificada) {
      luminancia[i++] = (0.299 * pixel.r + 0.587 * pixel.g + 0.114 * pixel.b)
          .round();
    }
    final soLuminancia = detectarCantosLuminancia(
      luminancia,
      decodificada.width,
      decodificada.height,
    );
    final erroLuminancia = identical(soLuminancia, cantosPadrao)
        ? 1.0
        : [for (var j = 0; j < 4; j++) (soLuminancia[j] - esperado[j]).distance]
              .reduce((a, b) => a > b ? a : b);
    expect(erroLuminancia, greaterThan(0.08));
  });

  test(
    'fonte da análise mantém as notas; só o OCR dos versos sai sem elas',
    () {
      final recorte = img.Image(width: 600, height: 800);
      img.fill(recorte, color: img.ColorRgb8(248, 248, 246));
      // Título na faixa do cabeçalho (y < 10% de 800).
      img.fillRect(
        recorte,
        x1: 150,
        y1: 30,
        x2: 450,
        y2: 60,
        color: img.ColorRgb8(190, 30, 30),
      );
      // Acorde vermelho escuro e texto preto logo abaixo.
      img.fillRect(
        recorte,
        x1: 80,
        y1: 300,
        x2: 220,
        y2: 322,
        color: img.ColorRgb8(150, 35, 30),
      );
      img.fillRect(
        recorte,
        x1: 80,
        y1: 340,
        x2: 520,
        y2: 356,
        color: img.ColorRgb8(30, 30, 30),
      );
      // Vermelho bem fraquinho: vermelhidade 14, entre os limiares.
      img.fillRect(
        recorte,
        x1: 400,
        y1: 300,
        x2: 430,
        y2: 322,
        color: img.ColorRgb8(214, 200, 200),
      );

      // Exibição/guardar: título E notas vermelhas ficam.
      final reconstruida = reconstruirFicha(recorte);
      final titulo = reconstruida.getPixel(300, 45);
      expect(titulo.r, greaterThan(170));
      expect(titulo.g, lessThan(90));
      final acorde = reconstruida.getPixel(150, 311);
      expect(acorde.r - acorde.g, greaterThan(80));
      expect(reconstruida.getPixel(300, 348).r, lessThan(70));
      final fraquinhoExibicao = reconstruida.getPixel(415, 311);
      expect(fraquinhoExibicao.r - fraquinhoExibicao.g, greaterThan(8));

      // OCR (limiar 16, dilatação 1): acorde some, fraquinho fica,
      // título fica.
      final paraOcr = removerAcordesImagem(
        recorte,
        limiarVermelhidade: 16,
        dilatacao: 1,
      );
      expect(paraOcr.getPixel(150, 311).r, greaterThan(245));
      final fraquinho = paraOcr.getPixel(415, 311);
      expect(fraquinho.r - fraquinho.g, greaterThan(8));
      expect(paraOcr.getPixel(300, 45).r, greaterThan(170));

      // Dilatação da remoção (só OCR): padrão apaga a 2px do
      // vermelho, a gentil do OCR só a 1px.
      final ponto = img.Image(width: 200, height: 200);
      img.fill(ponto, color: img.ColorRgb8(255, 255, 255));
      ponto.setPixelRgb(100, 150, 180, 30, 30);
      ponto.setPixelRgb(102, 150, 20, 20, 20);
      ponto.setPixelRgb(103, 150, 20, 20, 20);
      final exibicao = removerAcordesImagem(ponto);
      expect(exibicao.getPixel(102, 150).r, greaterThan(245));
      expect(exibicao.getPixel(103, 150).r, lessThan(70));
      final ocr = removerAcordesImagem(
        ponto,
        limiarVermelhidade: 16,
        dilatacao: 1,
      );
      expect(ocr.getPixel(102, 150).r, lessThan(70));

      // Ponta a ponta da fonte: a imagem endireitada mantém a nota
      // vermelha e a versão interna do OCR sai sem ela. A foto não
      // é o que se guarda — quem fica é a ficha digital.
      final processada = processarFichaCompleta(
        Uint8List.fromList(img.encodeJpg(recorte, quality: 95)),
        const [Offset(0, 0), Offset(1, 0), Offset(1, 1), Offset(0, 1)],
      );
      final guardada = img.decodeImage(processada.imagem)!;
      final notaGuardada = guardada.getPixel(
        guardada.width ~/ 4,
        guardada.height * 311 ~/ 800,
      );
      expect(notaGuardada.r - notaGuardada.g, greaterThan(60));
      final ocrImagem = img.decodeImage(processada.imagemOcr)!;
      final notaOcr = ocrImagem.getPixel(
        ocrImagem.width ~/ 4,
        ocrImagem.height * 311 ~/ 800,
      );
      expect(notaOcr.r, greaterThan(235));
      expect(notaOcr.g, greaterThan(235));
    },
  );

  test('análise visual vira ficha digital com notas nas posições', () {
    ElementoVisualFicha el(
      String texto,
      double x,
      double y,
      double w, {
      bool vermelho = false,
    }) => ElementoVisualFicha(
      texto,
      caixa: Rect.fromLTWH(x, y, w, 0.028),
      vermelho: vermelho,
      confianca: 0.9,
    );
    // Estrutura da ficha dele com texto genérico: título e notas
    // vermelhos, referência, página, S./A., refrão em caixa alta
    // e duas colunas fora do meio.
    final digital = analisarElementosFichaDigital(
      [
        el('23', 0.90, 0.03, 0.05),
        el('CANTO', 0.34, 0.04, 0.14, vermelho: true),
        el('DE', 0.49, 0.04, 0.07, vermelho: true),
        el('TESTE', 0.57, 0.04, 0.14, vermelho: true),
        el('(Ap', 0.42, 0.095, 0.06),
        el('5,', 0.49, 0.095, 0.04),
        el('6-14)', 0.54, 0.095, 0.08),
        // Direita primeiro: a ordem sai das caixas.
        el('Mi-', 0.54, 0.16, 0.06, vermelho: true),
        el('A.', 0.54, 0.20, 0.03),
        el('Cantai', 0.58, 0.20, 0.10),
        el('novo,', 0.69, 0.20, 0.08),
        el('Do', 0.54, 0.245, 0.05, vermelho: true),
        el('Si7', 0.78, 0.245, 0.06, vermelho: true),
        el('CANTAI', 0.58, 0.285, 0.12),
        el('COM', 0.71, 0.285, 0.07),
        el('ALEGRIA', 0.79, 0.285, 0.13),
        el('Mi-', 0.08, 0.16, 0.06, vermelho: true),
        el('La-', 0.30, 0.16, 0.06, vermelho: true),
        el('S.', 0.08, 0.20, 0.03),
        el('Louvai', 0.12, 0.20, 0.10),
        el('Senhor,', 0.30, 0.20, 0.11),
        el('Do', 0.08, 0.245, 0.05, vermelho: true),
        el('louvai', 0.12, 0.285, 0.09),
        el('alegria.', 0.22, 0.285, 0.11),
      ],
      divisoria: 0.459,
      tituloFallback: 'Outro nome',
    );
    expect(digital.titulo, 'CANTO DE TESTE');
    expect(digital.referencia, '(Ap 5, 6-14)');
    expect(digital.pagina, '23');
    expect(digital.colunas, hasLength(2));
    final esquerda = digital.colunas[0].single;
    expect(esquerda.indicacao, 'S.');
    expect(esquerda.linhas.first.texto, 'Louvai Senhor,');
    expect(esquerda.linhas.first.acordes.map((a) => a.texto), ['Mi-', 'La-']);
    // La- estava sobre a segunda palavra: âncora no meio do verso.
    expect(esquerda.linhas.first.acordes.last.posicao, greaterThan(0.45));
    expect(esquerda.linhas.last.acordes.single.texto, 'Do');
    final direita = digital.colunas[1].single;
    expect(direita.indicacao, 'A.');
    expect(direita.linhas.last.destaque, isTrue);
    expect(direita.linhas.last.acordes.map((a) => a.texto), ['Do', 'Si7']);
    expect(digital.confianca, closeTo(0.9, 0.001));

    // JSON, revisão estruturada e poema derivado, ida e volta.
    final relida = FichaDigital.fromJsonString(digital.toJsonString())!;
    expect(relida.titulo, digital.titulo);
    expect(relida.colunas[0].single.linhas.first.acordes, hasLength(2));
    final revisao = colunaParaRevisao(digital.colunas[0]);
    expect(revisao, contains('[Mi-]'));
    expect(revisao, contains('S.'));
    final colunaEditada = colunaDaRevisao(revisao);
    expect(colunaEditada.single.indicacao, 'S.');
    expect(colunaEditada.single.linhas.first.texto, 'Louvai Senhor,');
    expect(colunaEditada.single.linhas.first.acordes.map((a) => a.texto), [
      'Mi-',
      'La-',
    ]);
    final poema = transcricaoDaFichaDigital(digital);
    expect(poema, isNot(contains('Mi-')));
    expect(poema, isNot(contains('S. Louvai')));
    expect(poema, startsWith('CANTO DE TESTE\n(Ap 5, 6-14)\n\nLouvai'));

    // Poema editado troca o verso e preserva nota e indicação.
    final corrigida = aplicarTranscricaoEditada(
      digital,
      poema.replaceAll('Louvai Senhor,', 'Louvai ao Senhor,'),
    );
    expect(corrigida.colunas[0].single.linhas.first.texto, 'Louvai ao Senhor,');
    expect(corrigida.colunas[0].single.indicacao, 'S.');
    expect(corrigida.colunas[0].single.linhas.first.acordes, hasLength(2));
  });

  test('isolar vermelho deixa só título e notas para o OCR', () {
    final ficha = img.Image(width: 300, height: 300);
    img.fill(ficha, color: img.ColorRgb8(250, 250, 248));
    img.fillRect(
      ficha,
      x1: 100,
      y1: 30,
      x2: 200,
      y2: 50,
      color: img.ColorRgb8(170, 35, 32),
    );
    img.fillRect(
      ficha,
      x1: 40,
      y1: 120,
      x2: 260,
      y2: 136,
      color: img.ColorRgb8(25, 25, 25),
    );
    final isolada = isolarVermelhoImagem(ficha);
    expect(isolada.getPixel(150, 40).r, lessThan(60));
    expect(isolada.getPixel(150, 128).r, greaterThan(245));
    expect(isolada.getPixel(20, 280).r, greaterThan(245));
  });

  test('digital antiga sem foto carrega; foto nova substitui', () async {
    final base = Directory.systemTemp.createTempSync('shema-digital');
    addTearDown(() => base.deleteSync(recursive: true));
    const digital = FichaDigital(
      titulo: 'CANTO DE TESTE',
      colunas: [
        [
          BlocoDigital(
            indicacao: 'S.',
            linhas: [
              LinhaDigital(
                texto: 'Louvai ao Senhor,',
                acordes: [AcordeDigital(texto: 'Mi-')],
              ),
            ],
          ),
        ],
      ],
    );
    final guardada = await guardarFicha(
      'Canto de Teste',
      null,
      'CANTO DE TESTE\n\nLouvai ao Senhor,',
      base,
      digital,
    );
    expect(guardada.imagem, isNull);
    expect(guardada.digital?.titulo, 'CANTO DE TESTE');
    final pasta = Directory('${base.path}/fichas_canto');
    expect(File('${pasta.path}/canto-de-teste.json').existsSync(), isTrue);
    expect(File('${pasta.path}/canto-de-teste.jpg').existsSync(), isFalse);
    final carregada = await carregarFicha('Canto de Teste', base);
    expect(carregada?.digital?.colunas.single.single.indicacao, 'S.');
    // Foto tratada e reconstrução da IA ficam salvas juntas.
    final foto = await guardarFicha(
      'Canto de Teste',
      Uint8List.fromList([1, 2, 3]),
      '',
      base,
      digital,
    );
    expect(foto.imagem, isNotNull);
    expect(foto.digital?.titulo, 'CANTO DE TESTE');
    expect(File('${pasta.path}/canto-de-teste.jpg').existsSync(), isTrue);
    expect(File('${pasta.path}/canto-de-teste.json').existsSync(), isTrue);
    await apagarFicha('Canto de Teste', base);
    expect(await carregarFicha('Canto de Teste', base), isNull);
    expect(File('${pasta.path}/canto-de-teste.json').existsSync(), isFalse);
  });

  testWidgets('folha digital inteira sem corte em vários tamanhos', (
    tester,
  ) async {
    LinhaDigital verso(int i) => LinhaDigital(
      texto: 'verso genérico número $i da coluna',
      acordes: const [
        AcordeDigital(texto: 'Mi-'),
        AcordeDigital(texto: 'Si7', posicao: 0.62),
      ],
    );
    final ficha = FichaDigital(
      titulo: 'CANTO DE TESTE',
      referencia: '(Ap 5, 6-14)',
      pagina: '23',
      colunas: [
        [
          BlocoDigital(
            indicacao: 'S.',
            linhas: [for (var i = 0; i < 9; i++) verso(i)],
          ),
          BlocoDigital(
            indicacao: 'A.',
            linhas: [for (var i = 9; i < 14; i++) verso(i)],
          ),
        ],
        [
          BlocoDigital(
            indicacao: 'S.',
            linhas: [for (var i = 14; i < 23; i++) verso(i)],
          ),
          BlocoDigital(
            indicacao: 'A.',
            linhas: [for (var i = 23; i < 28; i++) verso(i)],
          ),
        ],
      ],
    );
    for (final tamanho in [
      const Size(390, 844),
      const Size(360, 640),
      const Size(844, 390),
    ]) {
      tester.view.physicalSize = tamanho;
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FichaDigitalView(ficha: ficha, zoom: true),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('CANTO DE TESTE'), findsOneWidget);
      // Número de página não entra na Digital (Cainã, 2026-12-22).
      expect(find.text('23'), findsNothing);
      expect(find.text('Mi-'), findsWidgets);
      expect(tester.takeException(), isNull, reason: '$tamanho');
    }
    addTearDown(tester.view.reset);
  });

  test('divisória no vale fora do meio e fim do cabeçalho', () {
    // Duas colunas com vale de 0,420 a 0,500 (centro 0,460),
    // como na ficha real — não assumir 0,50.
    final ficha = img.Image(width: 1000, height: 1000);
    img.fill(ficha, color: img.ColorRgb8(250, 250, 248));
    img.fillRect(
      ficha,
      x1: 350,
      y1: 40,
      x2: 650,
      y2: 65,
      color: img.ColorRgb8(190, 30, 30),
    );
    img.fillRect(
      ficha,
      x1: 430,
      y1: 85,
      x2: 570,
      y2: 100,
      color: img.ColorRgb8(30, 30, 30),
    );
    for (var linha = 0; linha < 12; linha++) {
      final y = 150 + linha * 62;
      img.fillRect(
        ficha,
        x1: 60,
        y1: y,
        x2: linha.isEven ? 420 : 380,
        y2: y + 18,
        color: img.ColorRgb8(30, 30, 30),
      );
      img.fillRect(
        ficha,
        x1: linha.isEven ? 500 : 520,
        y1: y,
        x2: 940,
        y2: y + 18,
        color: img.ColorRgb8(30, 30, 30),
      );
    }
    final divisoria = detectarDivisoriaColunas(ficha);
    expect(divisoria, isNotNull);
    expect(divisoria!, closeTo(0.46, 0.02));
    final fim = detectarFimCabecalho(ficha);
    expect(fim, isNotNull);
    expect(fim!, inInclusiveRange(0.10, 0.15));

    // Coluna única atravessando a página: sem divisória inventada.
    final umaColuna = img.Image(width: 1000, height: 1000);
    img.fill(umaColuna, color: img.ColorRgb8(250, 250, 248));
    for (var linha = 0; linha < 12; linha++) {
      img.fillRect(
        umaColuna,
        x1: 80,
        y1: 150 + linha * 62,
        x2: 920,
        y2: 168 + linha * 62,
        color: img.ColorRgb8(30, 30, 30),
      );
    }
    expect(detectarDivisoriaColunas(umaColuna), isNull);
  });

  test('ordenação usa a divisória medida, não o meio', () {
    LinhaFichaOcr linha(String texto, double x, double y, double w) =>
        LinhaFichaOcr(texto, caixa: Rect.fromLTWH(x, y, w, 0.03));
    final linhas = <LinhaFichaOcr>[
      linha('CANTO DE TESTE', 0.25, 0.04, 0.50),
      // Linha curta da coluna direita com centro em 0,49: com a
      // divisória real (0,459) é da direita; assumindo 0,50 ela
      // cairia na esquerda, no meio da leitura.
      linha('resposta curta', 0.465, 0.20, 0.05),
      linha('direita um,', 0.50, 0.25, 0.38),
      linha('direita dois.', 0.50, 0.30, 0.38),
      linha('esquerda um,', 0.08, 0.20, 0.34),
      linha('esquerda dois,', 0.08, 0.25, 0.34),
      linha('esquerda três.', 0.08, 0.30, 0.34),
    ];
    final texto = limparTranscricaoFicha(linhas, divisoriaColunas: 0.459);
    expect(
      texto.indexOf('esquerda três'),
      lessThan(texto.indexOf('resposta curta')),
    );
    expect(
      texto.indexOf('resposta curta'),
      lessThan(texto.indexOf('direita um')),
    );
  });

  test('ampliação do OCR até 2x com teto de memória', () {
    final coluna = ampliarParaOcr(img.Image(width: 800, height: 1000));
    expect((coluna.width, coluna.height), (1600, 2000));
    final grande = ampliarParaOcr(img.Image(width: 2000, height: 1600));
    expect(grande.width, 2400);
    expect(grande.height, 1920);
    final enorme = ampliarParaOcr(img.Image(width: 3000, height: 1000));
    expect((enorme.width, enorme.height), (3000, 1000));
  });

  test('recorte preserva a razão da ficha, sem forçar A4', () {
    final foto = img.Image(width: 800, height: 800);
    img.fill(foto, color: img.ColorRgb8(245, 245, 240));
    final recorte = recortarPerspectiva(foto, const [
      Offset(0.10, 0.10),
      Offset(0.7375, 0.10),
      Offset(0.7375, 0.725),
      Offset(0.10, 0.725),
    ]);
    expect(recorte.width / recorte.height, closeTo(1.02, 0.02));
  });
  test('luz quente não apaga os versos junto com as notas', () {
    // Papel sob luz quente como na foto real: RGB ~196,176,161
    // (vermelhidade do papel ~29, acima do limiar fixo antigo).
    final foto = img.Image(width: 400, height: 400);
    img.fill(foto, color: img.ColorRgb8(196, 176, 161));
    // Verso em tinta preta e nota em vermelho escuro.
    img.fillRect(
      foto,
      x1: 40,
      y1: 200,
      x2: 300,
      y2: 214,
      color: img.ColorRgb8(35, 32, 30),
    );
    img.fillRect(
      foto,
      x1: 40,
      y1: 170,
      x2: 90,
      y2: 182,
      color: img.ColorRgb8(140, 35, 30),
    );
    final reconstruida = reconstruirFicha(foto);
    final papel = reconstruida.getPixel(350, 350);
    // Papel neutralizado: canais quase iguais, claro.
    expect((papel.r - papel.g).abs(), lessThan(18));
    expect(papel.r, greaterThan(200));
    final semNotas = removerAcordesImagem(
      reconstruida,
      limiarVermelhidade: 16,
      dilatacao: 1,
    );
    // Tinta preta continua; nota vermelha some.
    expect(semNotas.getPixel(150, 207).r, lessThan(90));
    expect(semNotas.getPixel(60, 176).r, greaterThan(200));
    // E o isolamento do vermelho não vira página preta.
    final soVermelho = isolarVermelhoImagem(reconstruida);
    expect(soVermelho.getPixel(350, 350).r, greaterThan(200));
    expect(soVermelho.getPixel(60, 176).r, lessThan(90));
  });
}
