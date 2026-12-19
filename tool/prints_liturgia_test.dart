// ignore_for_file: invalid_use_of_visible_for_testing_member
// Harness de prints da Liturgia Diária (fora da suíte padrão): gera
// goldens em ~/workspace/shema-apk/prints-liturgia/ para conferência.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shema/avatar.dart';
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

  testWidgets('prints liturgia', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = ShemaStore();
    await store.carregar();
    store.perfil.nome = 'Cainã';
    store.perfil.moedas = 340;
    store.perfil.pontos = 620;
    store.perfil.estilo = const EstiloAvatar(
      personagem: 'salmista',
      cor: 0,
      acessorio: 'violao',
      expressao: 'cantando',
      moldura: 'raios',
    );

    Future<void> shot(
      String nome,
      Widget tela, [
      Size tamanho = const Size(390, 844),
    ]) async {
      tester.view.physicalSize = tamanho;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: shemaTheme(),
          home: KeyedSubtree(key: ValueKey(nome), child: tela),
        ),
      );
      await tester.runAsync(() async {
        for (final caminho in [
          for (final a in areas) a.imagem,
          'assets/capas/advento.webp',
          'assets/capas/home.webp',
        ]) {
          await precacheImage(
            AssetImage(caminho),
            tester.element(find.byType(MaterialApp)),
          );
        }
      });
      await tester.pump(const Duration(milliseconds: 600));
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('../../shema-apk/prints-liturgia/$nome.png'),
      );
      final excecao = tester.takeException();
      if (excecao != null) {
        // ignore: avoid_print
        print('EXCECAO em $nome: $excecao');
      }
    }

    final data = DateTime(2026, 12, 19);
    await shot(
      '01-abertura-shema',
      AberturaShema(agora: data, aoEntrar: () {}),
    );
    await shot('02-home-liturgia', HomeScreen(store: store));
    await shot(
      '03-capa-liturgia',
      CapaArea(area: areaPorId('liturgia'), aoEntrar: () {}),
    );
    await shot('04-liturgia-dia', LiturgiaScreen(store: store, data: data));

    // Páginas seguintes tocando em Próxima, como a pessoa faria.
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(
      MaterialApp(
        theme: shemaTheme(),
        home: LiturgiaScreen(store: store, data: data),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    for (final nome in [
      '05-liturgia-leituras',
      '06-liturgia-salmo',
      '07-liturgia-reflexao',
    ]) {
      await tester.tap(find.text('Próxima'));
      await tester.pump(const Duration(milliseconds: 300));
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('../../shema-apk/prints-liturgia/$nome.png'),
      );
      final excecao = tester.takeException();
      if (excecao != null) {
        // ignore: avoid_print
        print('EXCECAO em $nome: $excecao');
      }
    }

    await shot(
      '08-liturgia-deitada',
      LiturgiaScreen(store: store, data: data),
      const Size(844, 390),
    );
    await shot(
      '09-home-deitada',
      HomeScreen(store: store),
      const Size(844, 390),
    );
  });
}
