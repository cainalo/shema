// Seleção de faixa de versículos (2.15.0): segurar começa, tocar
// estende, Tudo pega a leitura inteira e a folha mostra os
// comentários de todos juntos, em ordem e sem repetir.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shema/biblia.dart';
import 'package:shema/cantos_biblia.dart';
import 'package:shema/comentarios_biblia.dart';
import 'package:shema/screens.dart';
import 'package:shema/theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  List<({String livro, int capitulo, int numero})> faixa(
    String livro,
    int capitulo,
    int inicio,
    int fim,
  ) => [
    for (var v = inicio; v <= fim; v++)
      (livro: livro, capitulo: capitulo, numero: v),
  ];

  group('comentários e cantos da seleção', () {
    test('junta os comentários da faixa em ordem, sem repetir', () {
      final comentarios = comentariosDaSelecao(faixa('LUK', 1, 39, 55));
      expect(comentarios.map((c) => c.titulo), [
        'A visita que alegra',
        'O canto dos humildes',
      ]);
    });

    test('um comentário só, mesmo cobrindo a faixa inteira', () {
      final comentarios = comentariosDaSelecao(faixa('LUK', 1, 46, 55));
      expect(comentarios, hasLength(1));
      expect(comentarios.single.referencia, 'Lc 1,46-55');
    });

    test('cantos da faixa sem repetir o mesmo canto', () {
      final cantos = cantosDaSelecao(faixa('LUK', 1, 26, 45));
      final nomes = cantos.map((c) => c.canto).toList();
      expect(nomes.toSet(), hasLength(nomes.length));
      expect(nomes, contains('Ave Maria I'));
    });

    test('referência da faixa no capítulo e atravessando capítulos', () {
      Versiculo v(int capitulo, int numero) => Versiculo(
        capitulo,
        numero,
        'texto',
        livroCodigo: 'LUK',
        livroNome: 'Lucas',
        livroAbrev: 'Lc',
      );
      expect(referenciaDaFaixa([v(1, 46), v(1, 55)]), 'Lucas 1,46-55');
      expect(referenciaDaFaixa([v(1, 46), v(2, 7)]), 'Lucas 1,46–2,7');
      expect(referenciaDaFaixa([v(1, 46)]), 'Lucas 1,46');
    });
  });

  testWidgets('segurar, estender e ver os comentários juntos', (tester) async {
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({});
    final biblia = await tester.runAsync(Biblia.carregar);
    final lucas = biblia!.porCodigo('LUK')!;
    await tester.pumpWidget(
      MaterialApp(
        theme: shemaTheme(),
        home: LeituraBibliaScreen(
          titulo: 'Lucas 1',
          versiculos: lucas.versiculosDoCapitulo(1),
          livro: lucas,
          capitulo: 1,
          versiculoInicial: 39,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));

    // Segura no versículo 39: a barra da seleção aparece.
    await tester.ensureVisible(
      find.textContaining('Maria levantou-se', findRichText: true),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.longPress(
      find.textContaining('Maria levantou-se', findRichText: true),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Comentários'), findsOneWidget);
    expect(find.textContaining('Lucas 1,39'), findsOneWidget);

    // Toca no 55: a faixa estende e conta os comentários juntos.
    // Rola o versículo para o meio da tela: a barra da seleção
    // flutua na base e o toque é acima dela.
    await Scrollable.ensureVisible(
      tester.element(
        find.textContaining(
          'como ele falou aos nossos pais',
          findRichText: true,
        ),
      ),
      alignment: 0.35,
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(
      find.textContaining('como ele falou aos nossos pais', findRichText: true),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('Lucas 1,39-55'), findsOneWidget);
    expect(find.textContaining('2 comentários'), findsOneWidget);

    // Abre a folha: os dois comentários, em ordem.
    await tester.tap(find.text('Comentários'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('A visita que alegra'), findsOneWidget);
    expect(find.text('O canto dos humildes'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('A visita que alegra')).dy,
      lessThan(tester.getTopLeft(find.text('O canto dos humildes')).dy),
    );
  });

  testWidgets('Tudo seleciona a leitura inteira e cancelar sai', (
    tester,
  ) async {
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({});
    final biblia = await tester.runAsync(Biblia.carregar);
    final lucas = biblia!.porCodigo('LUK')!;
    await tester.pumpWidget(
      MaterialApp(
        theme: shemaTheme(),
        home: LeituraBibliaScreen(
          titulo: 'Lucas 1',
          versiculos: lucas.versiculosDoCapitulo(1),
          livro: lucas,
          capitulo: 1,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.longPress(
      find.textContaining('Visto que muitos', findRichText: true),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Tudo'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('Lucas 1,1-80'), findsOneWidget);
    await tester.tap(find.byTooltip('Cancelar seleção'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Comentários'), findsNothing);
    expect(find.text('Próximo capítulo'), findsOneWidget);
  });
}
