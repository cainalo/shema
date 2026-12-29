// ignore_for_file: invalid_use_of_visible_for_testing_member
// Prints 2026-12-22: perfil social do santo.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
  setUpAll(_fontes);

  testWidgets('prints conteudo 2.40.0', (tester) async {
    SharedPreferences.setMockInitialValues({});
    ShemaSom.instancia.aoTocarTeste = (_) {};
    final store = ShemaStore();
    await store.carregar();
    final chave = GlobalKey();
    final dir = Directory('/home/hatch/workspace/shema-apk/prints-2400')
      ..createSync(recursive: true);

    Future<void> fotoAtual(String nome) async {
      for (var i = 0; i < 4; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 300)),
        );
        await tester.pump(const Duration(milliseconds: 300));
      }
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

    final dia = decoracaoDoDia(DateTime(2027, 1, 26));
    await foto(
      HistoriaSantoScreen(
        key: const ValueKey('timoteo'),
        decoracao: dia,
        santoNome: 'São Timóteo',
      ),
      '01-timoteo-perfil',
    );
    await foto(
      HistoriaSantoScreen(
        key: const ValueKey('angela'),
        decoracao: decoracaoDoDia(DateTime(2027, 1, 27)),
        santoNome: 'Santa Ângela Mérici',
      ),
      '02-angela-merici-perfil',
    );
    await foto(
      OracaoScreen(store: store, oracao: oracaoStabatMater),
      '03-stabat-mater',
    );
    await foto(
      OracaoScreen(store: store, oracao: oracaoLaudaSion),
      '04-lauda-sion',
    );
  });
}
