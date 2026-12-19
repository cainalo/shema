// ignore_for_file: invalid_use_of_visible_for_testing_member
// Prints preparação + Bíblia (fora da suíte padrão).
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shema/biblia.dart';
import 'package:shema/biblia_marcacoes.dart';
import 'package:shema/models.dart';
import 'package:shema/screens.dart';
import 'package:shema/screens_preparacao_data.dart';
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

  testWidgets('prints preparação e bíblia', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = ShemaStore();
    await store.carregar();
    store.perfil.nome = 'Cainã';
    final teminha = Preparacao.teminha(
      id: 'print-150',
      nome: 'Teminha — Advento',
      tema: 'A raiz de Jessé',
      membros: ['Cainã', 'Ana', 'Pedro'],
    );
    final daqui5 = DateTime.now().add(const Duration(days: 5));
    teminha.encontroDataHora = DateTime(
      daqui5.year,
      daqui5.month,
      daqui5.day,
      19,
      30,
    );
    final daqui8 = DateTime.now().add(const Duration(days: 8));
    teminha.marcarData(
      0,
      DateTime(daqui8.year, daqui8.month, daqui8.day, 20),
    );
    teminha.celebracoes.first.partes.first.texto =
        'Irmãos, a paz. Nesta celebração vamos escutar a Palavra '
        'que anuncia um rebento novo, uma vida que brota onde parecia '
        'não haver mais esperança.';
    store.preparacoes.add(teminha);

    Future<void> foto(Widget tela, String nome, {bool deitado = false}) async {
      tester.view.physicalSize = deitado
          ? const Size(844, 390)
          : const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(
        MaterialApp(theme: shemaTheme(), home: tela),
      );
      await tester.pump(const Duration(milliseconds: 400));
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(
          '/home/hatch/workspace/shema-apk/prints-preparacao-biblia/$nome.png',
        ),
      );
    }

    await foto(HomeScreen(store: store), '01-home-contagem');
    await foto(
      PreparacaoScreen(store: store),
      '02-preparacao',
    );
    await foto(
      DataCelebracaoScreen(preparacao: teminha, aoSalvar: () {}),
      '03-datas',
    );
    await foto(
      EditorTextoScreen(
        titulo: 'Monição ambiental',
        textoInicial: teminha.celebracoes.first.partes.first.texto,
        aoMudar: (_) {},
      ),
      '04-editor-monicao',
    );
    await foto(
      LeituraParteScreen(
        titulo: 'Monição ambiental',
        texto: teminha.celebracoes.first.partes.first.texto,
      ),
      '05-ler-celebracao',
    );

    final biblia = await Biblia.carregar();
    final versiculos = biblia.resolver('Is 11,1-6');
    final marcacoes = BibliaMarcacoes.instancia;
    await marcacoes.carregar();
    if (versiculos.length > 1) {
      await marcacoes.definirCor(versiculos[1], CorMarcacao.dourado);
      await marcacoes.alternarFavorito(versiculos[1]);
      await marcacoes.definirNota(versiculos[1], 'O rebento de Jessé.');
    }
    await foto(
      LeituraBibliaScreen(titulo: 'Isaías 11,1-6', versiculos: versiculos),
      '06-biblia-marcada',
    );
    await foto(const BibliaScreen(), '07-biblia');
    await foto(
      LeituraBibliaScreen(titulo: 'Isaías 11,1-6', versiculos: versiculos),
      '08-biblia-deitada',
      deitado: true,
    );
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
