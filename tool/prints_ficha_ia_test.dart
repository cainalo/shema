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
import 'package:shared_preferences/shared_preferences.dart';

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
      '/home/hatch/workspace/shema-ia-ficha/assets/fontes/NotoSerif-Bold.ttf',
      '/home/hatch/workspace/shema-ia-ficha/assets/fontes/NotoSerif-BoldItalic.ttf',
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
  testWidgets('prints ficha IA', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final dir = Directory('/home/hatch/workspace/shema-apk/prints-ficha-ia')
      ..createSync(recursive: true);
    final base = Directory.systemTemp.createTempSync('shema-ficha-ia');
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const canto = CantoCaminho(
      nome: 'Shemá Israel',
      etapa: 'Pré-catecumenato',
      cor: 'Branco',
    );
    const digital = FichaDigital(
      titulo: 'SHEMÁ, ISRAEL',
      referencia: 'Deuteronômio 6, 4-9',
      colunas: [
        [
          BlocoDigital(
            indicacao: 'S.',
            linhas: [
              LinhaDigital(
                texto: 'Escuta, Israel,',
                acordes: [AcordeDigital(texto: 'Mi-')],
              ),
              LinhaDigital(
                texto: 'o Senhor é nosso Deus,',
                acordes: [AcordeDigital(texto: 'La-', posicao: .2)],
              ),
            ],
          ),
          BlocoDigital(
            indicacao: 'A.',
            linhas: [
              LinhaDigital(
                texto: 'Amarás o Senhor, teu Deus,',
                acordes: [AcordeDigital(texto: 'Mi-')],
              ),
              LinhaDigital(texto: 'com todo o teu coração.'),
            ],
          ),
        ],
        [
          BlocoDigital(
            indicacao: 'S.',
            linhas: [
              LinhaDigital(
                texto: 'Estas palavras que hoje te digo',
                acordes: [AcordeDigital(texto: 'Mi-')],
              ),
              LinhaDigital(texto: 'estarão no teu coração.'),
            ],
          ),
        ],
      ],
    );
    Future<void> foto(String nome) async {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 700)),
      );
      await tester.pump(const Duration(milliseconds: 600));
      await tester.runAsync(() async {
        final f = tester.renderObject<RenderRepaintBoundary>(
          find.byType(RepaintBoundary).first,
        );
        final im = await f.toImage(pixelRatio: 2);
        final b = await im.toByteData(format: ui.ImageByteFormat.png);
        File('${dir.path}/$nome').writeAsBytesSync(b!.buffer.asUint8List());
      });
    }

    await tester.runAsync(() async {
      await guardarFicha(
        canto.nome,
        _foto(),
        'Escuta, Israel,\no Senhor é nosso Deus,\n\nAmarás o Senhor, teu Deus,\ncom todo o teu coração.',
        base,
        digital,
      );
      await tester.pumpWidget(
        RepaintBoundary(
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: shemaTheme(),
            home: FichaCantoScreen(canto: canto, base: base),
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 1200));
    });
    await tester.pump();
    await foto('01-foto-tratada.png');
    await tester.tap(find.text('Digital'));
    await foto('02-reconstruida.png');
    await tester.tap(find.text('Transcrita'));
    await foto('03-versos.png');
    await tester.tap(find.text('Escaneada'));
    await tester.pump();
    await tester.tap(find.text('Reconstruir com IA'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 500)),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await foto('04-conta-ia.png');
    await tester.tap(find.text('Agora não'));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
