// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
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
  final foto = img.Image(width: 800, height: 1000);
  img.fill(foto, color: img.ColorRgb8(52, 44, 78));
  img.fillPolygon(
    foto,
    vertices: [
      img.Point(150, 120),
      img.Point(680, 190),
      img.Point(630, 880),
      img.Point(110, 800),
    ],
    color: img.ColorRgb8(246, 241, 226),
  );
  img.drawString(
    foto,
    'MINHA FICHA',
    font: img.arial48,
    x: 250,
    y: 320,
    color: img.ColorRgb8(25, 25, 25),
  );
  img.drawString(
    foto,
    'linha um da ficha',
    font: img.arial24,
    x: 260,
    y: 430,
    color: img.ColorRgb8(25, 25, 25),
  );
  img.drawString(
    foto,
    'linha dois da ficha',
    font: img.arial24,
    x: 260,
    y: 490,
    color: img.ColorRgb8(25, 25, 25),
  );
  return Uint8List.fromList(img.encodeJpg(foto, quality: 92));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(_fontes);

  testWidgets('prints ficha do canto', (tester) async {
    final dir = Directory('/home/hatch/workspace/shema-apk/prints-ficha')
      ..createSync(recursive: true);
    final base = Directory.systemTemp.createTempSync('shema-ficha-print');
    addTearDown(() => base.deleteSync(recursive: true));
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const canto = CantoCaminho(
      nome: 'Shemá Israel',
      etapa: 'Pré-catecumenato',
      cor: 'Branco',
    );

    Future<void> foto(String nome) async {
      await tester.pump(const Duration(milliseconds: 500));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 500)),
      );
      await tester.pump();
      await tester.runAsync(() async {
        final fronteira = tester.renderObject<RenderRepaintBoundary>(
          find.byType(RepaintBoundary).first,
        );
        final imagem = await fronteira.toImage(pixelRatio: 2);
        final bytes = await imagem.toByteData(format: ui.ImageByteFormat.png);
        File('${dir.path}/$nome').writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }

    await tester.runAsync(() async {
      await tester.pumpWidget(
        MaterialApp(
          theme: shemaTheme(),
          home: RepaintBoundary(
            child: FichaCantoScreen(
              canto: canto,
              base: base,
              seletorFoto: (_) async => _foto(),
              transcritor: (_) async =>
                  'MINHA FICHA\nlinha um da ficha\nlinha dois da ficha',
            ),
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pump();
    await foto('01-escanear.png');
    await tester.runAsync(() async {
      await tester.tap(find.text('Fotografar'));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump();
    await foto('02-ajustar-cantos.png');
    await tester.runAsync(() async {
      await tester.tap(find.text('Recortar assim'));
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 400)),
    );
    await tester.pump();
    await foto('03-conferir-texto.png');
    await tester.runAsync(() async {
      await tester.tap(find.text('Salvar minha ficha'));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump();
    await foto('04-ficha-guardada.png');
    await tester.tap(find.text('Ler o texto'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump();
    await foto('05-ler-texto.png');
    expect(tester.takeException(), isNull);
  });
}
