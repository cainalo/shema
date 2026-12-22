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

    // Filtros nascem escondidos; botão redondo embaixo à
    // esquerda, simétrico ao de escanear à direita, mesmo
    // tamanho, mostra os filtros no topo abaixo do título.
    expect(find.text('Todas'), findsNothing);
    expect(find.bySemanticsLabel('Escanear ficha'), findsOneWidget);
    final botaoFiltros = find.bySemanticsLabel('Mostrar filtros');
    expect(botaoFiltros, findsOneWidget);
    expect(tester.getSize(botaoFiltros), const Size(64, 64));
    expect(
      tester.getSize(find.bySemanticsLabel('Escanear ficha')),
      const Size(64, 64),
    );
    expect(
      tester.getCenter(botaoFiltros).dy,
      tester.getCenter(find.bySemanticsLabel('Escanear ficha')).dy,
    );
    // Logo acima da barra inferior, bem próximos dela: a base
    // dos botões fica a 88 do fim da tela (barra até ~80).
    expect(tester.getRect(botaoFiltros).bottom, closeTo(844 - 88, 1));
    expect(
      tester.getRect(find.bySemanticsLabel('Escanear ficha')).bottom,
      closeTo(844 - 88, 1),
    );
    await tester.tap(botaoFiltros);
    await tester.pump();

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
