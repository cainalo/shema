import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shema/screens.dart';
import 'package:shema/store.dart';
import 'package:shema/theme.dart';

void main() {
  // Filtros de Cantos no mesmo estilo das categorias de Minhas
  // intenções (Cainã, 2026-12-21): selecionado preenchido de
  // amarelo forte/dourado, demais na superfície escura.
  testWidgets('filtro de Cantos selecionado acende em dourado', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final store = ShemaStore();
    await store.carregar();
    store.perfil.nome = 'Cainã';
    await tester.pumpWidget(MaterialApp(home: HomeScreen(store: store)));
    await tester.pump();
    await tester.tap(find.byTooltip('Cantos'));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }

    Color fundoDoChip(String rotulo) {
      final material = tester.widget<Material>(
        find
            .ancestor(of: find.text(rotulo), matching: find.byType(Material))
            .first,
      );
      return material.color!;
    }

    // Todas nasce selecionado: preenchido de dourado forte,
    // igual ao Todas de Minhas intenções.
    expect(fundoDoChip('Todas'), ShemaColors.dourado);
    expect(
      fundoDoChip('Pré-catecumenato'),
      ShemaColors.superficieLimpa.withValues(alpha: .88),
    );

    // Ao escolher outra etapa, ela acende em dourado e o
    // Todas volta para a superfície escura.
    await tester.tap(find.text('Pré-catecumenato'));
    await tester.pump();
    expect(fundoDoChip('Pré-catecumenato'), ShemaColors.dourado);
    expect(
      fundoDoChip('Todas'),
      ShemaColors.superficieLimpa.withValues(alpha: .88),
    );
    expect(tester.takeException(), isNull);
  });
}
