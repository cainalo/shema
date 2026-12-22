// ignore_for_file: invalid_use_of_visible_for_testing_member
// Print: lista de cantos marcando os já escaneados.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shema/ficha_canto.dart';
import 'package:shema/screens.dart';
import 'package:shema/store.dart';
import 'package:shema/theme.dart';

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

  testWidgets('print lista com escaneados marcados', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final store = ShemaStore();
    await store.carregar();
    final chave = GlobalKey();
    final base = Directory.systemTemp.createTempSync('prints_escaneados');
    addTearDown(() => base.deleteSync(recursive: true));
    await tester.runAsync(() async {
      await guardarFicha(
        'A cabana dos pastores',
        Uint8List.fromList([1, 2, 3]),
        '',
        base,
      );
      await guardarFicha(
        'A cordeira de Deus',
        Uint8List.fromList([4, 5, 6]),
        '',
        base,
      );
    });
    await tester.pumpWidget(
      RepaintBoundary(
        key: chave,
        child: MaterialApp(
          theme: shemaTheme(),
          home: CantosScreen(store: store, baseFicha: base),
        ),
      ),
    );
    for (var i = 0; i < 30; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump(const Duration(milliseconds: 50));
      if (find.byIcon(Icons.document_scanner).evaluate().length >= 3) {
        break;
      }
    }
    // 2 marcados + botão de escanear.
    expect(find.byIcon(Icons.document_scanner), findsNWidgets(3));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 80));
    }
    expect(tester.takeException(), isNull);
    final dir = Directory(
      '/home/hatch/workspace/shema-apk/prints-lista-cantos-escaneados',
    )..createSync(recursive: true);
    final boundary =
        chave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final futuro = boundary.toImage(pixelRatio: 2);
    await tester.runAsync(() async {
      final imagem = await futuro;
      final bytes = await imagem.toByteData(format: ui.ImageByteFormat.png);
      await File('${dir.path}/01-lista-escaneados.png')
          .writeAsBytes(bytes!.buffer.asUint8List());
    });
  });
}
