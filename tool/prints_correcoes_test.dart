// ignore_for_file: invalid_use_of_visible_for_testing_member
// Prints das correções do teste real de 2026-12-19 (fora da suíte).
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shema/models.dart';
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

  testWidgets('prints correções preparação', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = ShemaStore();
    await store.carregar();
    store.perfil.nome = 'Cainã';

    Future<void> foto(Widget tela, String nome) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(
        MaterialApp(theme: shemaTheme(), home: tela),
      );
      await tester.pump(const Duration(milliseconds: 500));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await tester.pump();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(
          '/home/hatch/workspace/shema-apk/prints-correcoes/$nome.png',
        ),
      );
    }

    // Lista vazia: ele cria as dele.
    await foto(PreparacaoScreen(store: store), '01-preparacao-vazia');

    store.preparacoes = [
      Preparacao.teminha(
        id: 'print',
        nome: 'Teminha — A raiz de Jessé',
        tema: 'A raiz de Jessé',
        membros: ['Cainã', 'Ana'],
      ),
    ];
    store.preparacoes.first.partes[3].referencia = 'Is 11,1-10';
    await foto(PreparacaoScreen(store: store), '02-preparacao-lista');

    // Celebração sem marcação "sem responsável".
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(
      MaterialApp(
        theme: shemaTheme(),
        home: PreparacaoScreen(store: store),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Teminha — A raiz de Jessé'));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile(
        '/home/hatch/workspace/shema-apk/prints-correcoes/03-celebracao.png',
      ),
    );
    // Leitura: Minhas anotações, sem gravador.
    await tester.tap(find.text('1ª leitura'));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile(
        '/home/hatch/workspace/shema-apk/prints-correcoes/04-leitura-anotacoes.png',
      ),
    );

    // Cantos: catálogo e canto aberto.
    await tester.pumpWidget(const SizedBox());
    await foto(CantosScreen(store: store), '05-cantos');
    await tester.tap(find.text('Cantos do Caminho'));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile(
        '/home/hatch/workspace/shema-apk/prints-correcoes/06-catalogo-cantos.png',
      ),
    );
    await tester.tap(find.text('A cabana dos pastores'));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile(
        '/home/hatch/workspace/shema-apk/prints-correcoes/07-canto-aberto.png',
      ),
    );
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
