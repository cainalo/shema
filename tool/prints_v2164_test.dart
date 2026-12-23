// Prints da 2.16.3: topo compacto, volta quadrada e título dourado.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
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

  testWidgets('prints 2.16.4 misterios com leitura', (tester) async {
    final dir = Directory('/home/hatch/workspace/shema-apk/prints-v2164')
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

    // Início: mistérios do dia e escolha da voz.
    aparelho(const Size(390, 844));
    await mostrar(
      TercoInicioScreen(store: store, agora: DateTime(2026, 12, 21), voz: voz),
    );
    await foto('01-inicio-vozes.png');
    expect(find.text('Serena'), findsOneWidget);
    expect(find.text('Forte'), findsOneWidget);

    // Abertura na cruz.
    await mostrar(
      TercoScreen(store: store, conjunto: ConjuntoMisterios.gozosos, voz: voz),
    );
    await foto('02-abertura-cruz.png');
    expect(find.text('Sinal da cruz'), findsOneWidget);
    expect(find.text('Ouvir · Serena'), findsOneWidget);

    // Segunda dezena, Ave Maria 6: volta acesa até a conta atual.
    final passos = passosDoTerco(ConjuntoMisterios.gozosos);
    final indice = passos.indexWhere(
      (p) => p.dezena == 2 && p.tipo == TipoPassoTerco.aveMaria && p.conta == 6,
    );
    await mostrar(
      TercoScreen(
        store: store,
        conjunto: ConjuntoMisterios.gozosos,
        passoInicial: indice,
        voz: voz,
      ),
    );
    await foto('03-segunda-dezena.png');
    expect(find.text('Ave Maria · 6 de 10'), findsOneWidget);
    // Filtro de idioma embaixo, com os outros botões.
    expect(tester.getCenter(find.text('Português')).dy, greaterThan(650));
    expect(tester.getCenter(find.text('Latim')).dy, greaterThan(650));

    // Pai Nosso da dezena: conta grande azul atual.
    final indicePaiNosso = passos.indexWhere(
      (p) => p.dezena == 2 && p.tipo == TipoPassoTerco.paiNosso,
    );
    await mostrar(
      TercoScreen(
        store: store,
        conjunto: ConjuntoMisterios.gozosos,
        passoInicial: indicePaiNosso,
        voz: voz,
      ),
    );
    await foto('04-pai-nosso-azul.png');
    expect(find.text('Pai Nosso'), findsOneWidget);

    // Mistério anunciado na conta grande.
    final indiceMisterio = passos.indexWhere(
      (p) => p.dezena == 4 && p.tipo == TipoPassoTerco.misterio,
    );
    await mostrar(
      TercoScreen(
        store: store,
        conjunto: ConjuntoMisterios.dolorosos,
        passoInicial: indiceMisterio,
        voz: voz,
      ),
    );
    await foto('05-misterio-doloroso.png');
    expect(find.textContaining('carregando a sua cruz'), findsOneWidget);
    expect(
      find.textContaining('carrega a cruz até o Calvário'),
      findsOneWidget,
    );

    // Primeiro mistério gozoso: leitura, explicação e fruto.
    final indiceAnunciacao = passos.indexWhere(
      (p) => p.dezena == 1 && p.tipo == TipoPassoTerco.misterio,
    );
    await mostrar(
      TercoScreen(
        store: store,
        conjunto: ConjuntoMisterios.gozosos,
        passoInicial: indiceAnunciacao,
        voz: voz,
      ),
    );
    await foto('01-misterio-anunciacao.png');
    expect(find.textContaining('Eis aqui a serva do Senhor'), findsOneWidget);
    expect(find.text('Lc 1,38'), findsOneWidget);
    expect(find.text('Fruto: Humildade'), findsOneWidget);

    // Mistério luminoso com leitura mais longa (Reino).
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
    await foto('02-misterio-reino.png');
    expect(find.textContaining('Reino de Deus está próximo'), findsOneWidget);

    // Mistério glorioso e o mesmo em latim.
    final passosGloriosos = passosDoTerco(ConjuntoMisterios.gloriosos);
    final indiceAssuncao = passosGloriosos.indexWhere(
      (p) => p.dezena == 4 && p.tipo == TipoPassoTerco.misterio,
    );
    await mostrar(
      TercoScreen(
        store: store,
        conjunto: ConjuntoMisterios.gloriosos,
        passoInicial: indiceAssuncao,
        voz: voz,
      ),
    );
    await foto('03-misterio-assuncao.png');
    await mostrar(
      TercoScreen(
        store: store,
        conjunto: ConjuntoMisterios.gloriosos,
        passoInicial: indiceAssuncao,
        idioma: IdiomaOracao.latim,
        voz: voz,
      ),
    );
    await foto('04-misterio-latim.png');
    expect(find.textContaining('Mulier amicta sole'), findsOneWidget);

    // Encerramento na medalha, Salve Rainha.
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
    await foto('06-salve-rainha.png');

    // Credo: oração mais longa, larga sem encostar nas contas.
    final indiceCredo = passos.indexWhere(
      (p) => p.tipo == TipoPassoTerco.credo,
    );
    await mostrar(
      TercoScreen(
        store: store,
        conjunto: ConjuntoMisterios.gozosos,
        passoInicial: indiceCredo,
        voz: voz,
      ),
    );
    await foto('09-credo.png');
    expect(find.text('Credo'), findsOneWidget);

    // Fim: idioma continua embaixo, com Rezar de novo/Voltar.
    await mostrar(
      TercoScreen(
        store: store,
        conjunto: ConjuntoMisterios.gozosos,
        passoInicial: passos.length,
        voz: voz,
      ),
    );
    await foto('08-fim.png');
    expect(find.text('Amém'), findsOneWidget);
    expect(tester.getCenter(find.text('Latim')).dy, greaterThan(650));

    // Deitado, terceira dezena.
    aparelho(const Size(844, 390));
    final indiceDeitado = passos.indexWhere(
      (p) => p.dezena == 3 && p.tipo == TipoPassoTerco.aveMaria && p.conta == 4,
    );
    await mostrar(
      TercoScreen(
        store: store,
        conjunto: ConjuntoMisterios.luminosos,
        passoInicial: indiceDeitado,
        voz: voz,
      ),
    );
    await foto('07-deitado.png');
    await mostrar(
      TercoScreen(
        store: store,
        conjunto: ConjuntoMisterios.luminosos,
        passoInicial: indiceReino,
        voz: voz,
      ),
    );
    await foto('06-misterio-deitado.png');
    expect(find.textContaining('Reino de Deus está próximo'), findsOneWidget);
    expect(find.text('Próxima conta'), findsOneWidget);
    expect(tester.getCenter(find.text('Latim')).dy, greaterThan(300));
    expect(tester.takeException(), isNull);
  });
}
