// ignore_for_file: invalid_use_of_visible_for_testing_member
// Prints 2026-12-22: perfil social do santo.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
  setUpAll(_fontes);

  testWidgets('prints São João Câncio', (tester) async {
    SharedPreferences.setMockInitialValues({});
    ShemaSom.instancia.aoTocarTeste = (_) {};
    final store = ShemaStore();
    await store.carregar();
    final chave = GlobalKey();
    final dir = Directory('/home/hatch/workspace/shema-apk/prints-joao-cancio')
      ..createSync(recursive: true);

    Future<void> fotoAtual(String nome) async {
      for (var i = 0; i < 4; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 300)),
        );
        await tester.pump(const Duration(milliseconds: 300));
      }
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 2000)),
      );
      await tester.pump();
      await tester.runAsync(() async {
        final boundary =
            chave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final imagem = await boundary.toImage(pixelRatio: 2);
        final bytes = await imagem.toByteData(format: ui.ImageByteFormat.png);
        await File('${dir.path}/$nome.png')
            .writeAsBytes(bytes!.buffer.asUint8List());
      });
    }

    Future<void> foto(Widget tela, String nome) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(
        MaterialApp(
          theme: shemaTheme(),
          builder: (context, child) =>
              RepaintBoundary(key: chave, child: child),
          home: tela,
        ),
      );
      await fotoAtual(nome);
    }

    final hoje = decoracaoDoDia(DateTime(2026, 12, 23));
    await foto(
      HistoriaSantoScreen(
        key: const ValueKey('cancio'),
        decoracao: hoje,
        santoNome: 'São João Câncio',
      ),
      '01-joao-cancio-perfil',
    );
    // Stories do dia a dia: três cenas diferentes.
    await tester.tap(find.text('Bom dia'));
    await tester.pump(const Duration(milliseconds: 600));
    await fotoAtual('03-joao-cancio-story-bom-dia');
    await tester.tap(find.byIcon(Icons.close));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.text('Aula'));
    await tester.pump(const Duration(milliseconds: 600));
    await fotoAtual('04-joao-cancio-story-aula');
    await tester.tap(find.byIcon(Icons.close));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.text('Rua'));
    await tester.pump(const Duration(milliseconds: 600));
    await fotoAtual('06-joao-cancio-story-rua');
    await tester.tap(find.byIcon(Icons.close));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.drag(
      find.byType(SingleChildScrollView).last,
      const Offset(0, -700),
    );
    await fotoAtual('02-joao-cancio-feed');
    // Aba História.
    await tester.drag(
      find.byType(SingleChildScrollView).last,
      const Offset(0, 1400),
    );
    await tester.pump(const Duration(milliseconds: 2000));
    final historia = find.text('História');
    if (historia.evaluate().isNotEmpty) {
      await tester.ensureVisible(historia.last);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(historia.last, warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 600));
      await fotoAtual('05-joao-cancio-historia');
    }
  });
}
