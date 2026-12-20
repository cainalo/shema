// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shema/camera_ficha.dart';
import 'package:shema/models.dart';
import 'package:shema/screens.dart';
import 'package:shema/store.dart';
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

/// Cena como a câmera veria: ficha clara sobre a mesa escura.
Uint8List _cena() {
  final foto = img.Image(width: 900, height: 1200);
  img.fill(foto, color: img.ColorRgb8(52, 44, 78));
  img.fillPolygon(
    foto,
    vertices: [
      img.Point(190, 270),
      img.Point(730, 320),
      img.Point(700, 950),
      img.Point(170, 900),
    ],
    color: img.ColorRgb8(246, 241, 226),
  );
  img.drawString(
    foto,
    'MINHA FICHA',
    font: img.arial48,
    x: 300,
    y: 380,
    color: img.ColorRgb8(25, 25, 25),
  );
  img.drawString(
    foto,
    'linha um da ficha',
    font: img.arial24,
    x: 310,
    y: 500,
    color: img.ColorRgb8(25, 25, 25),
  );
  img.drawString(
    foto,
    'linha dois da ficha',
    font: img.arial24,
    x: 310,
    y: 560,
    color: img.ColorRgb8(25, 25, 25),
  );
  return Uint8List.fromList(img.encodeJpg(foto, quality: 92));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(_fontes);

  testWidgets('prints câmera da ficha', (tester) async {
    final dir = Directory('/home/hatch/workspace/shema-apk/prints-camera-ficha')
      ..createSync(recursive: true);
    final cena = _cena();
    const cantos = [
      Offset(190 / 900, 270 / 1200),
      Offset(730 / 900, 320 / 1200),
      Offset(700 / 900, 950 / 1200),
      Offset(170 / 900, 900 / 1200),
    ];

    Future<void> foto(String nome) async {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 600)),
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

    Future<void> abrir(Size tamanho, {required bool detectou}) async {
      tester.view.physicalSize = tamanho;
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(
        MaterialApp(
          theme: shemaTheme(),
          home: RepaintBoundary(
            child: CameraFichaScreen(
              key: UniqueKey(),
              previaTeste: Image.memory(cena, fit: BoxFit.fill),
              cantosTeste: detectou ? cantos : null,
              capturarTeste: () async => cena,
            ),
          ),
        ),
      );
      await tester.pump();
    }

    addTearDown(tester.view.reset);
    await abrir(const Size(390, 844), detectou: true);
    await foto('01-camera-ficha-pe.png');
    await abrir(const Size(390, 844), detectou: false);
    await foto('02-camera-moldura-pe.png');
    await abrir(const Size(844, 390), detectou: true);
    await foto('03-camera-ficha-deitado.png');
    expect(tester.takeException(), isNull);
  });

  testWidgets('print excluir preparação', (tester) async {
    final dir = Directory('/home/hatch/workspace/shema-apk/prints-camera-ficha')
      ..createSync(recursive: true);
    SharedPreferences.setMockInitialValues({});
    final store = ShemaStore();
    await store.carregar();
    store.preparacoes = [
      Preparacao.teminha(id: 'a', nome: 'Teminha — Vida', tema: 'Vida'),
      Preparacao.temao(id: 'b', nome: 'Temão — Pão', tema: 'Pão'),
    ];
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      RepaintBoundary(
        child: MaterialApp(
          theme: shemaTheme(),
          home: PreparacaoScreen(store: store),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.byTooltip('Excluir preparação').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.runAsync(() async {
      final fronteira = tester.renderObject<RenderRepaintBoundary>(
        find.byType(RepaintBoundary).first,
      );
      final imagem = await fronteira.toImage(pixelRatio: 2);
      final bytes = await imagem.toByteData(format: ui.ImageByteFormat.png);
      File('${dir.path}/04-excluir-preparacao.png')
          .writeAsBytesSync(bytes!.buffer.asUint8List());
    });
    expect(find.text('Excluir esta preparação?'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
