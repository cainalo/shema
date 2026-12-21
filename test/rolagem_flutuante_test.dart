// Cabeçalho da página que recolhe (correção do Cainã,
// 2026-12-21): título/filtros e botões da página recolhem ao
// rolar para cima (conteúdo subindo) e voltam ao rolar para
// baixo; os cards passam por trás deles. A casca do app
// (logo, perfil, configurações, barra inferior) não usa este
// recolhimento: fica sempre visível.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shema/theme.dart';

void main() {
  tearDown(() => cabecalhoPaginaVisivel.value = true);

  testWidgets('cabeçalho recolhe rolando para cima e volta para baixo', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: shemaTheme(),
        home: Scaffold(
          body: FundoShema(
            seguroTopo: false,
            child: RolagemFlutuante(
              topo: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Cabecalho(titulo: 'Cantos'),
                  Row(
                    key: const ValueKey('filtros'),
                    children: [
                      for (final filtro in ['Todas', 'Família', 'Saúde'])
                        Expanded(
                          child: Container(
                            height: 36,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            decoration: BoxDecoration(
                              color: ShemaColors.superficieLimpa.withValues(
                                alpha: .88,
                              ),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            alignment: Alignment.center,
                            child: Text(filtro),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              base: Container(
                key: const ValueKey('base-flutuante'),
                height: 48,
                decoration: BoxDecoration(
                  color: ShemaColors.dourado,
                  borderRadius: BorderRadius.circular(999),
                ),
                alignment: Alignment.center,
                child: const Text('Ação'),
              ),
              builder: (context, folgaTopo, folgaBase) => ListView.separated(
                padding: EdgeInsets.fromLTRB(18, folgaTopo, 18, folgaBase),
                itemCount: 12,
                separatorBuilder: (_, _) => const SizedBox(height: 9),
                itemBuilder: (_, i) => Container(
                  key: ValueKey('card-$i'),
                  height: 72,
                  decoration: BoxDecoration(
                    color: ShemaColors.marfim,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  alignment: Alignment.center,
                  child: Text('Canto $i'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final filtros = tester.getRect(find.byKey(const ValueKey('filtros')));
    final primeiro = tester.getRect(find.byKey(const ValueKey('card-0')));
    // Nasce inteiro, abaixo dos filtros flutuantes.
    expect(primeiro.top, greaterThanOrEqualTo(filtros.bottom));

    // Rolando para cima (conteúdo subindo), título e filtros
    // recolhem e os cards passam por trás de onde eles
    // estavam: a janela da lista atravessa o topo.
    await tester.drag(find.byType(ListView), const Offset(0, -220));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.byType(ListView)).top,
      lessThan(filtros.bottom),
    );
    expect(cabecalhoPaginaVisivel.value, isFalse);
    final opacidade = tester.widget<AnimatedOpacity>(
      find
          .descendant(
            of: find.byType(CabecalhoQueRecolhe),
            matching: find.byType(AnimatedOpacity),
          )
          .first,
    );
    expect(opacidade.opacity, 0);

    // Rolando para baixo, título e filtros voltam.
    await tester.drag(find.byType(ListView), const Offset(0, 120));
    await tester.pumpAndSettle();
    expect(cabecalhoPaginaVisivel.value, isTrue);
    final opacidadeVolta = tester.widget<AnimatedOpacity>(
      find
          .descendant(
            of: find.byType(CabecalhoQueRecolhe),
            matching: find.byType(AnimatedOpacity),
          )
          .first,
    );
    expect(opacidadeVolta.opacity, 1);
    expect(tester.takeException(), isNull);
  });
}
