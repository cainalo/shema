// Prints da 2.16.9: topo do terço só com o ícone dourado da Aparecida.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shema/biblia.dart';
import 'package:shema/marca.dart';
import 'package:shema/oracoes.dart';
import 'package:shema/voz_leitura.dart';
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

class _VozFalsa implements VozLeitura {
  int paradas = 0;
  @override
  Future<List<VozDoAparelho>> vozes() async => const [
    VozDoAparelho(nome: 'pt-br-x-afs-local', idioma: 'pt-BR', qualidade: 400),
    VozDoAparelho(nome: 'pt-br-x-pte-local', idioma: 'pt-BR', qualidade: 300),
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
  Future<void> parar() async => paradas++;
}

void main2() {}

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

  testWidgets('prints 2.16.9 Aparecida no meio da altura, dourado vivo', (
    tester,
  ) async {
    final dir = Directory('/home/hatch/workspace/shema-apk/prints-v2169')
      ..createSync(recursive: true);
    addTearDown(tester.view.reset);
    final chave = GlobalKey();
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({});
    final store = ShemaStore();
    await store.carregar();
    store.perfil.nome = 'Cainã';
    ShemaSom.instancia.ligado = false;
    final voz = _VozFalsa();
    // Bíblia carregada de verdade para o modal da leitura completa.
    await tester.runAsync(() => Biblia.carregar());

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

    aparelho(const Size(390, 844));
    final passos = passosDoTerco(ConjuntoMisterios.gozosos);
    final indiceAnunciacao = passos.indexWhere(
      (p) => p.dezena == 1 && p.tipo == TipoPassoTerco.misterio,
    );

    // Início do terço: só o ícone no topo, sem "Terço guiado".
    await mostrar(
      TercoInicioScreen(store: store, agora: DateTime(2026, 12, 21), voz: voz),
    );
    await foto('01-inicio-icone.png');
    expect(find.text('Terço guiado'), findsNothing);
    expect(find.byType(IconeNossaSenhoraAparecida), findsOneWidget);

    // Abertura na cruz.
    await mostrar(
      TercoScreen(store: store, conjunto: ConjuntoMisterios.gozosos, voz: voz),
    );
    await foto('02-abertura-icone.png');
    expect(find.text('Terço guiado'), findsNothing);
    expect(find.byType(IconeNossaSenhoraAparecida), findsOneWidget);

    // Mistério com reflexão.
    await mostrar(
      TercoScreen(
        store: store,
        conjunto: ConjuntoMisterios.gozosos,
        passoInicial: indiceAnunciacao,
        voz: voz,
      ),
    );
    await foto('03-misterio-icone.png');

    // Ave Maria na caverna preta e acinzentada.
    final indiceAve = passos.indexWhere(
      (p) => p.dezena == 2 && p.tipo == TipoPassoTerco.aveMaria && p.conta == 6,
    );
    await mostrar(
      TercoScreen(
        store: store,
        conjunto: ConjuntoMisterios.gozosos,
        passoInicial: indiceAve,
        voz: voz,
      ),
    );
    await foto('04-ave-maria-icone.png');

    // Deitado, sem corte.
    aparelho(const Size(844, 390));
    await mostrar(
      TercoScreen(
        store: store,
        conjunto: ConjuntoMisterios.gozosos,
        passoInicial: indiceAnunciacao,
        voz: voz,
      ),
    );
    await foto('05-misterio-deitado-icone.png');
    expect(find.byType(IconeNossaSenhoraAparecida), findsOneWidget);

    // Fim do terço: ela também no meio do vão até o Amém.
    aparelho(const Size(390, 844));
    await mostrar(
      TercoScreen(
        store: store,
        conjunto: ConjuntoMisterios.gozosos,
        passoInicial: passos.length,
        voz: voz,
      ),
    );
    await foto('07-fim-icone.png');
    expect(find.text('Amém'), findsOneWidget);

    // Ícone ampliado, para conferir o desenho vetorial e o
    // dourado vivo.
    aparelho(const Size(390, 844));
    await mostrar(
      const Scaffold(
        backgroundColor: Color(0xFF0A0A0B),
        body: Center(child: IconeNossaSenhoraAparecida(altura: 520)),
      ),
    );
    await foto('06-icone-ampliado.png');
    expect(tester.takeException(), isNull);
  });
}
