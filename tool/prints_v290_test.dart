// Prints da 2.9.0: escaneamento simples da ficha inteira,
// foto tratada guardada, sem etapas por coluna.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:shema/camera_ficha.dart';
import 'package:shema/cantos_caminho.dart';
import 'package:shema/ficha_canto.dart';
import 'package:shema/theme.dart';

Future<void> _fontes() async {
  const dir =
      '/home/hatch/workspace/flutter-sdk/bin/cache/artifacts/material_fonts';
  final familias = <String, List<String>>{
    'Roboto': [
      '$dir/Roboto-Regular.ttf',
      '$dir/Roboto-Medium.ttf',
      '$dir/Roboto-Bold.ttf',
      '$dir/Roboto-Black.ttf',
    ],
    'MaterialIcons': ['$dir/MaterialIcons-Regular.otf'],
    'ShemaSerif': [
      'assets/fontes/NotoSerif-Bold.ttf',
      'assets/fontes/NotoSerif-BoldItalic.ttf',
    ],
  };
  for (final e in familias.entries) {
    final loader = FontLoader(e.key);
    var alguma = false;
    for (final caminho in e.value) {
      final f = File(caminho);
      if (!f.existsSync()) continue;
      loader.addFont(Future.value(ByteData.sublistView(await f.readAsBytes())));
      alguma = true;
    }
    if (alguma) await loader.load();
  }
}

Uint8List _foto() {
  final foto = img.Image(width: 900, height: 1100);
  img.fill(foto, color: img.ColorRgb8(74, 42, 52));
  img.fillPolygon(
    foto,
    vertices: [
      img.Point(105, 105),
      img.Point(800, 150),
      img.Point(770, 990),
      img.Point(80, 940),
    ],
    color: img.ColorRgb8(238, 228, 211),
  );
  img.drawString(
    foto,
    'MINHA FICHA',
    font: img.arial48,
    x: 315,
    y: 190,
    color: img.ColorRgb8(165, 28, 35),
  );
  for (var i = 0; i < 9; i++) {
    img.drawString(
      foto,
      'Mi-',
      font: img.arial24,
      x: 155,
      y: 300 + i * 68,
      color: img.ColorRgb8(165, 28, 35),
    );
    img.drawString(
      foto,
      'verso generico ${i + 1}',
      font: img.arial24,
      x: 155,
      y: 330 + i * 68,
      color: img.ColorRgb8(25, 25, 25),
    );
    img.drawString(
      foto,
      'La-',
      font: img.arial24,
      x: 500,
      y: 300 + i * 68,
      color: img.ColorRgb8(165, 28, 35),
    );
    img.drawString(
      foto,
      'outro verso ${i + 1}',
      font: img.arial24,
      x: 500,
      y: 330 + i * 68,
      color: img.ColorRgb8(25, 25, 25),
    );
  }
  return Uint8List.fromList(img.encodeJpg(foto, quality: 94));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(_fontes);

  testWidgets('prints 2.9.0 ficha simples', (tester) async {
    final dir = Directory('/home/hatch/workspace/shema-apk/prints-v290')
      ..createSync(recursive: true);
    final base = Directory.systemTemp.createTempSync('shema-v290-print');
    addTearDown(() => base.deleteSync(recursive: true));
    addTearDown(tester.view.reset);
    const canto = CantoCaminho(
      nome: 'Shemá Israel',
      etapa: 'Pré-catecumenato',
      cor: 'Branco',
    );
    final chave = GlobalKey();

    void aparelho(Size tamanho) {
      tester.view.physicalSize = tamanho;
      tester.view.devicePixelRatio = 1;
      final deitado = tamanho.width > tamanho.height;
      final inset = deitado
          ? const FakeViewPadding(top: 24, left: 48, right: 48)
          : const FakeViewPadding(top: 28, bottom: 48);
      tester.view.padding = inset;
      tester.view.viewPadding = inset;
    }

    Future<void> foto(String nome) async {
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 90));
      }
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 900)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump();
      var fronteira =
          chave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      for (var i = 0; i < 30 && fronteira.debugNeedsPaint; i++) {
        await tester.pump(const Duration(milliseconds: 50));
        fronteira =
            chave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      }
      final futuro = fronteira.toImage(pixelRatio: 2);
      await tester.runAsync(() async {
        final imagem = await futuro;
        final bytes = await imagem.toByteData(format: ui.ImageByteFormat.png);
        File('${dir.path}/$nome').writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }

    Future<void> espera(String texto) async {
      for (var i = 0; i < 60; i++) {
        if (find.text(texto).evaluate().isNotEmpty) return;
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 200)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
      fail('não apareceu: $texto');
    }

    aparelho(const Size(390, 844));
    await tester.runAsync(() async {
      await tester.pumpWidget(
        MaterialApp(
          theme: shemaTheme(),
          builder: (context, child) =>
              RepaintBoundary(key: chave, child: child),
          home: FichaCantoScreen(
            canto: canto,
            base: base,
            seletorFoto: (_) async => _foto(),
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pump();
    await foto('01-escanear.png');
    await tester.tap(find.text('Escanear'));
    await espera('Ajusta os cantos');
    await foto('02-ajustar-cantos.png');
    await tester.tap(find.text('Tratar a ficha'));
    await espera('Confere a ficha');
    await foto('03-confere-ficha-tratada.png');
    aparelho(const Size(844, 390));
    await foto('04-confere-deitado.png');
    aparelho(const Size(390, 844));
    await tester.tap(find.text('Salvar minha ficha'));
    await espera('Escanear de novo');
    await foto('05-ficha-guardada.png');
    expect(find.text('Ler o texto'), findsNothing);
    expect(find.text('Editar ficha'), findsNothing);
    expect(tester.takeException(), isNull);

    // Câmera de uma captura só, sem selos de coluna.
    aparelho(const Size(390, 844));
    await tester.pumpWidget(
      MaterialApp(
        theme: shemaTheme(),
        builder: (context, child) => RepaintBoundary(key: chave, child: child),
        home: CameraFichaScreen(
          previaTeste: Image.memory(_foto(), fit: BoxFit.cover),
          cantosTeste: const [
            Offset(0.12, 0.12),
            Offset(0.88, 0.15),
            Offset(0.85, 0.88),
            Offset(0.10, 0.85),
          ],
        ),
      ),
    );
    await foto('06-camera-ficha-inteira.png');
    expect(find.textContaining('coluna'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
