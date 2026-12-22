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

  testWidgets('prints perfil do santo', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = ShemaStore();
    await store.carregar();
    final chave = GlobalKey();
    final dir = Directory('/home/hatch/workspace/shema-apk/prints-santo-perfil')
      ..createSync(recursive: true);

    Future<void> fotoAtual(String nome) async {
      await tester.pump(const Duration(milliseconds: 500));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 400)),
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

    final francisco = decoracaoDoDia(DateTime(2026, 10, 4));
    await foto(
      HistoriaSantoScreen(
        decoracao: francisco,
        santoNome: 'São Francisco de Assis',
      ),
      '01-francisco-perfil',
    );
    // Story aberto direto do topo.
    await tester.tap(find.text('Conversão'));
    await tester.pump(const Duration(milliseconds: 600));
    await fotoAtual('03-story-conversao');
    await tester.tapAt(const Offset(320, 500));
    await tester.pump(const Duration(milliseconds: 400));
    await fotoAtual('04-story-renuncia');
    await tester.tap(find.byIcon(Icons.close));
    await tester.pump(const Duration(milliseconds: 600));
    // Feed rolando.
    await tester.drag(
      find.byType(SingleChildScrollView).last,
      const Offset(0, -700),
    );
    await fotoAtual('02-francisco-feed');

    // Santo sem imagem: Teresinha (monograma) e um da base comum.
    final teresinha = decoracaoDoDia(DateTime(2026, 10, 1));
    await foto(
      HistoriaSantoScreen(
        key: const ValueKey('teresinha'),
        decoracao: teresinha,
        santoNome: 'Santa Teresinha do Menino Jesus',
      ),
      '05-teresinha-sem-imagem',
    );
    final cancIO = decoracaoDoDia(DateTime(2026, 12, 23));
    await foto(HistoriaSantoScreen(key: const ValueKey('base'), decoracao: cancIO), '06-santo-da-base');
  });
}
