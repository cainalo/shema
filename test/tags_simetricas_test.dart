import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shema/tags_simetricas.dart';
import 'package:shema/theme.dart';

void main() {
  group('TagsSimetricas', () {
    Future<List<Rect>> montar(
      WidgetTester tester, {
      required int quantidade,
      required double larguraMinima,
      double largura = 354,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: largura,
                child: TagsSimetricas(
                  larguraMinima: larguraMinima,
                  children: [
                    for (var i = 0; i < quantidade; i++)
                      Container(
                        key: ValueKey('tag-$i'),
                        height: 42,
                        color: Colors.teal,
                        child: Text('Tag $i'),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      return [
        for (var i = 0; i < quantidade; i++)
          tester.getRect(find.byKey(ValueKey('tag-$i'))),
      ];
    }

    testWidgets('categorias do editor: 2 por fileira, bordas cheias', (
      tester,
    ) async {
      final tags = await montar(tester, quantidade: 8, larguraMinima: 132);
      // Quatro fileiras de duas, cada uma de ponta a ponta.
      for (var f = 0; f < 4; f++) {
        final esquerda = tags[f * 2];
        final direita = tags[f * 2 + 1];
        expect(esquerda.left, 0);
        expect(direita.right, closeTo(354, .01));
        expect(esquerda.width, closeTo(direita.width, .01));
        expect(esquerda.top, closeTo(direita.top, .01));
      }
    });

    testWidgets('filtro do feed: 9 tags em 3 fileiras de 3', (tester) async {
      final tags = await montar(tester, quantidade: 9, larguraMinima: 108);
      for (var f = 0; f < 3; f++) {
        expect(tags[f * 3].left, 0);
        expect(tags[f * 3 + 2].right, closeTo(354, .01));
        expect(tags[f * 3].width, closeTo(tags[f * 3 + 1].width, .01));
      }
    });

    testWidgets('última fileira menor também preenche a largura', (
      tester,
    ) async {
      final tags = await montar(tester, quantidade: 7, larguraMinima: 78);
      // 4 + 3 equilibradas, sem sobra à direita em nenhuma.
      expect(tags[3].right, closeTo(354, .01));
      expect(tags[4].left, 0);
      expect(tags[6].right, closeTo(354, .01));
    });
  });

  group('Cabecalho sem barra', () {
    testWidgets('título centrado sem card atrás, ação separada', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: shemaTheme(),
          home: Scaffold(
            body: SizedBox(
              width: 400,
              child: Cabecalho(
                titulo: 'Minhas intenções',
                acao: IconButton(
                  key: const ValueKey('mais'),
                  icon: const Icon(Icons.add_circle),
                  onPressed: () {},
                ),
              ),
            ),
          ),
        ),
      );
      final titulo = tester.getRect(find.text('Minhas intenções'));
      // Título no centro de verdade, solto sobre o fundo.
      expect(titulo.center.dx, closeTo(200, 1));
      expect(titulo.width, lessThan(300));
      // Só a ação tem fundo flutuante: o título não tem card.
      expect(find.byType(Vidro), findsOneWidget);
      final mais = tester.getRect(find.byKey(const ValueKey('mais')));
      expect(mais.right, greaterThan(titulo.right + 8));
    });

    testWidgets('Row de ações se divide, cada botão no seu fundo', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: shemaTheme(),
          home: Scaffold(
            body: SizedBox(
              width: 400,
              child: Cabecalho(
                titulo: 'Meu avatar',
                acao: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(icon: const Icon(Icons.undo), onPressed: () {}),
                    IconButton(
                      icon: const Icon(Icons.casino),
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      // Dois botões, dois fundos separados; título sem card.
      expect(find.byType(Vidro), findsNWidgets(2));
      expect(
        tester.getRect(find.text('Meu avatar')).center.dx,
        closeTo(200, 1),
      );
    });
  });

  group('FiltrosUmaLinha', () {
    testWidgets('uma linha só, rolando para o lado', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 354,
                child: FiltrosUmaLinha(
                  children: [
                    for (var i = 0; i < 9; i++)
                      Container(
                        key: ValueKey('filtro-$i'),
                        width: 120,
                        height: 42,
                        color: Colors.teal,
                        child: Text('Filtro $i'),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      final primeiro = tester.getRect(find.byKey(const ValueKey('filtro-0')));
      final ultimo = tester.getRect(find.byKey(const ValueKey('filtro-8')));
      // Todos na mesma altura: nenhuma segunda fileira.
      expect(ultimo.top, primeiro.top);
      expect(ultimo.left, greaterThan(354));
      // Rola para o lado e o último entra na tela.
      await tester.drag(find.byType(FiltrosUmaLinha), const Offset(-900, 0));
      await tester.pumpAndSettle();
      expect(
        tester.getRect(find.byKey(const ValueKey('filtro-8'))).right,
        lessThanOrEqualTo(354),
      );
    });
  });
}
