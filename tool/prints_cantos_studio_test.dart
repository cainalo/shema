// Prints da auditoria de cantos arredondados + Studio direto
// no editor (Cainã, 2026-12-24). Fora da suíte padrão.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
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
      '/usr/share/fonts/truetype/noto/NotoSerif-Regular.ttf',
      '/usr/share/fonts/truetype/noto/NotoSerif-Bold.ttf',
      '/usr/share/fonts/truetype/noto/NotoSerif-Italic.ttf',
      '/usr/share/fonts/truetype/noto/NotoSerif-BoldItalic.ttf',
    ],
    for (final (familia, arquivos) in <(String, List<String>)>[
      (
        'PlayfairDisplay',
        ['PlayfairDisplay-Regular.ttf', 'PlayfairDisplay-Bold.ttf'],
      ),
      ('GreatVibes', ['GreatVibes-Regular.ttf']),
      ('DancingScript', ['DancingScript-Bold.ttf']),
      ('MountainsOfChristmas', ['MountainsOfChristmas-Bold.ttf']),
      ('Cinzel', ['Cinzel-Bold.ttf']),
      (
        'CormorantGaramond',
        [
          'CormorantGaramond-SemiBold.ttf',
          'CormorantGaramond-SemiBoldItalic.ttf',
        ],
      ),
      ('Quicksand', ['Quicksand-Medium.ttf', 'Quicksand-Bold.ttf']),
      ('Oswald', ['Oswald-Medium.ttf', 'Oswald-SemiBold.ttf']),
      ('Montserrat', ['Montserrat-Regular.ttf', 'Montserrat-SemiBold.ttf']),
    ])
      familia: [
        for (final a in arquivos)
          '/home/hatch/workspace/shema/assets/fontes_b64/$a.b64',
      ],
  };
  for (final e in familias.entries) {
    final loader = FontLoader(e.key);
    var alguma = false;
    for (final caminho in e.value) {
      final f = File(caminho);
      if (!f.existsSync()) continue;
      final conteudo = await f.readAsBytes();
      final bytes = caminho.endsWith('.b64')
          ? base64Decode(
              String.fromCharCodes(conteudo).replaceAll(RegExp(r'\s'), ''),
            )
          : conteudo;
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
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
      (chamada) async => Directory.systemTemp.path,
    );
    for (final canal in [
      'xyz.luan/audioplayers.global',
      'xyz.luan/audioplayers',
      'dev.steenbakker.mobile_scanner/scanner/method',
      'dev.steenbakker.mobile_scanner/scanner',
    ]) {
      mensageiro.setMockMethodCallHandler(
        MethodChannel(canal),
        (chamada) async => null,
      );
    }
    mensageiro.setMockStreamHandler(
      const EventChannel('xyz.luan/audioplayers.global/events'),
      MockStreamHandler.inline(onListen: (args, sink) {}),
    );
  });

  testWidgets('prints cantos e studio direto', (tester) async {
    final dir = Directory('/home/hatch/workspace/shema-apk/prints-studio-natal')
      ..createSync(recursive: true);
    addTearDown(tester.view.reset);
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    const inset = FakeViewPadding(top: 28, bottom: 48);
    tester.view.padding = inset;
    tester.view.viewPadding = inset;
    final chave = GlobalKey();
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({});
    final store = ShemaStore();
    await store.carregar();
    store.perfil.nome = 'Cainã';
    ShemaSom.instancia.ligado = false;

    Future<void> foto(String nome) async {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 900)),
      );
      for (var i = 0; i < 18; i++) {
        await tester.pump(const Duration(milliseconds: 90));
      }
      await tester.pump();
      final fronteira =
          chave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final futuro = fronteira.toImage(pixelRatio: 2);
      await tester.runAsync(() async {
        final imagem = await futuro;
        final bytes = await imagem.toByteData(format: ui.ImageByteFormat.png);
        File('${dir.path}/$nome').writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }

    Future<void> irPara(String rotulo) async {
      await tester.tap(find.byTooltip(rotulo));
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    await tester.pumpWidget(
      MaterialApp(
        theme: shemaTheme(),
        builder: (context, child) => RepaintBoundary(key: chave, child: child),
        home: HomeScreen(store: store, agora: DateTime(2026, 12, 24)),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await foto('17-pagina-liturgia.png');
    await irPara('Preparação');
    await foto('18-pagina-preparacao.png');
    // Modal Nova preparação: imagem encostada com borda por cima.
    await tester.tap(find.byTooltip('Nova preparação'));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await foto('19-nova-preparacao.png');
    await tester.tapAt(const Offset(206, 120));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await irPara('Cantos');
    await foto('20-pagina-cantos.png');
    await irPara('Orações');
    await foto('21-pagina-oracoes.png');
    await irPara('Bíblia');
    await foto('22-pagina-biblia.png');
    // Studio abre direto no editor de Natal, sem página de entrada.
    await irPara('Studio');
    await foto('01-studio.png');
    expect(find.text('Cartão de Natal'), findsOneWidget);
    expect(find.text('Compartilhar'), findsOneWidget);
    tester.takeException();
  });
}
