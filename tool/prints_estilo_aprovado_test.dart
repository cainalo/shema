// Prints do teste de estilo limpo (pedido do Cainã, 2026-12-21):
// fundo chapado sem textura, superfícies planas neutras, mesma
// estrutura/elementos/cores. A chave estiloLimpoAtivo só liga aqui;
// o visual aprovado (caverna + vidro) continua sendo o do app.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shema/avatar.dart';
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
    // O player da voz gravada abre um canal de eventos por
    // instância (id aleatório): responde sucesso para todos.
    mensageiro.allMessagesHandler = (canal, handler, mensagem) async {
      if (canal.startsWith('xyz.luan/audioplayers/events/')) {
        return const StandardMethodCodec().encodeSuccessEnvelope(null);
      }
      return handler?.call(mensagem);
    };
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

  testWidgets('prints estilo limpo aprovado', (tester) async {
    final dir = Directory('/home/hatch/workspace/shema-apk/prints-estilo-aprovado')
      ..createSync(recursive: true);
    addTearDown(tester.view.reset);
    addTearDown(() => estiloLimpoAtivo = true);
    final chave = GlobalKey();
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({});
    final store = ShemaStore();
    await store.carregar();
    store.perfil.nome = 'Cainã';
    ShemaSom.instancia.ligado = false;
    final segunda = DateTime(2026, 12, 21, 8);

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
      final ctx = chave.currentContext!;
      await tester.runAsync(() async {
        for (final (id, _) in personagensAvatar) {
          await precacheImage(AssetImage(caminhoAvatar(id)), ctx);
        }
      });
      await tester.pump(const Duration(milliseconds: 300));
    }

    Future<void> irPara(String rotulo) async {
      await tester.tap(find.bySemanticsLabel(rotulo));
      await tester.pump(const Duration(milliseconds: 500));
    }

    await tester.runAsync(() async {
      await Biblia.carregar();
    });

    // Estilo limpo aprovado com ajustes: caverna suave e escura,
    // logo ao meio, topo simétrico, barra translúcida com as
    // listas passando por baixo.
    aparelho(const Size(390, 844));
    estiloLimpoAtivo = true;
    await mostrar(HomeScreen(store: store, agora: segunda));
    await foto('01-limpo-liturgia.png');

    await irPara('Preparação');
    await foto('02-limpo-preparacao.png');

    await irPara('Cantos');
    await foto('03-limpo-cantos.png');
    await tester.drag(find.byType(ListView).last, const Offset(0, -420));
    await tester.pump(const Duration(milliseconds: 600));
    await foto('03b-cantos-sob-barra.png');

    await irPara('Orações');
    await foto('04-limpo-oracoes.png');

    await irPara('Bíblia');
    await tester.pump(const Duration(seconds: 1));
    await foto('05-limpo-biblia.png');
    expect(find.text('Antigo Testamento'), findsOneWidget);
    await tester.drag(find.byType(ListView).last, const Offset(0, -420));
    await tester.pump(const Duration(milliseconds: 600));
    await foto('05b-biblia-sob-barra.png');
    // Leitura: versículos justificados e cabeçalho simétrico.
    final biblia = await tester.runAsync(() => Biblia.carregar());
    final mateus = biblia!.porCodigo('MAT')!;
    await mostrar(
      LeituraBibliaScreen(
        titulo: 'Mateus 5',
        versiculos: mateus.versiculosDoCapitulo(5),
        livro: mateus,
        capitulo: 5,
        versiculoInicial: 13,
        store: store,
      ),
    );
    await foto('05c-leitura-justificada.png');

    // Perfil com avatar vivo no fundo limpo.
    await mostrar(PerfilScreen(store: store));
    await foto('06-limpo-perfil.png');

    // Deitado: Liturgia e Cantos sem corte.
    aparelho(const Size(844, 390));
    await mostrar(HomeScreen(store: store, agora: segunda));
    await foto('07-limpo-liturgia-deitado.png');
    await irPara('Cantos');
    await foto('08-limpo-cantos-deitado.png');

    expect(tester.takeException(), isNull);
  });
}
