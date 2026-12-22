// ignore_for_file: invalid_use_of_visible_for_testing_member
// Prints 2026-12-22: "A cabana dos pastores" com a referência
// Ct 1,2-8 na página do canto e a nota do canto no versículo.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shema/cantos_caminho.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shema/screens.dart';
import 'package:shema/sound.dart';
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await _fontes();
    final mensageiro =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    mensageiro.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (c) async => Directory.systemTemp.path,
    );
    for (final canal in [
      'xyz.luan/audioplayers.global',
      'xyz.luan/audioplayers',
      'dev.steenbakker.mobile_scanner/scanner/method',
      'dev.steenbakker.mobile_scanner/scanner',
    ]) {
      mensageiro.setMockMethodCallHandler(
        MethodChannel(canal),
        (c) async => null,
      );
    }
    mensageiro.setMockStreamHandler(
      const EventChannel('xyz.luan/audioplayers.global/events'),
      MockStreamHandler.inline(onListen: (a, s) {}),
    );
    for (final canal in [
      'dev.steenbakker.mobile_scanner/scanner/deviceOrientation',
      'dev.steenbakker.mobile_scanner/scanner/event',
    ]) {
      mensageiro.setMockStreamHandler(
        EventChannel(canal),
        MockStreamHandler.inline(onListen: (a, s) {}),
      );
    }
  });
  testWidgets('prints cabana dos pastores citacao', (tester) async {
    final dir = Directory(
      '/home/hatch/workspace/shema-apk/prints-cabana-citacao',
    )..createSync(recursive: true);
    addTearDown(tester.view.reset);
    final chave = GlobalKey();
    SharedPreferences.setMockInitialValues({});
    final store = ShemaStore();
    await store.carregar();
    ShemaSom.instancia.ligado = false;
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    const inset = FakeViewPadding(top: 28, bottom: 48);
    tester.view.padding = inset;
    tester.view.viewPadding = inset;
    Future<void> foto(String nome) async {
      for (var i = 0; i < 18; i++) {
        await tester.pump(const Duration(milliseconds: 90));
      }
      final f =
          chave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final futuro = f.toImage(pixelRatio: 2);
      await tester.runAsync(() async {
        final im = await futuro;
        final b = await im.toByteData(format: ui.ImageByteFormat.png);
        File('${dir.path}/$nome').writeAsBytesSync(b!.buffer.asUint8List());
      });
    }

    final cabana = catalogoCantosCaminho.firstWhere(
      (c) => c.nome == 'A cabana dos pastores',
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: shemaTheme(),
        builder: (c, child) => RepaintBoundary(key: chave, child: child),
        home: CantoCaminhoScreen(canto: cabana, store: store),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 600)),
    );
    await tester.pump();
    expect(find.text('Ct 1,2-8'), findsOneWidget);
    await foto('01-cabana-com-referencia.png');

    // Tocar na referência abre a leitura no versículo, com a
    // nota azul do canto.
    await tester.tap(find.text('Ct 1,2-8'));
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 600)),
    );
    await tester.pump();
    await tester.dragFrom(const Offset(195, 420), const Offset(0, -260));
    await tester.pumpAndSettle();
    await foto('02-versiculo-com-nota-do-canto.png');
    expect(tester.takeException(), isNull);
  });
}
