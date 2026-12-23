// ignore_for_file: invalid_use_of_visible_for_testing_member
// Prints extras 2.24: transcrita só azul (Salmista) e amarelo
// (refrão/Assembleia) e vozes do perfil (um narrador só).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shema/cantos_caminho.dart';
import 'package:shema/ficha_canto.dart';
import 'package:shema/oracoes.dart';
import 'package:shema/screens.dart';
import 'package:shema/store.dart';
import 'package:shema/theme.dart';
import 'package:shema/voz_leitura.dart';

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

class _VozPrint implements VozLeitura {
  @override
  Future<List<VozDoAparelho>> vozes() async => const [];
  @override
  Future<ResultadoVoz> falar({
    required String texto,
    required IdiomaOracao idioma,
    required PerfilVoz perfil,
    String vozAparelho = '',
    String? oracaoId,
  }) async => ResultadoVoz.falando;
  @override
  Future<void> parar() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(_fontes);
  testWidgets('prints v2240 extra', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final dir = Directory('/home/hatch/workspace/shema-apk/prints-v2240')
      ..createSync(recursive: true);
    final base = Directory.systemTemp.createTempSync('shema-prints-v2240x');
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(top: 28, bottom: 48);
    tester.view.viewPadding = const FakeViewPadding(top: 28, bottom: 48);
    addTearDown(tester.view.reset);

    Future<void> foto(String nome) async {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 600)),
      );
      for (var i = 0; i < 14; i++) {
        await tester.pump(const Duration(milliseconds: 80));
      }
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
              LinhaDigital(texto: 'Era a Virgem Maria prometida de José,'),
              LinhaDigital(texto: 'quando antes de viverem juntos,'),
              LinhaDigital(texto: 'encontrou-se grávida'),
              LinhaDigital(texto: 'por obra do Espírito Santo.'),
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
    await tester.runAsync(() async {
      final fotoFicha = img.Image(width: 800, height: 1000);
      img.fill(fotoFicha, color: img.ColorRgb8(245, 240, 225));
      await guardarFicha(
        canto.nome,
        Uint8List.fromList(img.encodeJpg(fotoFicha)),
        transcricaoDaFichaDigital(digital),
        base,
        digital,
      );
      await tester.pumpWidget(
        moldura(FichaCantoScreen(canto: canto, base: base)),
      );
      await Future<void>.delayed(const Duration(milliseconds: 600));
    });
    await tester.pump();
    await tester.tap(find.text('Transcrita'));
    await foto('13-transcrita-azul-amarelo.png');

    // Página do canto: barra de ferramentas só de ícones
    // (corrigir, escanear, reconstruir, apagar), sem galeria.
    final store = ShemaStore();
    await tester.runAsync(() async {
      await store.carregar();
      await tester.pumpWidget(
        moldura(
          CantoCaminhoScreen(canto: canto, store: store, baseFicha: base),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 600));
    });
    await tester.pump();
    expect(find.text('Galeria'), findsNothing);
    await foto('15-canto-barra-ferramentas-icones.png');

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      moldura(VozesScreen(store: ShemaStore(), voz: _VozPrint())),
    );
    await tester.pump();
    await foto('14-vozes-perfil-um-narrador.png');
    expect(tester.takeException(), isNull);
  });
}
