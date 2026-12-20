import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shema/biblia.dart';
import 'package:shema/escolha_leitura.dart';
import 'package:shema/screens.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('referência e texto atravessam capítulos e livros', () {
    final selecao = SelecaoLeitura()
      ..adicionar(
        TrechoLeitura(
          livroAbrev: 'Is',
          capitulo: 11,
          textos: {1: 'um', 2: 'dois', 3: 'três', 5: 'cinco'},
        ),
      )
      ..adicionar(
        TrechoLeitura(livroAbrev: 'Is', capitulo: 12, textos: {1: 'a', 2: 'b'}),
      )
      ..adicionar(
        TrechoLeitura(
          livroAbrev: 'Lc',
          capitulo: 1,
          textos: {5: 'x', 6: 'y', 7: 'z'},
        ),
      );
    expect(selecao.referencia, 'Is 11,1-3.5; 12,1-2; Lc 1,5-7');
    expect(selecao.texto, contains('Is 11,1-3.5\n1 um'));
    expect(selecao.texto, contains('Is 12,1-2\n1 a'));
    expect(selecao.texto, contains('Lc 1,5-7\n5 x'));
    expect(selecao.totalVersiculos, 9);
  });

  test('voltar ao mesmo capítulo funde os versículos', () {
    final selecao = SelecaoLeitura()
      ..adicionar(
        TrechoLeitura(livroAbrev: 'Gn', capitulo: 1, textos: {1: 'a'}),
      )
      ..adicionar(
        TrechoLeitura(livroAbrev: 'Gn', capitulo: 2, textos: {1: 'b'}),
      )
      ..adicionar(
        TrechoLeitura(livroAbrev: 'Gn', capitulo: 1, textos: {2: 'c'}),
      );
    expect(selecao.referencia, 'Gn 1,1-2; 2,1');
  });

  test('resolvedor lê referência com vários trechos', () async {
    final biblia = await Biblia.carregar();
    final versiculos = biblia.resolver('Gn 1,1; 2,1; Ex 1,1');
    expect(versiculos, hasLength(3));
    expect(versiculos.map((v) => v.livroAbrev), ['Gn', 'Gn', 'Ex']);
    expect(versiculos.map((v) => v.capitulo), [1, 2, 1]);
    // Referências de antes continuam valendo.
    expect(biblia.resolver('Jz 13,2-7.24-25a'), isNotEmpty);
    expect(biblia.resolver('Sl 70(71),3-4a.5-6ab'), isNotEmpty);
  });

  testWidgets('escolher em dois capítulos e outro livro', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    EscolhaLeitura? escolha;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: FilledButton(
                onPressed: () async {
                  escolha = await Navigator.of(context).push<EscolhaLeitura>(
                    MaterialPageRoute<EscolhaLeitura>(
                      builder: (_) => const EscolherLeituraScreen(),
                    ),
                  );
                },
                child: const Text('abrir'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();

    Future<void> tocarVersiculo1() async {
      await tester.tap(find.byKey(const Key('versiculo-1')));
      await tester.pump();
    }

    // Gênesis 1,1, capítulo seguinte 2,1, outro trecho: Êxodo 1,1.
    await tester.tap(find.text('Gênesis'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1').first);
    await tester.pumpAndSettle();
    await tocarVersiculo1();
    await tester.tap(find.text('Capítulo seguinte'));
    await tester.pumpAndSettle();
    expect(find.text('Gênesis 2'), findsOneWidget);
    await tocarVersiculo1();
    await tester.tap(find.text('Outro trecho'));
    await tester.pumpAndSettle();
    expect(find.text('Gn 1,1; 2,1'), findsOneWidget);
    await tester.tap(find.text('Êxodo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1').first);
    await tester.pumpAndSettle();
    await tocarVersiculo1();
    await tester.tap(find.textContaining('Confirmar'));
    await tester.pumpAndSettle();

    expect(escolha?.referencia, 'Gn 1,1; 2,1; Ex 1,1');
    expect(escolha?.texto, contains('Gn 1,1'));
    expect(escolha?.texto, contains('Ex 1,1'));
    expect(tester.takeException(), isNull);
  });
}
