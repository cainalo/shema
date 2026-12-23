// Prints da 2.10.0: Orações português/latim, terço guiado completo,
// vozes de leitura e novos personagens em retrato vetorial.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shema/oracoes.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shema/screens.dart';
import 'package:shema/sound.dart';
import 'package:shema/store.dart';
import 'package:shema/theme.dart';
import 'package:shema/voz_leitura.dart';

class _VozPrint implements VozLeitura {
  @override
  Future<List<VozDoAparelho>> vozes() async => const [
    VozDoAparelho(nome: 'pt-br-x-afs-local', idioma: 'pt-BR', qualidade: 400),
    VozDoAparelho(nome: 'pt-br-x-ptd-local', idioma: 'pt-BR', qualidade: 300),
    VozDoAparelho(nome: 'it-it-x-itd-local', idioma: 'it-IT', qualidade: 300),
  ];

  @override
  Future<ResultadoVoz> falar({
    required String texto,
    required IdiomaOracao idioma,
    required PerfilVoz perfil,
    String vozAparelho = '',
    String? oracaoId,
  }) async => ResultadoVoz.falando;

  @override
  Future<void> parar() async {}
}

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

  testWidgets('prints 2.10.0 orações, terço, vozes e avatares', (tester) async {
    final dir = Directory('/home/hatch/workspace/shema-apk/prints-v2100')
      ..createSync(recursive: true);
    addTearDown(tester.view.reset);
    final chave = GlobalKey();
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({});
    final store = ShemaStore();
    await store.carregar();
    store.perfil.nome = 'Cainã';
    ShemaSom.instancia.ligado = false;
    final voz = _VozPrint();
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
          theme: shemaTheme(),
          builder: (context, child) =>
              RepaintBoundary(key: chave, child: child),
          home: tela,
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
    }

    // Casca principal com a quinta página, Orações.
    aparelho(const Size(390, 844));
    await mostrar(HomeScreen(store: store, agora: segunda));
    await tester.tap(find.byTooltip('Orações'));
    await tester.pump(const Duration(milliseconds: 700));
    await foto('01-oracoes-na-casca.png');
    expect(find.text('Terço guiado'), findsOneWidget);

    // Segunda página do catálogo: as seis orações cabem inteiras.
    expect(find.text('Salve Rainha'), findsOneWidget);
    expect(find.text('Anjo de Deus'), findsOneWidget);
    await tester.tap(find.byTooltip('Mais orações'));
    await tester.pump(const Duration(milliseconds: 300));
    await foto('02-catalogo-oracoes.png');
    expect(find.text('Sinal da cruz'), findsOneWidget);
    expect(find.text('Ó meu Jesus'), findsOneWidget);

    // Catálogo deitado.
    aparelho(const Size(844, 390));
    await mostrar(OracoesScreen(store: store, agora: segunda));
    await foto('02b-catalogo-deitado.png');

    // Ave Maria em português e latim.
    aparelho(const Size(390, 844));
    await mostrar(OracaoScreen(store: store, oracao: oracaoAveMaria, voz: voz));
    await foto('03-ave-maria-portugues.png');
    await tester.tap(find.text('Latim'));
    await tester.pump(const Duration(milliseconds: 300));
    await foto('04-ave-maria-latim.png');

    // Credo deitado: português e latim lado a lado.
    aparelho(const Size(844, 390));
    await mostrar(
      OracaoScreen(
        key: UniqueKey(),
        store: store,
        oracao: oracaoCredo,
        voz: voz,
      ),
    );
    await foto('05-credo-lado-a-lado.png');

    // Início do terço e uma conta da dezena.
    aparelho(const Size(390, 844));
    await mostrar(TercoInicioScreen(store: store, agora: segunda, voz: voz));
    await foto('06-terco-inicio.png');

    final passos = passosDoTerco(ConjuntoMisterios.gozosos);
    final conta = passos.indexWhere((p) => p.dezena == 1 && p.conta == 4);
    await mostrar(
      TercoScreen(
        store: store,
        conjunto: ConjuntoMisterios.gozosos,
        passoInicial: conta,
        voz: voz,
      ),
    );
    await foto('07-terco-conta.png');

    aparelho(const Size(844, 390));
    await mostrar(
      TercoScreen(
        key: UniqueKey(),
        store: store,
        conjunto: ConjuntoMisterios.luminosos,
        idioma: IdiomaOracao.latim,
        passoInicial: conta,
        voz: voz,
      ),
    );
    await foto('08-terco-deitado-latim.png');

    // Vozes com personagens próprios.
    aparelho(const Size(390, 844));
    await mostrar(VozesScreen(store: store, voz: voz));
    await tester.pump(const Duration(milliseconds: 300));
    await foto('09-vozes.png');

    // Editor com os novos personagens.
    await mostrar(EditorPersonagemScreen(store: store));
    await foto('10-novos-personagens.png');

    // Perfil com o botão das vozes, em pé e deitado.
    await mostrar(PerfilScreen(store: store));
    await foto('11-perfil-vozes.png');
    expect(find.text('Vozes de leitura'), findsOneWidget);
    aparelho(const Size(844, 390));
    await mostrar(PerfilScreen(key: UniqueKey(), store: store));
    await foto('12-perfil-deitado.png');
    expect(find.text('Vozes de leitura'), findsOneWidget);

    expect(tester.takeException(), isNull);
  });
}
