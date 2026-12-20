// Prints da 2.3.0: ficha digital redesenhada em código, com
// título, referência, página, duas colunas, S./A. e notas
// vermelhas nas posições. Texto genérico, nenhuma letra real.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shema/cantos_caminho.dart';
import 'package:shema/ficha_canto.dart';
import 'package:shema/theme.dart';
import 'package:image/image.dart' as img;

FichaDigital _fichaSintetica() {
  LinhaDigital verso(
    String texto, {
    List<AcordeDigital> acordes = const [],
    bool destaque = false,
  }) => LinhaDigital(texto: texto, acordes: acordes, destaque: destaque);
  return FichaDigital(
    titulo: 'CANTO DE TESTE',
    referencia: '(Ap 5, 6-14)',
    pagina: '23',
    colunas: [
      [
        BlocoDigital(
          indicacao: 'S.',
          linhas: [
            verso(
              'Louvai ao Senhor,',
              acordes: const [
                AcordeDigital(texto: 'Mi-'),
                AcordeDigital(texto: 'La-', posicao: 0.58),
              ],
            ),
            verso(
              'louvai do alto do céu,',
              acordes: const [AcordeDigital(texto: 'Do')],
            ),
            verso(
              'louvai com alegria',
              acordes: const [
                AcordeDigital(texto: 'La-'),
                AcordeDigital(texto: 'Si7', posicao: 0.66),
              ],
            ),
            verso(
              'e com todo o coração.',
              acordes: const [AcordeDigital(texto: 'Mi-')],
            ),
          ],
        ),
        BlocoDigital(
          indicacao: 'A.',
          linhas: [
            verso(
              'QUE ALEGRIA, IRMÃOS!',
              destaque: true,
              acordes: const [AcordeDigital(texto: 'Mi-')],
            ),
            verso(
              'CANTAI COM ALEGRIA,',
              destaque: true,
              acordes: const [AcordeDigital(texto: 'Do')],
            ),
            verso(
              'CANTAI UM CANTO NOVO.',
              destaque: true,
              acordes: const [
                AcordeDigital(texto: 'La-'),
                AcordeDigital(texto: 'Mi-', posicao: 0.7),
              ],
            ),
          ],
        ),
        BlocoDigital(
          indicacao: 'S.',
          linhas: [
            verso(
              'Ele é bom e fiel,',
              acordes: const [AcordeDigital(texto: 'Mi-')],
            ),
            verso(
              'sua palavra permanece,',
              acordes: const [AcordeDigital(texto: 'La-')],
            ),
            verso(
              'para sempre, amém.',
              acordes: const [
                AcordeDigital(texto: 'Do'),
                AcordeDigital(texto: 'Si7', posicao: 0.62),
              ],
            ),
          ],
        ),
      ],
      [
        BlocoDigital(
          indicacao: 'A.',
          linhas: [
            verso(
              'QUE ALEGRIA, IRMÃOS! ...',
              destaque: true,
              acordes: const [AcordeDigital(texto: 'Mi-')],
            ),
          ],
        ),
        BlocoDigital(
          indicacao: 'S.',
          linhas: [
            verso(
              'Um canto novo se ouve,',
              acordes: const [AcordeDigital(texto: 'Mi-')],
            ),
            verso(
              'na casa e no caminho,',
              acordes: const [AcordeDigital(texto: 'La-')],
            ),
            verso(
              'de manhã até a noite,',
              acordes: const [AcordeDigital(texto: 'Do')],
            ),
            verso(
              'porque ele é bom.',
              acordes: const [AcordeDigital(texto: 'Si7', posicao: 0.55)],
            ),
          ],
        ),
        BlocoDigital(
          indicacao: 'A.',
          linhas: [
            verso(
              'QUE ALEGRIA, IRMÃOS! ...',
              destaque: true,
              acordes: const [AcordeDigital(texto: 'Mi-')],
            ),
          ],
        ),
        BlocoDigital(
          indicacao: 'S.',
          linhas: [
            verso(
              'E todos respondem juntos,',
              acordes: const [AcordeDigital(texto: 'La-')],
            ),
            verso(
              'com palmas e com festa,',
              acordes: const [AcordeDigital(texto: 'Do')],
            ),
            verso(
              'o canto da vitória.',
              acordes: const [AcordeDigital(texto: 'Mi-', posicao: 0.6)],
            ),
          ],
        ),
      ],
    ],
  );
}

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
      )
      ..addFont(
        Future.value(
          ByteData.sublistView(
            await File(
              '/home/hatch/workspace/shema/assets/fontes/NotoSerif-BoldItalic.ttf',
            ).readAsBytes(),
          ),
        ),
      );
    await serif.load();
  });

  testWidgets('prints ficha digital redesenhada', (tester) async {
    final ficha = _fichaSintetica();
    final base = Directory.systemTemp.createTempSync('shema-print-digital');
    addTearDown(() => base.deleteSync(recursive: true));
    const canto = CantoCaminho(
      nome: 'Canto de Teste',
      etapa: 'Pré-catecumenato',
      cor: 'Branco',
    );
    await tester.runAsync(
      () => guardarFicha(
        canto.nome,
        null,
        transcricaoDaFichaDigital(ficha),
        base,
        ficha,
      ),
    );
    final chave = GlobalKey();
    final dir = Directory('/home/hatch/workspace/shema-apk/prints-v230')
      ..createSync(recursive: true);

    Future<void> capturar(String nome) async {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 500)),
      );
      for (var i = 0; i < 8; i++) {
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

    Future<void> montar(Size tamanho) async {
      tester.view.physicalSize = tamanho;
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(
        MaterialApp(
          theme: shemaTheme(),
          builder: (context, child) =>
              RepaintBoundary(key: chave, child: child),
          home: FichaCantoScreen(canto: canto, base: base),
        ),
      );
      for (var i = 0; i < 30; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
        await tester.pump();
        if (find.text('CANTO DE TESTE').evaluate().isNotEmpty) break;
      }
    }

    await montar(const Size(390, 844));
    expect(find.text('CANTO DE TESTE'), findsOneWidget);
    expect(find.text('Editar ficha'), findsOneWidget);
    await capturar('01-ficha-digital');

    await montar(const Size(844, 390));
    await capturar('02-ficha-digital-deitado');

    await montar(const Size(390, 844));
    await tester.tap(find.text('Editar ficha'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 80));
    }
    expect(find.textContaining('[Mi-]'), findsWidgets);
    await capturar('03-editor-ficha-digital');

    // Revisão antes de guardar: digital redesenhada, foto só
    // para comparar, poema editável embaixo.
    final foto = img.Image(width: 800, height: 800);
    img.fill(foto, color: img.ColorRgb8(245, 240, 225));
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        theme: shemaTheme(),
        builder: (context, child) => RepaintBoundary(key: chave, child: child),
        home: FichaCantoScreen(
          canto: canto,
          base: Directory.systemTemp.createTempSync('shema-print-revisao'),
          seletorFoto: (_) async =>
              Uint8List.fromList(img.encodeJpg(foto, quality: 92)),
          analisador: (_) async => ResultadoAnaliseFicha(
            digital: ficha,
            transcricao: transcricaoDaFichaDigital(ficha),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Escanear'));
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
      if (find.text('Analisar a ficha').evaluate().isNotEmpty) break;
    }
    await tester.tap(find.text('Analisar a ficha'));
    for (var i = 0; i < 30; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
      if (find.text('Confere a ficha').evaluate().isNotEmpty &&
          find.text('Ver foto').evaluate().isNotEmpty) {
        break;
      }
    }
    expect(find.text('Confere a ficha'), findsOneWidget);
    expect(find.text('Salvar minha ficha'), findsOneWidget);
    await capturar('04-revisao-ficha-digital');
    addTearDown(tester.view.reset);
  });
}
