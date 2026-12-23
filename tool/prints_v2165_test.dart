// Prints da 2.16.5: mistério sem leitura, modal e caverna realista.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shema/biblia.dart';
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

  testWidgets('prints 2.16.5 misterio sem leitura, modal e caverna', (
    tester,
  ) async {
    final dir = Directory('/home/hatch/workspace/shema-apk/prints-v2165')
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

    // Mistério: reflexão e fruto, sem leitura, botão da passagem.
    await mostrar(
      TercoScreen(
        store: store,
        conjunto: ConjuntoMisterios.gozosos,
        passoInicial: indiceAnunciacao,
        voz: voz,
      ),
    );
    await foto('01-misterio-reflexao.png');
    expect(find.textContaining('Eis aqui a serva do Senhor'), findsNothing);
    expect(find.text('Ler a passagem · Lc 1,26-38'), findsOneWidget);

    // Modal com a leitura completa.
    await tester.tap(find.text('Ler a passagem · Lc 1,26-38'));
    await tester.pump(const Duration(milliseconds: 500));
    await foto('02-modal-leitura-completa.png');
    expect(find.textContaining('Gabriel'), findsWidgets);
    expect(find.text('Ouvir a leitura'), findsOneWidget);
    await tester.tap(find.text('Fechar'));
    await tester.pumpAndSettle();

    // Ave Maria na caverna preta e acinzentada, sem luz no centro.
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
    await foto('03-ave-maria-caverna.png');

    // Abertura na cruz.
    await mostrar(
      TercoScreen(store: store, conjunto: ConjuntoMisterios.gozosos, voz: voz),
    );
    await foto('04-abertura-cruz.png');

    // Mistério doloroso e mistério em latim.
    final indiceDoloroso = passos.indexWhere(
      (p) => p.dezena == 4 && p.tipo == TipoPassoTerco.misterio,
    );
    await mostrar(
      TercoScreen(
        store: store,
        conjunto: ConjuntoMisterios.dolorosos,
        passoInicial: indiceDoloroso,
        voz: voz,
      ),
    );
    await foto('05-misterio-doloroso.png');
    await mostrar(
      TercoScreen(
        store: store,
        conjunto: ConjuntoMisterios.gozosos,
        passoInicial: indiceAnunciacao,
        idioma: IdiomaOracao.latim,
        voz: voz,
      ),
    );
    await foto('06-misterio-latim.png');
    expect(find.text('Lectio · Lc 1,26-38'), findsOneWidget);

    // Salve Rainha no encerramento.
    final indiceSalve = passos.indexWhere(
      (p) => p.tipo == TipoPassoTerco.salveRainha,
    );
    await mostrar(
      TercoScreen(
        store: store,
        conjunto: ConjuntoMisterios.gozosos,
        passoInicial: indiceSalve,
        voz: voz,
      ),
    );
    await foto('07-salve-rainha.png');

    // Deitado: mistério e modal.
    aparelho(const Size(844, 390));
    final passosLuminosos = passosDoTerco(ConjuntoMisterios.luminosos);
    final indiceReino = passosLuminosos.indexWhere(
      (p) => p.dezena == 3 && p.tipo == TipoPassoTerco.misterio,
    );
    await mostrar(
      TercoScreen(
        store: store,
        conjunto: ConjuntoMisterios.luminosos,
        passoInicial: indiceReino,
        voz: voz,
      ),
    );
    await foto('08-misterio-deitado.png');
    await tester.tap(find.text('Ler a passagem · Mc 1,14-15'));
    await tester.pump(const Duration(milliseconds: 500));
    await foto('09-modal-deitado.png');
    expect(find.text('Ouvir a leitura'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
