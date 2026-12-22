// ignore_for_file: invalid_use_of_visible_for_testing_member
// Prints: páginas principais da barra inferior sem a setinha de
// voltar (Cainã, 2026-12-22), mesmo empilhadas sobre outra tela
// — era assim que a setinha aparecia e não fazia nada útil.
// A tela de detalhe de controle mantém a setinha.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shema/screens.dart';
import 'package:shema/store.dart';
import 'package:shema/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
      '/home/hatch/workspace/shema/assets/fontes/NotoSerif-Bold.ttf',
      '/home/hatch/workspace/shema/assets/fontes/NotoSerif-BoldItalic.ttf',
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
  testWidgets('prints paginas principais sem setinha', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final dir = Directory('/home/hatch/workspace/shema-apk/prints-sem-setinha')
      ..createSync(recursive: true);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final store = ShemaStore();
    await store.carregar();

    Future<void> foto(String nome) async {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 400)),
      );
      await tester.pump(const Duration(milliseconds: 400));
      await tester.runAsync(() async {
        final f = tester.renderObject<RenderRepaintBoundary>(
          find.byType(RepaintBoundary).first,
        );
        final im = await f.toImage(pixelRatio: 2);
        final b = await im.toByteData(format: ui.ImageByteFormat.png);
        File('${dir.path}/$nome').writeAsBytesSync(b!.buffer.asUint8List());
      });
    }

    // Empilha a página sobre uma tela qualquer: canPop fica true,
    // como quando a área era aberta por cima de outra tela.
    Future<void> empilhar(Widget pagina) async {
      final navegador = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        RepaintBoundary(
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: shemaTheme(),
            navigatorKey: navegador,
            home: const Scaffold(body: SizedBox.expand()),
          ),
        ),
      );
      navegador.currentState!.push(
        MaterialPageRoute<void>(builder: (_) => pagina),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    await empilhar(PreparacaoScreen(store: store));
    expect(find.byIcon(Icons.arrow_back), findsNothing);
    await foto('01-preparacao-sem-setinha.png');

    final baseFicha = Directory.systemTemp.createTempSync('shema-setinha');
    await empilhar(CantosScreen(store: store, baseFicha: baseFicha));
    expect(find.byIcon(Icons.arrow_back), findsNothing);
    await foto('02-cantos-sem-setinha.png');

    await empilhar(OracoesScreen(store: store, agora: DateTime(2026, 12, 22)));
    expect(find.byIcon(Icons.arrow_back), findsNothing);
    await foto('03-oracoes-sem-setinha.png');

    await tester.runAsync(() async {
      await empilhar(BibliaScreen(store: store));
      await Future<void>.delayed(const Duration(seconds: 2));
    });
    await tester.pump();
    expect(find.byIcon(Icons.arrow_back), findsNothing);
    await foto('04-biblia-sem-setinha.png');

    // Controle: tela de detalhe continua com a setinha.
    await empilhar(
      const Scaffold(
        body: FundoShema(
          child: Padding(
            padding: EdgeInsets.fromLTRB(18, 8, 18, 18),
            child: Cabecalho(titulo: 'Detalhe'),
          ),
        ),
      ),
    );
    expect(find.byIcon(Icons.arrow_back), findsOneWidget);
    await foto('05-detalhe-com-setinha.png');
  });
}
