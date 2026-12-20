// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shema/marca.dart';
import 'package:shema/roteiro_arte.dart';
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
    // Sem plugin de áudio no harness: canais respondem vazio.
    final mensageiro =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    for (final canal in [
      'xyz.luan/audioplayers.global',
      'xyz.luan/audioplayers',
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
  });

  testWidgets('prints 2.1.0 para aprovação', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = ShemaStore();
    await store.carregar();
    store.perfil.nome = 'Cainã';
    ShemaSom.instancia.ligado = false;
    final chave = GlobalKey();
    final dir = Directory('/home/hatch/workspace/shema-apk/prints-v210')
      ..createSync(recursive: true);

    Future<void> foto(
      Widget tela,
      String nome, [
      Size tamanho = const Size(390, 844),
    ]) async {
      tester.view.physicalSize = tamanho;
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(
        MaterialApp(
          key: UniqueKey(),
          theme: shemaTheme(),
          builder: (context, child) =>
              RepaintBoundary(key: chave, child: child),
          home: tela,
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await tester.pump();
      final boundary =
          chave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final futuro = boundary.toImage(pixelRatio: 2);
      await tester.runAsync(() async {
        final imagem = await futuro;
        final bytes = await imagem.toByteData(format: ui.ImageByteFormat.png);
        await File('${dir.path}/$nome.png')
            .writeAsBytes(bytes!.buffer.asUint8List());
      });
    }

    Future<void> assentar() async {
      for (var i = 0; i < 25; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> capturar(String nome) async {
      await assentar();
      await tester.pump();
      final boundary =
          chave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final futuro = boundary.toImage(pixelRatio: 2);
      await tester.runAsync(() async {
        final imagem = await futuro;
        final bytes = await imagem.toByteData(format: ui.ImageByteFormat.png);
        await File('${dir.path}/$nome.png')
            .writeAsBytes(bytes!.buffer.asUint8List());
      });
    }

    await foto(const FolhaDaMarca(), '00-marca');
    await foto(
      AberturaShema(agora: DateTime(2026, 12, 20), aoEntrar: () {}),
      '01-abertura',
    );
    await foto(
      HomeScreen(store: store, agora: DateTime(2026, 12, 20)),
      '02-liturgia-inicial',
    );
    await foto(
      HomeScreen(store: store, agora: DateTime(2026, 12, 20)),
      '03-liturgia-deitado',
      const Size(844, 390),
    );

    // Páginas principais pelo gesto lateral.
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(
      MaterialApp(
        theme: shemaTheme(),
        builder: (context, child) => RepaintBoundary(key: chave, child: child),
        home: HomeScreen(store: store, agora: DateTime(2026, 12, 20)),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));
    for (final (rotulo, nome) in [
      ('Preparação', '05-preparacao'),
      ('Cantos', '06-cantos'),
      ('Bíblia', '07-biblia'),
    ]) {
      await tester.tap(find.bySemanticsLabel(rotulo));
      await capturar(nome);
    }

    // Liturgia em si: tocar em Entrar na liturgia.
    await tester.pumpWidget(
      MaterialApp(
        theme: shemaTheme(),
        builder: (context, child) => RepaintBoundary(key: chave, child: child),
        home: HomeScreen(
          key: UniqueKey(),
          store: store,
          agora: DateTime(2026, 12, 20),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.text('Entrar na liturgia'));
    await capturar('04-liturgia-em-si');

    final roteiro = RoteiroCelebracao(
      titulo: 'Celebração do teminha',
      tema: 'Vida',
      dataHora: DateTime(2026, 12, 26, 19, 30),
      linhas: [
        for (var i = 1; i <= 14; i++)
          LinhaRoteiro(
            'Parte $i da celebração',
            i.isEven ? 'Canto de resposta · Cainã' : 'Monição · Maria',
            i.isEven ? 'canto-resposta' : 'monicao',
            i.isEven ? 'Branco' : '',
          ),
      ],
    );
    await foto(ArteRoteiroScreen(roteiro: roteiro), '08-arte-14-partes');
    await foto(
      ArteRoteiroScreen(roteiro: roteiro),
      '09-arte-tela-baixa',
      const Size(360, 640),
    );
  });
}
