// ignore_for_file: invalid_use_of_visible_for_testing_member
// Prints: tom configurável + braçadeira, toque para expandir
// com zoom e transcrita agrupada por cor. Ficha sintética.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:shema/cantos_caminho.dart';
import 'package:shema/ficha_canto.dart';
import 'package:shema/screens.dart';
import 'package:shema/store.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shema/theme.dart';

const _digital = FichaDigital(
  titulo: 'CANTO DE TESTE',
  referencia: '(Sl 1, 1-6)',
  colunas: [
    [
      BlocoDigital(
        indicacao: 'S.',
        linhas: [
          LinhaDigital(
            texto: 'Feliz o homem que não segue o conselho dos ímpios,',
            acordes: [
              AcordeDigital(texto: 'Lá-'),
              AcordeDigital(texto: 'Mi7', posicao: .62),
            ],
          ),
          LinhaDigital(
            texto: 'nem se detém no caminho dos pecadores,',
            acordes: [
              AcordeDigital(texto: 'Lá-'),
              AcordeDigital(texto: 'Mi7', posicao: .05),
              AcordeDigital(texto: 'Ré-', posicao: .1),
            ],
          ),
        ],
      ),
      BlocoDigital(
        indicacao: 'S.',
        linhas: [
          LinhaDigital(
            texto: 'mas se compraz na lei do Senhor',
            acordes: [AcordeDigital(texto: 'Ré-')],
          ),
          LinhaDigital(
            texto: 'e nela medita dia e noite.',
            acordes: [
              AcordeDigital(texto: 'Mi7'),
              AcordeDigital(texto: 'Lá-', posicao: .55),
            ],
          ),
        ],
      ),
      BlocoDigital(
        indicacao: 'A.',
        linhas: [
          LinhaDigital(
            texto: 'FELIZ O HOMEM QUE CONFIA NO SENHOR,',
            destaque: true,
            acordes: [AcordeDigital(texto: 'Dó')],
          ),
          LinhaDigital(
            texto: 'COMO ÁRVORE PLANTADA JUNTO ÀS ÁGUAS.',
            destaque: true,
            acordes: [AcordeDigital(texto: 'Sol')],
          ),
        ],
      ),
      BlocoDigital(
        indicacao: 'A.',
        linhas: [
          LinhaDigital(
            texto: 'QUE DÁ O SEU FRUTO NO TEMPO CERTO,',
            destaque: true,
          ),
          LinhaDigital(
            texto: 'E CUJAS FOLHAS NÃO MURCHAM JAMAIS.',
            destaque: true,
          ),
        ],
      ),
      BlocoDigital(
        indicacao: 'S.',
        linhas: [
          LinhaDigital(
            texto: 'Tudo o que ele faz prospera,',
            acordes: [AcordeDigital(texto: 'Lá-')],
          ),
          LinhaDigital(
            texto: 'porque o Senhor guarda o seu caminho.',
            acordes: [AcordeDigital(texto: 'Mi7')],
          ),
        ],
      ),
    ],
  ],
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    const dirFontes =
        '/home/hatch/workspace/flutter-sdk/bin/cache/artifacts/material_fonts';
    final roboto = FontLoader('Roboto')
      ..addFont(
        Future.value(
          ByteData.sublistView(
            await File('$dirFontes/Roboto-Regular.ttf').readAsBytes(),
          ),
        ),
      )
      ..addFont(
        Future.value(
          ByteData.sublistView(
            await File('$dirFontes/Roboto-Bold.ttf').readAsBytes(),
          ),
        ),
      );
    await roboto.load();
    final serif = FontLoader('ShemaSerif')
      ..addFont(
        Future.value(
          ByteData.sublistView(
            await File(
              '/home/hatch/workspace/shema/assets/fontes/NotoSerif-Bold.ttf',
            ).readAsBytes(),
          ),
        ),
      );
    await serif.load();
  });

  testWidgets('prints tom, braçadeira, zoom e transcrita agrupada', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final chave = GlobalKey();
    final dir = Directory(
      '/home/hatch/workspace/shema-apk/prints-ficha-tom-zoom',
    )..createSync(recursive: true);
    final base = Directory.systemTemp.createTempSync('prints_ficha_tom');
    addTearDown(() => base.deleteSync(recursive: true));

    Future<void> capturar(String nome) async {
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 80));
      }
      expect(tester.takeException(), isNull, reason: nome);
      final boundary =
          chave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final futuro = boundary.toImage(pixelRatio: 2);
      await tester.runAsync(() async {
        final imagem = await futuro;
        final bytes = await imagem.toByteData(format: ui.ImageByteFormat.png);
        await File('${dir.path}/$nome.png')
            .writeAsBytes(bytes!.buffer.asUint8List());
      });
    }

    // Foto sintética da ficha: papel com linhas e notas vermelhas.
    final foto = img.Image(width: 700, height: 700);
    img.fill(foto, color: img.ColorRgb8(246, 241, 226));
    for (var i = 0; i < 16; i++) {
      final y = 120 + i * 34;
      img.fillRect(
        foto,
        x1: 70,
        y1: y,
        x2: 70 + 380 + (i % 4) * 45,
        y2: y + 9,
        color: img.ColorRgb8(60, 52, 44),
      );
      if (i % 2 == 0) {
        img.fillRect(
          foto,
          x1: 70,
          y1: y - 18,
          x2: 112,
          y2: y - 8,
          color: img.ColorRgb8(190, 40, 40),
        );
      }
    }
    final ficha = FichaGuardada(
      imagemBytes: Uint8List.fromList(img.encodeJpg(foto)),
      texto: transcricaoDaFichaDigital(_digital),
      digital: _digital,
    );

    await tester.pumpWidget(
      RepaintBoundary(
        key: chave,
        child: MaterialApp(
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
                topo: const Cabecalho(titulo: 'Canto de teste'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('Digital'));
    await tester.pumpAndSettle();
    await capturar('01-digital-original');

    await tester.tap(find.bySemanticsLabel('Tom e braçadeira'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 7; i++) {
      await tester.tap(find.bySemanticsLabel('Subir o tom'));
      await tester.pump();
    }
    await tester.tap(find.text('2ª'));
    await tester.pump();
    await capturar('02-modal-tom-bracadeira');

    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await capturar('03-digital-mi-bracadeira');

    await tester.tap(
      find.byWidgetPredicate(
        (w) => w is Semantics && w.properties.label == 'Expandir ficha digital',
      ),
    );
    await tester.pumpAndSettle();
    await capturar('04-digital-expandida');
    await tester.tap(find.bySemanticsLabel('Fechar ficha expandida'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Transcrita'));
    await tester.pumpAndSettle();
    await capturar('05-transcrita-agrupada');

    await tester.tap(find.text('Escaneada'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Expandir ficha escaneada'));
    await tester.pumpAndSettle();
    await capturar('06-escaneada-expandida');
  });

  testWidgets('prints escaneamento sem escolher canto antes', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final chave = GlobalKey();
    final dir = Directory(
      '/home/hatch/workspace/shema-apk/prints-ficha-tom-zoom',
    )..createSync(recursive: true);
    final base = Directory.systemTemp.createTempSync('prints_ficha_scan');
    addTearDown(() => base.deleteSync(recursive: true));

    Future<void> capturar(String nome) async {
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 80));
      }
      expect(tester.takeException(), isNull, reason: nome);
      final boundary =
          chave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final futuro = boundary.toImage(pixelRatio: 2);
      await tester.runAsync(() async {
        final imagem = await futuro;
        final bytes = await imagem.toByteData(format: ui.ImageByteFormat.png);
        await File('${dir.path}/$nome.png')
            .writeAsBytes(bytes!.buffer.asUint8List());
      });
    }

    final foto = img.Image(width: 700, height: 700);
    img.fill(foto, color: img.ColorRgb8(96, 84, 72));
    img.fillRect(
      foto,
      x1: 110,
      y1: 90,
      x2: 600,
      y2: 620,
      color: img.ColorRgb8(246, 241, 226),
    );
    for (var i = 0; i < 12; i++) {
      final y = 170 + i * 36;
      img.fillRect(
        foto,
        x1: 150,
        y1: y,
        x2: 150 + 300 + (i % 3) * 40,
        y2: y + 9,
        color: img.ColorRgb8(60, 52, 44),
      );
    }
    final bytes = Uint8List.fromList(img.encodeJpg(foto));

    await tester.pumpWidget(
      RepaintBoundary(
        key: chave,
        child: MaterialApp(
          theme: shemaTheme(),
          home: EscanearFichaQualquerScreen(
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
                const ResultadoIaFicha(digital: _digital, poema: 'versos'),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Escanear'));
    await tester.pumpAndSettle();
    await capturar('07-ajusta-canto-1-zoom');
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('Próximo canto'));
      await tester.pumpAndSettle();
    }
    await capturar('07b-ajusta-canto-4-zoom');
    await tester.tap(find.text('Tratar a ficha'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(seconds: 3)),
    );
    await tester.pumpAndSettle();
    await capturar('08-antes-reconstruir-reajustar');
    await tester.tap(find.text('Reconstruir e reconhecer'));
    await tester.pumpAndSettle();
    await capturar('09-reconhecido-trocar-depois');
  });

  testWidgets('print preparação: só o + redondo no canto', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final store = ShemaStore();
    await store.carregar();
    final chave = GlobalKey();
    final dir = Directory(
      '/home/hatch/workspace/shema-apk/prints-ficha-tom-zoom',
    )..createSync(recursive: true);
    await tester.pumpWidget(
      RepaintBoundary(
        key: chave,
        child: MaterialApp(
          theme: shemaTheme(),
          home: PreparacaoScreen(store: store),
        ),
      ),
    );
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 80));
    }
    expect(tester.takeException(), isNull);
    final boundary =
        chave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final futuro = boundary.toImage(pixelRatio: 2);
    await tester.runAsync(() async {
      final imagem = await futuro;
      final bytes = await imagem.toByteData(format: ui.ImageByteFormat.png);
      await File('${dir.path}/10-preparacao-botao-mais.png')
          .writeAsBytes(bytes!.buffer.asUint8List());
    });
  });
}
