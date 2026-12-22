// Prints dos filtros de Cantos em amarelo forte (Cainã,
// 2026-12-21): mesmo chip das categorias de Minhas
// intenções, selecionado preenchido de dourado.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shema/models.dart';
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

  testWidgets('prints v2240', (tester) async {
    final dir = Directory('/home/hatch/workspace/shema-apk/prints-v2240')
      ..createSync(recursive: true);
    addTearDown(tester.view.reset);
    addTearDown(() => cabecalhoPaginaVisivel.value = true);
    final chave = GlobalKey();
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({});
    final store = ShemaStore();
    await store.carregar();
    store.perfil.nome = 'Cainã';
    ShemaSom.instancia.ligado = false;
    store.perfil.intencoesTerco.addAll([
      IntencaoTerco(texto: 'Pela minha família e pela nossa conversão', cor: 1),
      IntencaoTerco(
        texto: 'Pela saúde da minha mãe',
        categoria: 'saude',
        cor: 2,
      ),
      IntencaoTerco(
        texto: 'Pela paz da nossa casa',
        categoria: 'paz-protecao',
        cor: 5,
      ),
      IntencaoTerco(
        texto: 'Pelo trabalho e pelos estudos',
        categoria: 'trabalho-estudos',
        cor: 3,
      ),
    ]);

    store.preparacoes = [
      Preparacao.teminha(
        id: 'p1',
        nome: 'Teminha — A raiz de Jessé',
        tema: 'A raiz de Jessé',
        membros: ['Cainã', 'Ana'],
      ),
      Preparacao.temao(
        id: 'p2',
        nome: 'Temão — O Bom Pastor',
        tema: 'O Bom Pastor',
        membros: ['Cainã', 'Ana', 'Lucas'],
      ),
    ];
    store.preparacoes.first.partes[3].referencia = 'Is 11,1-10';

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
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 700)),
      );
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
      cabecalhoPaginaVisivel.value = true;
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

    Future<void> rolar(double dy) async {
      await tester.dragFrom(const Offset(195, 520), Offset(0, dy));
      for (var i = 0; i < 24; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    aparelho(const Size(390, 844));
    // Liturgia sem logo grande acima do título, degradê embaixo.
    await mostrar(HomeScreen(store: store, agora: DateTime(2026, 12, 21)));
    await foto('01-liturgia-sem-logo-grande.png');
    await rolar(-500);
    await foto('02-liturgia-rolando-degrade-setas.png');
    await rolar(600);

    // Cantos: filtros escondidos, botão redondo esquerdo
    // simétrico ao escanear direito.
    await tester.tap(find.byTooltip('Cantos'));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await foto('03-cantos-filtros-escondidos.png');
    await tester.tap(find.bySemanticsLabel('Mostrar filtros'));
    await tester.pump(const Duration(milliseconds: 300));
    await foto('04-cantos-filtros-no-topo.png');
    await rolar(-420);
    expect(cabecalhoPaginaVisivel.value, isFalse);
    await foto('05-cantos-titulo-some-rolando.png');
    await rolar(500);

    // Preparações: lista e funções com cards transparentes e
    // borda colorida.
    await tester.tap(find.byTooltip('Preparação'));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await foto('06-preparacoes-lista-transparente.png');
    await tester.tap(find.text('Teminha — A raiz de Jessé'));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await foto('07-preparacao-funcoes-transparente.png');
    await tester.tap(find.text('1ª leitura'));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await foto('08-preparacao-leitura-funcoes.png');

    // Intenções: mesma regra dos filtros.
    await mostrar(IntencoesTercoScreen(store: store));
    await foto('09-intencoes-filtros-escondidos.png');
    await tester.tap(find.bySemanticsLabel('Mostrar filtros'));
    await tester.pump(const Duration(milliseconds: 300));
    await foto('10-intencoes-filtros-no-topo.png');

    // Deitado: cantos e liturgia.
    aparelho(const Size(844, 390));
    await mostrar(HomeScreen(store: store, agora: DateTime(2026, 12, 21)));
    await foto('11-liturgia-deitado.png');
    await tester.tap(find.byTooltip('Cantos'));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await foto('12-cantos-deitado.png');

    expect(tester.takeException(), isNull);
  });
}
