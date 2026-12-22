// Prints para aprovação (2026-12-22): lista de orações com
// cards transparentes e cada oração sem card atrás.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shema/biblia.dart';
import 'package:shema/biblia_marcacoes.dart';
import 'package:shema/oracoes.dart';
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
    for (final canal in [
      'dev.steenbakker.mobile_scanner/scanner/deviceOrientation',
      'dev.steenbakker.mobile_scanner/scanner/event',
    ]) {
      mensageiro.setMockStreamHandler(
        EventChannel(canal),
        MockStreamHandler.inline(onListen: (a, s) {}),
      );
    }
  });

  testWidgets('prints orações cards transparentes e oração sem card', (
    tester,
  ) async {
    final dir = Directory(
      '/home/hatch/workspace/shema-apk/prints-oracoes-cards',
    )..createSync(recursive: true);
    addTearDown(tester.view.reset);
    final chave = GlobalKey();
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({});
    final store = ShemaStore();
    await store.carregar();
    ShemaSom.instancia.ligado = false;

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

    Future<void> mostrar(Widget tela, Size tamanho) async {
      tester.view.physicalSize = tamanho;
      tester.view.devicePixelRatio = 1;
      const inset = FakeViewPadding(top: 28, bottom: 48);
      tester.view.padding = inset;
      tester.view.viewPadding = inset;
      await tester.pumpWidget(
        MaterialApp(
          key: UniqueKey(),
          theme: shemaTheme(),
          builder: (c, child) => RepaintBoundary(key: chave, child: child),
          home: tela,
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 600)),
      );
      await tester.pump();
    }

    const emPe = Size(390, 844);
    const deitado = Size(844, 390);
    final longa = oracoesConhecidas.reduce(
      (a, b) => a.portugues.length > b.portugues.length ? a : b,
    );

    await mostrar(
      OracoesScreen(store: store, agora: DateTime(2026, 12, 22)),
      emPe,
    );
    await foto('01-lista-oracoes-cards-transparentes.png');
    await mostrar(OracaoScreen(store: store, oracao: oracaoAveMaria), emPe);
    await foto('02-ave-maria-sem-card.png');
    await mostrar(OracaoScreen(store: store, oracao: longa), emPe);
    await foto('03-oracao-longa-sem-card.png');
    await mostrar(
      OracoesScreen(store: store, agora: DateTime(2026, 12, 22)),
      deitado,
    );
    await foto('04-lista-oracoes-deitado.png');
    await mostrar(OracaoScreen(store: store, oracao: oracaoCredo), deitado);
    await foto('05-credo-deitado-sem-card.png');

    // Bíblia: abre sem histórico e o Continuar aparece depois
    // (histórico carregando) — Antigo Testamento/Gênesis não
    // podem ficar por baixo de Buscar/Marcações/Histórico.
    await mostrar(BibliaScreen(store: store), emPe);
    await foto('06-biblia-sem-continuar.png');
    await tester.runAsync(
      () => BibliaMarcacoes.instancia.registrarLeitura(
        const Versiculo(
          1,
          5,
          'Houve, nos dias de Herodes, rei da Judeia, um sacerdote '
          'chamado Zacarias, do turno de Abias.',
          livroCodigo: 'LUC',
          livroNome: 'Lucas',
          livroAbrev: 'Lc',
        ),
      ),
    );
    await foto('07-biblia-com-continuar-sem-sobreposicao.png');
    await tester.drag(find.byType(ListView).last, const Offset(0, -320));
    await tester.pump(const Duration(milliseconds: 350));
    await foto('08-biblia-rolando.png');
    tester.takeException();
  });
}
