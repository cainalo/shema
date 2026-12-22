// ignore_for_file: invalid_use_of_visible_for_testing_member
// Print: ficha escaneada sem Digital/Transcrita na fila da IA.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shema/cantos_caminho.dart';
import 'package:shema/ficha_canto.dart';
import 'package:shema/screens.dart';
import 'package:shema/store.dart';
import 'package:shema/theme.dart';

Uint8List _fotoFicha() {
  final foto = img.Image(width: 700, height: 700);
  img.fill(foto, color: img.ColorRgb8(246, 241, 226));
  for (var i = 0; i < 12; i++) {
    img.fillRect(
      foto,
      x1: 70,
      y1: 120 + i * 36,
      x2: 70 + 300 + (i % 3) * 40,
      y2: 129 + i * 36,
      color: img.ColorRgb8(60, 52, 44),
    );
  }
  return Uint8List.fromList(img.encodeJpg(foto));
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
    final icones = FontLoader('MaterialIcons')
      ..addFont(
        Future.value(
          ByteData.sublistView(
            await File('$dirFontes/MaterialIcons-Regular.otf').readAsBytes(),
          ),
        ),
      );
    await icones.load();
  });

  testWidgets('print ficha na fila da IA', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final store = ShemaStore();
    await store.carregar();
    final chave = GlobalKey();
    final base = Directory.systemTemp.createTempSync('prints_fila_ia');
    addTearDown(() => base.deleteSync(recursive: true));
    const canto = CantoCaminho(
      nome: 'Canto de teste',
      etapa: 'Pré-catecumenato',
      cor: 'Branco',
    );
    await tester.runAsync(() async {
      await guardarFicha(canto.nome, _fotoFicha(), '', base);
    });
    await tester.pumpWidget(
      RepaintBoundary(
        key: chave,
        child: MaterialApp(
          theme: shemaTheme(),
          home: CantoCaminhoScreen(canto: canto, store: store, baseFicha: base),
        ),
      ),
    );
    for (var i = 0; i < 30; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump(const Duration(milliseconds: 50));
      if (find.text('Aguardando reconstrução').evaluate().isNotEmpty) break;
    }
    expect(find.text('Aguardando reconstrução'), findsOneWidget);
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 80));
    }
    expect(tester.takeException(), isNull);
    final dir = Directory(
      '/home/hatch/workspace/shema-apk/prints-ficha-fila-ia',
    )..createSync(recursive: true);
    final boundary =
        chave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final futuro = boundary.toImage(pixelRatio: 2);
    await tester.runAsync(() async {
      final imagem = await futuro;
      final bytes = await imagem.toByteData(format: ui.ImageByteFormat.png);
      await File('${dir.path}/01-na-fila-da-ia.png')
          .writeAsBytes(bytes!.buffer.asUint8List());
    });
  });
}
