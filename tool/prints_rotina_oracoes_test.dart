// ignore_for_file: invalid_use_of_visible_for_testing_member
// Prints 2026-12-22: Notificações por tipos, Rotina de orações
// (linha do dia) e Angelus aberto pelo plano.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shema/notificacoes.dart';
import 'package:shema/oracoes.dart';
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
  });

  testWidgets('prints rotina de orações', (tester) async {
    final dir = Directory(
      '/home/hatch/workspace/shema-apk/prints-rotina-oracoes',
    )..createSync(recursive: true);
    addTearDown(tester.view.reset);
    final chave = GlobalKey();
    final navegador = GlobalKey<NavigatorState>();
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

    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navegador,
        theme: shemaTheme(),
        builder: (c, child) => RepaintBoundary(key: chave, child: child),
        home: NotificacoesScreen(
          aoAbrirOracao: (id) => navegador.currentState?.push(
            MaterialPageRoute<void>(
              builder: (_) =>
                  OracaoScreen(store: store, oracao: oracaoPorId(id)),
            ),
          ),
          aoAbrirLiturgia: () => navegador.currentState?.push(
            MaterialPageRoute<void>(
              builder: (_) => LiturgiaScreen(store: store),
            ),
          ),
          aoAbrirTerco: () => navegador.currentState?.push(
            MaterialPageRoute<void>(
              builder: (_) => TercoInicioScreen(store: store),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 400)),
    );
    await tester.pump();
    expect(find.text('Rotina de orações'), findsOneWidget);
    expect(find.text('Ficha pronta'), findsOneWidget);
    await foto('01-notificacoes-por-tipos.png');

    await tester.tap(find.text('Rotina de orações'));
    await tester.pumpAndSettle();
    expect(find.text('Angelus'), findsOneWidget);
    expect(find.text('12:00'), findsOneWidget);
    await foto('02-rotina-linha-do-dia.png');

    // Tocar no Angelus abre a oração inteira, sem card atrás.
    await tester.tap(find.text('Angelus'));
    await tester.pumpAndSettle();
    expect(find.textContaining('O anjo do Senhor anunciou'), findsWidgets);
    await foto('03-angelus-aberto.png');
    expect(tester.takeException(), isNull);
  });
}
