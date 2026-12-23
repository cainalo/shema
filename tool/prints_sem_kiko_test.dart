// Prints da 2.16.9: topo do terço só com o ícone dourado da Aparecida.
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

  testWidgets('prints terço contas clicáveis e voltar embaixo', (tester) async {
    final dir = Directory(
      '/home/hatch/workspace/shema-apk/prints-sem-kiko',
    )..createSync(recursive: true);
    addTearDown(tester.view.reset);
    final chave = GlobalKey();
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({});
    final store = ShemaStore();
    await store.carregar();
    ShemaSom.instancia.ligado = false;
    final voz = _VozFalsa();
    void aparelho(Size tamanho) {
      tester.view.physicalSize = tamanho;
      tester.view.devicePixelRatio = 1;
      final inset = tamanho.width > tamanho.height
          ? const FakeViewPadding(top: 24, left: 48, right: 48)
          : const FakeViewPadding(top: 28, bottom: 48);
      tester.view.padding = inset;
      tester.view.viewPadding = inset;
    }

    Future<void> foto(String nome) async {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 1500)),
      );
      for (var i = 0; i < 18; i++) {
        await tester.pump(const Duration(milliseconds: 90));
      }
      var fronteira =
          chave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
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
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 4000)),
      );
      await tester.pump();
    }

    aparelho(const Size(390, 844));
    await mostrar(OracoesScreen(store: store, voz: voz));
    await foto('01-oracoes-sem-kiko.png');
    await mostrar(TercoInicioScreen(store: store, voz: voz));
    await foto('02-terco-inicio-sem-kiko.png');
    await mostrar(PreparacaoScreen(store: store));
    await foto('03-preparacao-sem-kiko.png');
    await mostrar(LiturgiaScreen(store: store, data: DateTime(2026, 12, 23)));
    await foto('04-liturgia-sem-kiko.png');
    await mostrar(
      OracaoScreen(store: store, oracao: oracaoAveMaria, voz: voz),
    );
    await foto('05-oracao-aberta-sem-kiko.png');
    const alvos = <(ConjuntoMisterios, int, String)>[
      (ConjuntoMisterios.gozosos, 1, '06-misterio-gozosos-1-anunciacao.png'),
      (ConjuntoMisterios.gozosos, 2, '07-misterio-gozosos-2-visitacao.png'),
      (ConjuntoMisterios.luminosos, 1, '08-misterio-luminosos-1-batismo.png'),
      (ConjuntoMisterios.dolorosos, 5, '09-misterio-dolorosos-5-crucificacao.png'),
      (ConjuntoMisterios.gloriosos, 1, '10-misterio-gloriosos-1-ressurreicao.png'),
    ];
    for (final (conjunto, dezena, nome) in alvos) {
      final passos = passosDoTerco(conjunto);
      final misterio = passos.indexWhere(
        (p) => p.tipo == TipoPassoTerco.misterio && p.dezena == dezena,
      );
      await mostrar(
        TercoScreen(
          store: store,
          conjunto: conjunto,
          passoInicial: misterio,
          voz: voz,
        ),
      );
      await foto(nome);
    }
    await mostrar(EditorPersonagemScreen(store: store));
    await foto('11-avatar-igual.png');
    expect(tester.takeException(), isNull);
  });
}
