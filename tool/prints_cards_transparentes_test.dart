// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:shema/cantos_caminho.dart';
import 'package:shema/ficha_canto.dart';
import 'package:shema/marca.dart';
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
  testWidgets('prints cards transparentes e versoes', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final dir = Directory(
      '/home/hatch/workspace/shema-apk/prints-cards-transparentes',
    )..createSync(recursive: true);
    final base = Directory.systemTemp.createTempSync('shema-prints-cards');
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    Future<void> foto(String nome) async {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 500)),
      );
      await tester.pump(const Duration(milliseconds: 500));
      await tester.runAsync(() async {
        final f = tester.renderObject<RenderRepaintBoundary>(
          find.byType(RepaintBoundary).first,
        );
        final im = await f.toImage(pixelRatio: 2);
        final b = await im.toByteData(format: ui.ImageByteFormat.png);
        File('${dir.path}/$nome').writeAsBytesSync(b!.buffer.asUint8List());
      });
    }

    Widget moldura(Widget home) => RepaintBoundary(
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: shemaTheme(),
        home: home,
      ),
    );

    const canto = CantoCaminho(
      nome: 'A cordeira de Deus',
      etapa: 'Pré-catecumenato',
      cor: 'Branco',
    );
    const digital = FichaDigital(
      titulo: 'A CORDEIRA DE DEUS',
      referencia: 'Mateus 1, 18ss; 2, 13s.18',
      colunas: [
        [
          BlocoDigital(
            indicacao: 'S.',
            linhas: [
              LinhaDigital(
                texto: 'Era a Virgem Maria prometida de José,',
                acordes: [AcordeDigital(texto: 'Mi-')],
              ),
              LinhaDigital(texto: 'quando antes de viverem juntos,'),
              LinhaDigital(texto: 'encontrou-se grávida'),
              LinhaDigital(
                texto: 'por obra do Espírito Santo.',
                acordes: [AcordeDigital(texto: 'Si7', posicao: .6)],
              ),
            ],
          ),
          BlocoDigital(
            indicacao: 'A.',
            linhas: [
              LinhaDigital(texto: 'QUE AMARGA É A ÁGUA, MARIA!'),
              LinhaDigital(texto: 'CORDEIRA DE DEUS, HUMILDE CORDEIRA'),
              LinhaDigital(texto: 'QUE NÃO RESISTIS AO MAL.'),
              LinhaDigital(texto: 'MÃE DE JESUS E MÃE NOSSA,'),
              LinhaDigital(texto: 'ROGAI POR NÓS, ROGAI POR NÓS.'),
            ],
          ),
          BlocoDigital(
            indicacao: 'S.',
            linhas: [
              LinhaDigital(texto: 'E Maria deu à luz o seu filho,'),
              LinhaDigital(texto: 'envolveu-o em faixas'),
              LinhaDigital(
                texto: 'porque não havia lugar para eles na hospedaria.',
              ),
            ],
          ),
        ],
      ],
    );

    final store = ShemaStore();
    await store.carregar();
    await tester.runAsync(() async {
      final fotoFicha = img.Image(width: 800, height: 1000);
      img.fill(fotoFicha, color: img.ColorRgb8(245, 240, 225));
      for (var i = 0; i < 22; i++) {
        final y = 150 + i * 36;
        img.fillRect(
          fotoFicha,
          x1: 70,
          y1: y,
          x2: 350 - (i % 4) * 35,
          y2: y + 9,
          color: img.ColorRgb8(70, 55, 45),
        );
        img.fillRect(
          fotoFicha,
          x1: 450,
          y1: y,
          x2: 730 - (i % 3) * 40,
          y2: y + 9,
          color: img.ColorRgb8(70, 55, 45),
        );
      }
      await guardarFicha(
        canto.nome,
        Uint8List.fromList(img.encodeJpg(fotoFicha)),
        transcricaoDaFichaDigital(digital),
        base,
        digital,
      );
      await tester.pumpWidget(
        moldura(
          CantoCaminhoScreen(canto: canto, store: store, baseFicha: base),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 700));
    });
    await tester.pump();
    await foto('01-canto-escaneada-icones.png');
    // Arrastar para o lado troca a versão.
    await tester.fling(find.byType(PageView), const Offset(-320, 0), 1200);
    await tester.pumpAndSettle();
    await foto('02-canto-digital-arrastar.png');
    await tester.fling(find.byType(PageView), const Offset(-320, 0), 1200);
    await tester.pumpAndSettle();
    await foto('03-canto-transcrita-justificada.png');
    // Rolando: a transcrita atravessa a tela e passa por baixo
    // dos botões flutuantes das versões e do Gravar.
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -430),
    );
    await tester.pumpAndSettle();
    await foto('03b-canto-transcrita-rolando-por-baixo.png');

    // Lista de cantos: cards transparentes, borda na cor do canto.
    await tester.pumpWidget(moldura(CantosScreen(store: store)));
    await tester.pump();
    await foto('04-cantos-transparentes-branco.png');
    await tester.tap(find.text('Catecumenato'));
    await tester.pump();
    await foto('05-cantos-transparentes-azul.png');
    await tester.drag(find.text('Todas'), const Offset(-320, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eleição'));
    await tester.pump();
    await foto('06-cantos-transparentes-verde.png');
    await tester.drag(find.text('Eleição'), const Offset(-260, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Liturgia'));
    await tester.pump();
    await foto('07-cantos-transparentes-amarelo.png');

    // Livros da Bíblia em cards transparentes.
    await tester.runAsync(() async {
      await tester.pumpWidget(moldura(BibliaScreen(store: store)));
      await Future<void>.delayed(const Duration(seconds: 2));
    });
    await tester.pump();
    await foto('08-biblia-livros-transparentes.png');

    // Logo opção 1 vetorizada dentro do app.
    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpWidget(moldura(const FolhaDaMarca()));
    await tester.pump();
    await foto('10-logo-opcao1-vetorizada.png');
    await tester.pumpWidget(moldura(HomeScreen(store: store)));
    await tester.pump();
    await foto('11-home-logo-nova.png');

    // Canto deitado na transcrita justificada.
    tester.view.physicalSize = const Size(844, 390);
    await tester.runAsync(() async {
      await tester.pumpWidget(
        moldura(
          CantoCaminhoScreen(canto: canto, store: store, baseFicha: base),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 700));
    });
    await tester.pump();
    await tester.tap(find.byIcon(Icons.text_snippet));
    await tester.pumpAndSettle();
    await foto('09-canto-deitado-transcrita.png');
    expect(tester.takeException(), isNull);
  });
}
