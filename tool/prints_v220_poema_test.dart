// Print do ajuste da 2.2.0: ficha reconstruída COM as notas e
// indicações; a transcrição traz só os versos, como um poema,
// sem notas e sem S./A.
// Ficha sintética com texto genérico — nenhuma letra real.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:shema/ficha_canto.dart';
import 'package:shema/theme.dart';

/// Recorte sintético com sombra: título e acordes vermelhos,
/// letra preta em duas colunas.
img.Image _recorteSintetico() {
  final recorte = img.Image(width: 1000, height: 760);
  for (var y = 0; y < 760; y++) {
    for (var x = 0; x < 1000; x++) {
      final papel = (246 - 70 * x / 1000 - 25 * y / 760).round();
      recorte.setPixelRgb(x, y, papel, papel - 4, papel - 14);
    }
  }
  final vermelho = img.ColorRgb8(165, 35, 32);
  final preto = img.ColorRgb8(28, 28, 28);
  img.drawString(
    recorte,
    'CANTO DE TESTE',
    font: img.arial48,
    x: 300,
    y: 28,
    color: vermelho,
  );
  img.drawString(
    recorte,
    '(Ap 5, 6-14)',
    font: img.arial24,
    x: 420,
    y: 92,
    color: preto,
  );
  const colunas = [
    [
      ('Mi-', 'S. Louvai ao Senhor,'),
      ('La-', 'louvai do alto do ceu,'),
      ('Do        Si7', 'louvai com alegria'),
      ('Mi-', 'e com todo o coracao.'),
    ],
    [
      ('Mi-', 'A. Cantai um canto novo,'),
      ('La-', 'cantai com alegria,'),
      ('Do        Si7', 'porque ele e bom,'),
      ('Mi-', 'porque ele e fiel.'),
    ],
  ];
  for (var c = 0; c < 2; c++) {
    final x = 60 + c * 500;
    for (var i = 0; i < colunas[c].length; i++) {
      final y = 150 + i * 140;
      img.drawString(
        recorte,
        colunas[c][i].$1,
        font: img.arial24,
        x: x,
        y: y,
        color: vermelho,
      );
      img.drawString(
        recorte,
        colunas[c][i].$2,
        font: img.arial24,
        x: x,
        y: y + 42,
        color: preto,
      );
    }
  }
  return recorte;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    const dirFontes =
        '/home/hatch/workspace/flutter-sdk/bin/cache/artifacts/material_fonts';
    final loader = FontLoader('Roboto')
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
    await loader.load();
  });

  testWidgets('print ficha com notas, transcrição só com os versos', (
    tester,
  ) async {
    final recorte = _recorteSintetico();
    final fichaComNotas = reconstruirFicha(recorte);
    LinhaFichaOcr linha(String texto, double x, double y, double w) =>
        LinhaFichaOcr(texto, caixa: Rect.fromLTWH(x, y, w, 0.03));
    final transcricao = limparTranscricaoFicha([
      linha('CANTO DE TESTE', 0.30, 0.04, 0.40),
      linha('(Ap 5, 6-14)', 0.40, 0.10, 0.20),
      linha('Mi-', 0.06, 0.20, 0.08),
      linha('S. Louvai ao Senhor,', 0.06, 0.26, 0.36),
      linha('La-', 0.06, 0.35, 0.08),
      linha('louvai do alto do ceu,', 0.06, 0.41, 0.36),
      linha('Do Si7', 0.06, 0.50, 0.16),
      linha('louvai com alegria', 0.06, 0.56, 0.34),
      linha('Mi-', 0.06, 0.65, 0.08),
      linha('e com todo o coracao.', 0.06, 0.71, 0.36),
      linha('Mi-', 0.56, 0.20, 0.08),
      linha('A. Cantai um canto novo,', 0.56, 0.26, 0.38),
      linha('La-', 0.56, 0.35, 0.08),
      linha('cantai com alegria,', 0.56, 0.41, 0.34),
      linha('Do Si7', 0.56, 0.50, 0.16),
      linha('porque ele e bom,', 0.56, 0.56, 0.32),
      linha('Mi-', 0.56, 0.65, 0.08),
      linha('porque ele e fiel.', 0.56, 0.71, 0.32),
    ]);
    expect(transcricao, isNot(contains('Mi-')));
    expect(transcricao, isNot(contains('Si7')));
    expect(transcricao, isNot(contains('S. Louvai')));
    expect(transcricao, isNot(contains('A. Cantai')));
    expect(transcricao, startsWith('CANTO DE TESTE\n(Ap 5, 6-14)\n\n'));

    final chave = GlobalKey();
    final dir = Directory('/home/hatch/workspace/shema-apk/prints-v220-poema')
      ..createSync(recursive: true);

    Future<void> capturar(String nome) async {
      // Tempo real para o Image.memory decodificar o PNG.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 900)),
      );
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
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

    Widget rotulo(String texto) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
      child: Text(
        texto,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 19,
          fontWeight: FontWeight.w800,
        ),
      ),
    );

    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(
      MaterialApp(
        theme: shemaTheme(),
        builder: (context, child) => RepaintBoundary(key: chave, child: child),
        home: Scaffold(
          backgroundColor: const Color(0xFF14101F),
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                rotulo('Ficha reconstruída — com as notas'),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.memory(
                      Uint8List.fromList(img.encodePng(fichaComNotas)),
                      width: 358,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                rotulo('Transcrição — só os versos'),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    width: 358,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      transcricao,
                      style: const TextStyle(
                        color: Color(0xFF1C1C1C),
                        fontSize: 16,
                        height: 1.45,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await capturar('01-ficha-com-notas-transcricao-poema');
  });
}
