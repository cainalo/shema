// ignore_for_file: invalid_use_of_visible_for_testing_member
// Prints da 2.16.9: topo do terço só com o ícone dourado da Aparecida.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shema/models.dart';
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
  testWidgets('prints cantos sem novo e evangelho sem quem faz', (
    tester,
  ) async {
    final dir = Directory(
      '/home/hatch/workspace/shema-apk/prints-cantos-evangelho',
    )..createSync(recursive: true);
    addTearDown(tester.view.reset);
    final chave = GlobalKey();
    SharedPreferences.setMockInitialValues({});
    final store = ShemaStore();
    await store.carregar();
    store.preparacoes = [
      Preparacao.teminha(id: 't', nome: 'Teminha — X', tema: 'X'),
    ];
    ShemaSom.instancia.ligado = false;
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    const inset = FakeViewPadding(top: 28, bottom: 48);
    tester.view.padding = inset;
    tester.view.viewPadding = inset;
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

    Future<void> mostrar(Widget tela) async {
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

    // Escolher canto na Preparação: sem Escrever outro canto, sem 242 cantos
    await mostrar(PreparacaoScreen(store: store));
    await tester.tap(find.text('Teminha — X'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Canto de entrada'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Escolher canto'));
    await tester.pumpAndSettle();
    expect(find.text('Escrever outro canto'), findsNothing);
    expect(find.text('242 cantos'), findsNothing);
    await foto('01-escolher-canto-sem-novo.png');
    // Fim da lista: último canto, sem contagem
    for (var i = 0; i < 30; i++) {
      await tester.drag(find.byType(ListView), const Offset(0, -3000));
      await tester.pump(const Duration(milliseconds: 120));
    }
    await tester.pumpAndSettle();
    expect(find.text('242 cantos'), findsNothing);
    await foto('02-fim-lista-cantos.png');
    // Evangelho sem Quem faz
    await mostrar(PreparacaoScreen(store: store));
    await tester.tap(find.text('Teminha — X'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Evangelho'), 200);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Evangelho').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.auto_stories));
    await tester.pumpAndSettle();
    expect(find.text('Escolher leitura'), findsOneWidget);
    expect(find.text('Quem faz'), findsNothing);
    await foto('03-evangelho-sem-quem-faz.png');

    // Eucaristia do domingo: segunda leitura com referência e
    // toque na referência abre a leitura completa.
    await mostrar(PreparacaoScreen(store: store));
    await tester.tap(find.bySemanticsLabel('Nova preparação'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eucaristia'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('2ª leitura'), 200);
    await tester.pumpAndSettle();
    final segunda = store.preparacoes
        .firstWhere((p) => p.tipo == 'eucaristia')
        .partes
        .firstWhere((p) => p.nome == '2ª leitura');
    expect(segunda.referencia, isNotEmpty);
    await foto('04-eucaristia-segunda-leitura.png');
    await tester.tap(find.text('2ª leitura'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.menu_book).last);
    await tester.pumpAndSettle();
    await tester.tap(
      find.textContaining(segunda.referencia.split(' ou ').first).first,
    );
    await tester.pumpAndSettle();
    await foto('05-leitura-completa.png');

    // Liturgia sem card nenhum (aprovado pelo Cainã).
    await mostrar(LiturgiaScreen(store: store, data: DateTime(2026, 12, 27)));
    await foto('06-liturgia-sem-cards.png');
    await tester.drag(find.byType(ListView), const Offset(0, -700));
    await tester.pumpAndSettle();
    await foto('07-liturgia-sem-cards-rolada.png');

    await mostrar(PreparacaoScreen(store: store));
    await tester.tap(find.bySemanticsLabel('Nova preparação'));
    await tester.pumpAndSettle();
    await foto('08-nova-preparacao-modal.png');
    expect(tester.takeException(), isNull);
  });
}
