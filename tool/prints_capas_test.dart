// ignore_for_file: invalid_use_of_visible_for_testing_member, avoid_print
// Harness de prints das capas (fora da suíte padrão).
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shema/screens.dart';
import 'package:shema/store.dart';
import 'package:shema/theme.dart';

Future<void> _fontes() async {
  const dir =
      '/home/hatch/workspace/flutter-sdk/bin/cache/artifacts/material_fonts';
  final loader = FontLoader('Roboto');
  for (final n in ['Regular', 'Medium', 'Bold', 'Black']) {
    final f = File('$dir/Roboto-$n.ttf');
    if (f.existsSync()) {
      loader.addFont(Future.value(ByteData.sublistView(await f.readAsBytes())));
    }
  }
  await loader.load();
  final icons = FontLoader('MaterialIcons');
  final f = File('$dir/MaterialIcons-Regular.otf');
  if (f.existsSync()) {
    icons.addFont(Future.value(ByteData.sublistView(await f.readAsBytes())));
    await icons.load();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(_fontes);
  testWidgets('prints capas', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = ShemaStore();
    await store.carregar();
    store.perfil.nome = 'Cainã';
    store.perfil.moedas = 340;
    Future<void> shot(
      String nome,
      Widget tela, [
      Size t = const Size(390, 844),
    ]) async {
      tester.view.physicalSize = t;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(theme: shemaTheme(), home: tela));
      await tester.runAsync(() async {
        for (final a in areas) {
          await precacheImage(
            AssetImage(a.imagem),
            tester.element(find.byType(MaterialApp)),
          );
        }
        await precacheImage(
          const AssetImage('assets/capas/sala.webp'),
          tester.element(find.byType(MaterialApp)),
        );
        await precacheImage(
          AssetImage(capaDoTempo()),
          tester.element(find.byType(MaterialApp)),
        );
      });
      await tester.pump(const Duration(milliseconds: 600));
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('../../shema-apk/prints-capas/$nome.png'),
      );
      final e = tester.takeException();
      if (e != null) print('EXCECAO $nome: $e');
    }

    await shot('depois-home', HomeScreen(store: store));
    for (final a in areas) {
      await shot('depois-capa-${a.id}', CapaArea(area: a, aoEntrar: () {}));
    }
    await shot(
      'depois-home-deitada',
      HomeScreen(store: store),
      const Size(844, 390),
    );
    await shot(
      'depois-capa-festival-deitada',
      CapaArea(area: areaPorId('festival'), aoEntrar: () {}),
      const Size(844, 390),
    );
  });
}
