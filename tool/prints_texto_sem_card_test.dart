// ignore_for_file: invalid_use_of_visible_for_testing_member
// Prints 2026-12-22: textos do santo e da Bíblia sem card de
// fundo, texto corrido com rolagem vertical (pedido do Cainã).
// Rodar com --dart-define=PREFIXO=antes|depois.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shema/biblia.dart';
import 'package:shema/screens.dart';
import 'package:shema/store.dart';
import 'package:shema/tempo_liturgico.dart';
import 'package:shema/theme.dart';

const _prefixo = String.fromEnvironment('PREFIXO', defaultValue: 'depois');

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

  testWidgets('prints texto sem card', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = ShemaStore();
    await store.carregar();
    final chave = GlobalKey();
    final dir = Directory(
      '/home/hatch/workspace/shema-apk/prints-texto-sem-card',
    )..createSync(recursive: true);

    Future<void> fotoAtual(String nome) async {
      await tester.pump(const Duration(milliseconds: 400));
      await tester.runAsync(() async {
        final boundary =
            chave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final imagem = await boundary.toImage(pixelRatio: 2);
        final bytes = await imagem.toByteData(format: ui.ImageByteFormat.png);
        await File('${dir.path}/$_prefixo-$nome.png')
            .writeAsBytes(bytes!.buffer.asUint8List());
      });
    }

    Future<void> foto(Widget tela, String nome) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(
        MaterialApp(
          key: UniqueKey(),
          theme: shemaTheme(),
          home: RepaintBoundary(key: chave, child: tela),
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 400)),
      );
      await fotoAtual(nome);
    }

    final francisco = decoracaoDoDia(DateTime(2026, 10, 4));
    await foto(
      HistoriaSantoScreen(
        decoracao: francisco,
        santoNome: 'São Francisco de Assis',
      ),
      '01-santo-topo',
    );
    // Rolagem vertical do texto corrido (antes: não rolava,
    // paginava; o arrasto aqui só prova o depois).
    final rolagem = find.byType(SingleChildScrollView);
    if (rolagem.evaluate().isNotEmpty) {
      await tester.drag(rolagem.first, const Offset(0, -520));
      await tester.pump(const Duration(milliseconds: 600));
    }
    await fotoAtual('02-santo-rolando');

    final biblia = await tester.runAsync(() => Biblia.carregar());
    final mateus = biblia!.porCodigo('MAT')!;
    await foto(
      LeituraBibliaScreen(
        titulo: 'Mateus 5',
        versiculos: mateus.versiculosDoCapitulo(5),
        livro: mateus,
        capitulo: 5,
        store: store,
      ),
      '03-biblia-capitulo',
    );
  });
}
