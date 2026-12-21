// Prints da 2.12.0: comentários e cantos ligados aos versículos —
// ícones na leitura, folha do versículo e citação na página do canto.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shema/biblia.dart';
import 'package:shema/icones_versiculo.dart';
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

  testWidgets('prints 2.12.0 comentários e cantos na Bíblia', (tester) async {
    final dir = Directory('/home/hatch/workspace/shema-apk/prints-v2120')
      ..createSync(recursive: true);
    addTearDown(tester.view.reset);
    final chave = GlobalKey();
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({});
    final store = ShemaStore();
    await store.carregar();
    store.perfil.nome = 'Cainã';
    ShemaSom.instancia.ligado = false;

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

    final biblia = await tester.runAsync(Biblia.carregar);
    final mateus = biblia!.porCodigo('MAT')!;
    final lucas = biblia.porCodigo('LUK')!;
    final salmos = biblia.porCodigo('PSA')!;

    // Bíblia com os dois ícones: chama dourada (comentário) e nota
    // azul (canto) no fim dos versículos de Mateus 5.
    aparelho(const Size(390, 844));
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
    await foto('01-biblia-icones.png');
    expect(find.byType(IconeComentarioVersiculo), findsWidgets);
    expect(find.byType(IconeCantoVersiculo), findsWidgets);

    // Folha do versículo 13: comentário e canto da passagem.
    await tester.ensureVisible(find.byType(IconeComentarioVersiculo).at(12));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byType(IconeComentarioVersiculo).at(12));
    await foto('02-folha-comentario-canto.png');
    expect(find.text('Comentário do Shemá'), findsOneWidget);
    expect(find.text('Vós sois a luz do mundo'), findsWidgets);

    // Tocar no canto abre a página dele, com a citação.
    await tester.tap(find.text('Vós sois a luz do mundo').last);
    await foto('03-pagina-canto-citacao.png');
    expect(find.text('Mt 5,13-16'), findsOneWidget);

    // Lucas 1 no Magnificat: folha com comentário e canto, e a
    // página do Magnificat com Lc 1,46-55.
    await mostrar(
      LeituraBibliaScreen(
        key: UniqueKey(),
        titulo: 'Lucas 1',
        versiculos: lucas.versiculosDoCapitulo(1),
        livro: lucas,
        capitulo: 1,
        versiculoInicial: 46,
        store: store,
      ),
    );
    await foto('04-biblia-lucas1.png');
    // Ícones de comentário de Lc 1: 26-38, 39-45, 46-55, 67-79;
    // o do versículo 46 é o de índice 20.
    await tester.ensureVisible(find.byType(IconeComentarioVersiculo).at(20));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byType(IconeComentarioVersiculo).at(20));
    await foto('05-folha-magnificat.png');
    expect(find.text('Magnificat'), findsWidgets);
    await tester.tap(find.text('Magnificat').last);
    await foto('06-pagina-magnificat.png');
    expect(find.text('Lc 1,46-55'), findsOneWidget);

    // Salmo 23: só canto, sem comentário nesta leva.
    await mostrar(
      LeituraBibliaScreen(
        key: UniqueKey(),
        titulo: 'Salmos 23',
        versiculos: salmos.versiculosDoCapitulo(23),
        livro: salmos,
        capitulo: 23,
      ),
    );
    await foto('07-biblia-salmo23.png');
    await tester.tap(find.byType(IconeCantoVersiculo).first);
    await foto('08-folha-so-canto.png');
    expect(find.text('O Senhor é meu pastor'), findsWidgets);

    // Deitado: folha do versículo sem corte.
    aparelho(const Size(844, 390));
    await mostrar(
      LeituraBibliaScreen(
        key: UniqueKey(),
        titulo: 'Mateus 5',
        versiculos: mateus.versiculosDoCapitulo(5),
        livro: mateus,
        capitulo: 5,
        versiculoInicial: 13,
        store: store,
      ),
    );
    await foto('09-biblia-deitado.png');
    await tester.ensureVisible(find.byType(IconeComentarioVersiculo).at(12));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byType(IconeComentarioVersiculo).at(12));
    await foto('10-folha-deitado.png');

    expect(tester.takeException(), isNull);
  });
}
