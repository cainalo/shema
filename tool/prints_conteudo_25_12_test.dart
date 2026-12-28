// ignore_for_file: invalid_use_of_visible_for_testing_member
// Prints 2026-12-25: conteúdo acumulado das rotinas de 23–25/12 —
// 1Cor/2Cor com chama, Basílio e Gregório pelos chips de 2/1,
// Raimundo de Penafort e as 9 orações novas na lista e abertas.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shema/biblia.dart';
import 'package:shema/oracoes.dart';
import 'package:shema/screens.dart';
import 'package:shema/sound.dart';
import 'package:shema/store.dart';
import 'package:shema/tempo_liturgico.dart';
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
  });

  testWidgets('prints conteúdo 23-25/12', (tester) async {
    SharedPreferences.setMockInitialValues({});
    ShemaSom.instancia.aoTocarTeste = (_) {};
    ShemaSom.instancia.ligado = false;
    final store = ShemaStore();
    await store.carregar();
    final chave = GlobalKey();
    final dir = Directory(
      '/home/hatch/workspace/shema-apk/prints-conteudo-25-12',
    )..createSync(recursive: true);
    addTearDown(tester.view.reset);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    const inset = FakeViewPadding(top: 28, bottom: 48);
    tester.view.padding = inset;
    tester.view.viewPadding = inset;

    Future<void> fotoAtual(String nome) async {
      for (var i = 0; i < 18; i++) {
        await tester.pump(const Duration(milliseconds: 90));
      }
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await tester.pump();
      final fronteira =
          chave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final futuro = fronteira.toImage(pixelRatio: 2);
      await tester.runAsync(() async {
        final imagem = await futuro;
        final bytes = await imagem.toByteData(format: ui.ImageByteFormat.png);
        File('${dir.path}/$nome.png')
            .writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }

    Future<void> foto(Widget tela, String nome) async {
      await tester.pumpWidget(
        MaterialApp(
          key: ValueKey(nome),
          theme: shemaTheme(),
          builder: (context, child) =>
              RepaintBoundary(key: chave, child: child),
          home: tela,
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await fotoAtual(nome);
      // ignore: avoid_print
      print('PRINT $nome');
    }

    final biblia = (await tester.runAsync(() => Biblia.carregar()))!;
    // ignore: avoid_print
    print('PRINT biblia carregada');

    // 1 Coríntios completo (25/12): capítulo 13 com chamas.
    await foto(
      LeituraBibliaScreen(
        titulo: '1 Coríntios 13',
        versiculos: biblia.resolver('1Cor 13,1-13'),
        store: store,
      ),
      '01-1corintios-13-chama',
    );
    // Chama do comentário é desenho próprio junto ao versículo.

    // 2 Coríntios completo (24/12): capítulo 5 com chamas.
    await foto(
      LeituraBibliaScreen(
        titulo: '2 Coríntios 5',
        versiculos: biblia.resolver('2Cor 5,14-21'),
        store: store,
      ),
      '02-2corintios-5-chama',
    );
    // Chama do comentário é desenho próprio junto ao versículo.

    // 2/1 separados: Basílio abre, chip troca para Gregório.
    await foto(
      HistoriaSantoScreen(
        key: const ValueKey('basilio'),
        decoracao: decoracaoDoDia(DateTime(2027, 1, 2)),
        santoNome: 'São Basílio Magno',
      ),
      '03-basilio-perfil-chips',
    );
    expect(find.text('São Gregório Nazianzeno'), findsWidgets);
    await tester.tap(find.text('São Gregório Nazianzeno').last);
    await tester.pump(const Duration(milliseconds: 600));
    await fotoAtual('04-gregorio-nazianzeno-perfil');
    expect(find.textContaining('@gregorio'), findsWidgets);

    // Raimundo de Penafort (7/1).
    await foto(
      HistoriaSantoScreen(
        key: const ValueKey('raimundo'),
        decoracao: decoracaoDoDia(DateTime(2027, 1, 7)),
        santoNome: 'São Raimundo de Penafort',
      ),
      '05-raimundo-de-penafort-perfil',
    );

    // Orações novas na lista: páginas 4 e 5 (19 antigas + 9 novas).
    await foto(OracoesScreen(store: store), '06-oracoes-lista-inicio');
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byIcon(Icons.chevron_right));
      await tester.pump(const Duration(milliseconds: 400));
    }
    await fotoAtual('07-oracoes-novas-lista-1');
    expect(find.textContaining('São Miguel'), findsWidgets);
    await tester.tap(find.byIcon(Icons.chevron_right));
    await tester.pump(const Duration(milliseconds: 400));
    await fotoAtual('08-oracoes-novas-lista-2');
    expect(find.textContaining('Te Deum'), findsWidgets);

    // Te Deum aberto a partir da lista.
    await tester.tap(find.textContaining('Te Deum —').first);
    await tester.pump(const Duration(milliseconds: 600));
    await fotoAtual('09-te-deum-aberto');
    expect(find.textContaining('A vós, ó Deus, louvamos'), findsWidgets);

    // São Miguel Arcanjo aberto direto.
    await foto(
      OracaoScreen(store: store, oracao: oracaoPorId('sao-miguel-arcanjo')),
      '10-sao-miguel-arcanjo-aberto',
    );
    expect(find.textContaining('defendei-nos no combate'), findsWidgets);
    // OracaoScreen.dispose para a voz: no harness o audioplayers
    // não tem plugin, e esse MissingPluginException é esperado.
    final excecao = tester.takeException();
    expect(
      excecao == null || excecao.toString().contains('MissingPluginException'),
      isTrue,
      reason: '$excecao',
    );
  });
}
