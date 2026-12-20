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
      loader.addFont(
        Future.value(ByteData.sublistView(await f.readAsBytes())),
      );
      alguma = true;
    }
    if (alguma) await loader.load();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(_fontes);

  testWidgets('prints 2.0.0 para aprovação', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = ShemaStore();
    await store.carregar();
    store.perfil.nome = 'Cainã';
    final chave = GlobalKey();
    final dir = Directory('/home/hatch/workspace/shema-apk/prints-v200')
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
          theme: shemaTheme(),
          home: RepaintBoundary(key: chave, child: tela),
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await tester.pump();
      await tester.runAsync(() async {
        final boundary =
            chave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final imagem = await boundary.toImage(pixelRatio: 2);
        final bytes = await imagem.toByteData(format: ui.ImageByteFormat.png);
        await File('${dir.path}/$nome.png').writeAsBytes(
          bytes!.buffer.asUint8List(),
        );
      });
    }

    await foto(const FolhaDaMarca(), '00-marca');
    await foto(
      AberturaShema(agora: DateTime(2026, 12, 20), aoEntrar: () {}),
      '01-abertura',
    );
    await foto(HomeScreen(store: store), '02-inicio');
    await foto(
      HomeScreen(store: store),
      '03-inicio-deitado',
      const Size(844, 390),
    );

    // Páginas principais pelo gesto lateral.
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(
      MaterialApp(
        theme: shemaTheme(),
        home: RepaintBoundary(key: chave, child: HomeScreen(store: store)),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));
    for (final nome in ['04-liturgia', '05-preparacao', '06-cantos', '07-biblia']) {
      await tester.drag(find.byType(PageView), const Offset(-385, 0));
      await tester.pump(const Duration(milliseconds: 1400));
      await tester.runAsync(() async {
        final boundary =
            chave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final imagem = await boundary.toImage(pixelRatio: 2);
        final bytes = await imagem.toByteData(format: ui.ImageByteFormat.png);
        await File('${dir.path}/$nome.png').writeAsBytes(
          bytes!.buffer.asUint8List(),
        );
      });
    }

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
