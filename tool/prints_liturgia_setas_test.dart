// ignore_for_file: invalid_use_of_visible_for_testing_member
// Prints da Liturgia com setas/Hoje logo acima da barra inferior.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
    'ShemaSerif': [
      '/home/hatch/workspace/shema/assets/fontes/NotoSerif-Bold.ttf',
      '/home/hatch/workspace/shema/assets/fontes/NotoSerif-BoldItalic.ttf',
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(_fontes);
  testWidgets('prints liturgia setas acima da barra inferior', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final dir = Directory(
      '/home/hatch/workspace/shema-apk/prints-liturgia-setas',
    )..createSync(recursive: true);
    final store = ShemaStore();
    await store.carregar();
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    Future<void> foto(String nome) async {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 500)),
      );
      await tester.pump(const Duration(milliseconds: 500));
      await tester.runAsync(() async {
        final f = tester.renderObject<RenderRepaintBoundary>(
          find.byType(RepaintBoundary).first,
        );
        final im = await f.toImage(pixelRatio: 2);
        final b = await im.toByteData(format: ui.ImageByteFormat.png);
        File('${dir.path}/$nome').writeAsBytesSync(b!.buffer.asUint8List());
      });
    }

    Widget moldura(Widget home) => RepaintBoundary(
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: shemaTheme(),
        home: home,
      ),
    );

    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpWidget(moldura(HomeScreen(store: store)));
    await tester.pump(const Duration(milliseconds: 600));
    await foto('01-liturgia-setas-acima-barra.png');

    // Dia seguinte: a data centralizada troca, setas nas extremidades.
    await tester.tap(find.byIcon(Icons.chevron_right));
    await tester.pump(const Duration(milliseconds: 400));
    await foto('02-liturgia-data-centralizada.png');

    tester.view.physicalSize = const Size(844, 390);
    await tester.pumpWidget(moldura(HomeScreen(store: store)));
    await tester.pump(const Duration(milliseconds: 600));
    await foto('03-liturgia-setas-deitada.png');
    expect(tester.takeException(), isNull);
  });
}
