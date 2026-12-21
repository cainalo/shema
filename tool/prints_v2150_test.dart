// Prints da 2.15.0: seleção de faixa de versículos — segurar
// começa, tocar estende, Tudo pega a leitura inteira e a folha
// mostra os comentários de todos juntos, em ordem.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shema/biblia.dart';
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
    for (final canal in [
      'dev.steenbakker.mobile_scanner/scanner/deviceOrientation',
      'dev.steenbakker.mobile_scanner/scanner/event',
    ]) {
      mensageiro.setMockStreamHandler(
        EventChannel(canal),
        MockStreamHandler.inline(onListen: (args, sink) {}),
      );
    }
  });

  testWidgets('prints 2.15.0 seleção de versículos', (tester) async {
    final dir = Directory('/home/hatch/workspace/shema-apk/prints-v2150')
      ..createSync(recursive: true);
    addTearDown(tester.view.reset);
    final chave = GlobalKey();
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({});
    final store = ShemaStore();
    await store.carregar();
    store.perfil.nome = 'Cainã';
    ShemaSom.instancia.ligado = false;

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
      for (var i = 0; i < 18; i++) {
        await tester.pump(const Duration(milliseconds: 90));
      }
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

    Future<void> mostrar(Widget tela) async {
      await tester.pumpWidget(
        MaterialApp(
          key: UniqueKey(),
          theme: shemaTheme(),
          builder: (context, child) =>
              RepaintBoundary(key: chave, child: child),
          home: tela,
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
    }

    final biblia = await tester.runAsync(Biblia.carregar);
    final lucas = biblia!.porCodigo('LUK')!;

    // Segurar no 39 começa a seleção; barra simétrica embaixo.
    aparelho(const Size(390, 844));
    await mostrar(
      LeituraBibliaScreen(
        titulo: 'Lucas 1',
        versiculos: lucas.versiculosDoCapitulo(1),
        livro: lucas,
        capitulo: 1,
        versiculoInicial: 39,
        store: store,
      ),
    );
    await tester.ensureVisible(
      find.textContaining('Maria levantou-se', findRichText: true),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.longPress(
      find.textContaining('Maria levantou-se', findRichText: true),
    );
    await foto('01-selecao-comecando.png');
    expect(find.textContaining('Lucas 1,39'), findsOneWidget);

    // Tocar no 55 estende a faixa: versículos acesos juntos,
    // chama e nota continuam visíveis.
    await tester.ensureVisible(
      find.textContaining('como ele falou aos nossos pais', findRichText: true),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(
      find.textContaining('como ele falou aos nossos pais', findRichText: true),
    );
    await foto('02-faixa-39-55.png');
    expect(find.textContaining('Lucas 1,39-55'), findsOneWidget);
    expect(find.textContaining('2 comentários'), findsOneWidget);

    // Folha com os comentários da faixa, em ordem.
    await tester.tap(find.text('Comentários'));
    await foto('03-folha-comentarios-juntos.png');
    expect(find.text('A visita que alegra'), findsOneWidget);
    expect(find.text('O canto dos humildes'), findsOneWidget);
    await tester.tap(find.byTooltip('Fechar'));
    await tester.pump(const Duration(milliseconds: 500));

    // Tudo: a leitura inteira de uma vez.
    await tester.tap(find.text('Tudo'));
    await foto('04-leitura-inteira.png');
    expect(find.textContaining('Lucas 1,1-80'), findsOneWidget);
    await tester.tap(find.byTooltip('Cancelar seleção'));
    await tester.pump(const Duration(milliseconds: 400));

    // Leitura da Liturgia (só o trecho): seleção igual.
    await mostrar(
      LeituraBibliaScreen(
        key: UniqueKey(),
        titulo: 'Evangelho',
        versiculos: lucas
            .versiculosDoCapitulo(1)
            .where((v) => v.numero >= 39 && v.numero <= 56)
            .toList(),
        store: store,
      ),
    );
    await tester.longPress(
      find.textContaining('Maria levantou-se', findRichText: true),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Tudo'));
    await foto('05-liturgia-selecao.png');
    expect(find.textContaining('Lucas 1,39-56'), findsOneWidget);

    // Deitado: faixa e folha sem corte.
    aparelho(const Size(844, 390));
    await mostrar(
      LeituraBibliaScreen(
        key: UniqueKey(),
        titulo: 'Lucas 1',
        versiculos: lucas.versiculosDoCapitulo(1),
        livro: lucas,
        capitulo: 1,
        versiculoInicial: 46,
        store: store,
      ),
    );
    await tester.ensureVisible(
      find.textContaining('A minha alma engrandece', findRichText: true),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.longPress(
      find.textContaining('A minha alma engrandece', findRichText: true),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Tudo'));
    await foto('06-faixa-deitado.png');
    await tester.tap(find.text('Comentários'));
    await foto('07-folha-deitado.png');
    expect(find.text('O canto dos humildes'), findsWidgets);

    expect(tester.takeException(), isNull);
  });
}
