import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shema/cantos_caminho.dart';
import 'package:shema/models.dart';
import 'package:shema/roteiro_arte.dart';

Preparacao _teminha() {
  final p = Preparacao.teminha(
    id: 't',
    nome: 'Teminha',
    tema: 'A raiz de Jessé',
    membros: ['Cainã', 'Ana'],
  );
  final c = p.celebracoes.single;
  c.dataHora = DateTime(2026, 12, 19, 19, 30);
  c.partes[0].responsavel = 'Ana';
  c.partes[1].canto = 'Canto de entrada teste';
  c.partes[3].responsavel = 'Cainã';
  c.partes[3].referencia = 'Is 11,1-10';
  c.partes[4].canto = 'Canto resposta teste';
  return p;
}

void main() {
  group('roteiro da celebração', () {
    test('teminha na ordem certinha, com quem faz e leituras', () {
      final p = _teminha();
      final r = roteiroDaCelebracao(p, p.celebracoes.single);
      expect(r.tema, 'A raiz de Jessé');
      expect(r.linhas.first.titulo, 'Monição ambiental');
      expect(r.linhas.first.detalhe, 'Ana');
      expect(r.linhas[1].titulo, 'Canto de entrada');
      expect(r.linhas[3].titulo, '1ª leitura');
      expect(r.linhas[3].detalhe, contains('Is 11,1-10'));
      expect(r.linhas[3].detalhe, contains('Cainã'));
      expect(r.linhas.last.titulo, 'Canto final');
      // Teminha não tem monição do canto de resposta.
      expect(
        r.linhas.any((l) => l.titulo.contains('Monição do canto')),
        isFalse,
      );
      // Título da arte com a data real; texto sem marca e sem
      // indicação da parte, só número e detalhe.
      expect(r.tituloArte, 'Celebração 19/12');
      expect(r.texto, startsWith('Celebração 19/12\nTema: A raiz de Jessé'));
      expect(r.texto, contains('1. Ana'));
      expect(r.texto, isNot(contains('SHEMÁ')));
      expect(r.texto, isNot(contains('Monição ambiental')));
    });

    test('sem data marcada, título da arte é só Celebração', () {
      const r = RoteiroCelebracao(
        titulo: 'Celebração do teminha',
        tema: '',
        dataHora: null,
        linhas: [],
      );
      expect(r.tituloArte, 'Celebração');
      expect(r.texto, 'Celebração');
    });

    test('temão 1ª tem monição do canto; questionário tem perguntas', () {
      final p = Preparacao.temao(
        id: 't',
        nome: 'Temão',
        tema: 'O Bom Pastor',
        membros: ['Cainã', 'Ana'],
        leiturasPrimeira: 2,
      );
      final primeira = roteiroDaCelebracao(p, p.celebracoes[0]);
      expect(
        primeira.linhas.any(
          (l) => l.titulo == 'Monição do canto de resposta da 1ª leitura',
        ),
        isTrue,
      );
      p.perguntas.setAll(0, [
        'Quem é Jesus para ti?',
        'O que te impede?',
        'E agora?',
      ]);
      final questionario = roteiroDaCelebracao(p, p.celebracoes[2]);
      expect(questionario.linhas[0].titulo, '1ª pergunta');
      expect(questionario.linhas[0].detalhe, 'Quem é Jesus para ti?');
      expect(
        questionario.linhas.any((l) => l.titulo.contains('casa de')),
        isTrue,
      );
      final catequeses = roteiroDaCelebracao(p, p.celebracoes[1]);
      expect(catequeses.linhas, isNotEmpty);
    });

    test('QR carrega o roteiro e volta igual, sem servidor', () {
      final p = _teminha();
      final r = roteiroDaCelebracao(p, p.celebracoes.single);
      final dados = codificarRoteiroQr(r);
      expect(dados, isNotNull);
      final volta = decodificarRoteiroQr(dados!);
      expect(volta, isNotNull);
      expect(volta!.titulo, r.titulo);
      expect(volta.tituloArte, 'Celebração 19/12');
      expect(volta.tema, r.tema);
      expect(volta.linhas.length, r.linhas.length);
      expect(volta.linhas[3].detalhe, r.linhas[3].detalhe);
      expect(decodificarRoteiroQr('https://example.com'), isNull);
    });
  });

  group('arte do roteiro', () {
    testWidgets('só título com data, tema, número e detalhe; '
        'botões grandes: baixar, partilhar, mostrar QR', (tester) async {
      final p = _teminha();
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: ArteRoteiroScreen(
            roteiro: roteiroDaCelebracao(p, p.celebracoes.single),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Baixar'), findsOneWidget);
      expect(find.text('Partilhar'), findsOneWidget);
      expect(find.text('QR'), findsOneWidget);
      expect(find.byType(ArteRoteiro), findsOneWidget);
      // Título "Celebração 01/01" com a data real, e o tema.
      expect(find.text('Celebração 19/12'), findsOneWidget);
      expect(find.text('A raiz de Jessé'), findsOneWidget);
      // Sem marca do app, sem título antigo, sem indicação da
      // parte e sem ícones de som/música nos cards.
      expect(find.text('SHEMÁ'), findsNothing);
      expect(find.text('Celebração do teminha'), findsNothing);
      expect(find.text('Monição ambiental'), findsNothing);
      expect(find.text('Canto de entrada'), findsNothing);
      expect(find.byIcon(Icons.music_note), findsNothing);
      expect(find.byIcon(Icons.campaign), findsNothing);
      // Card é número + detalhe.
      expect(find.text('1'), findsOneWidget);
      expect(find.text('Ana'), findsOneWidget);
      expect(find.text('Canto de entrada teste'), findsOneWidget);
      expect(find.text('Is 11,1-10 · Cainã'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('QR'));
      await tester.pumpAndSettle();
      expect(find.text('QR do roteiro'), findsOneWidget);
      expect(find.text('Celebração 19/12'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('14 partes em duas colunas cabem inteiras, sem corte', (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      for (final tamanho in [const Size(390, 844), const Size(360, 640)]) {
        tester.view.physicalSize = tamanho;
        tester.view.devicePixelRatio = 1;
        final roteiro = RoteiroCelebracao(
          titulo: 'Celebração do teminha',
          tema: 'Vida',
          dataHora: DateTime(2026, 12, 26, 19, 30),
          linhas: [
            for (var i = 1; i <= 14; i++)
              LinhaRoteiro(
                'Parte $i da celebração',
                // Nome de canto longo de verdade: quebra em linhas
                // dentro do card estreito, sem cortar.
                i == 5
                    ? 'Quando o Senhor nos libertou do cativeiro · Ana'
                    : 'Detalhe $i · quem faz',
                i.isEven ? 'canto' : 'monicao',
                i == 2 ? 'Azul' : '',
              ),
          ],
        );
        await tester.pumpWidget(
          MaterialApp(home: ArteRoteiroScreen(roteiro: roteiro)),
        );
        await tester.pump();
        expect(find.text('Celebração 26/12'), findsOneWidget);
        expect(find.text('Vida'), findsOneWidget);
        expect(find.text('SHEMÁ'), findsNothing);
        expect(find.byIcon(Icons.music_note), findsNothing);
        expect(find.byIcon(Icons.campaign), findsNothing);
        // Sem indicação da parte: só o número do card e o detalhe.
        expect(find.text('Parte 14 da celebração'), findsNothing);
        expect(find.text('14'), findsOneWidget);
        expect(find.text('Detalhe 14 · quem faz'), findsOneWidget);
        // Duas colunas: 2 ao lado do 1, 3 abaixo do 1.
        final um = tester.getRect(find.text('Detalhe 1 · quem faz'));
        final dois = tester.getRect(find.text('Detalhe 2 · quem faz'));
        final tres = tester.getRect(find.text('Detalhe 3 · quem faz'));
        expect(dois.left, greaterThan(um.left));
        expect((dois.top - um.top).abs(), lessThan(2));
        expect(tres.top, greaterThan(um.top));
        expect((tres.left - um.left).abs(), lessThan(2));
        // Última parte inteira dentro da tela, sem corte.
        final ultima = tester.getRect(find.text('Detalhe 14 · quem faz'));
        expect(ultima.top, greaterThanOrEqualTo(0));
        expect(ultima.bottom, lessThanOrEqualTo(tamanho.height));
        expect(ultima.right, lessThanOrEqualTo(tamanho.width));
        // Cor do canto mantida no card de vidro do canto: degradê
        // translúcido tingido dela, sem borda e com sombra macia.
        final corAzul = Color(corFundoCanto('Azul'));
        expect(
          find.byWidgetPredicate((w) {
            if (w is! Container || w.decoration is! BoxDecoration) {
              return false;
            }
            final d = w.decoration! as BoxDecoration;
            final cores = d.gradient?.colors ?? const <Color>[];
            return d.border == null &&
                (d.boxShadow?.isNotEmpty ?? false) &&
                cores.any(
                  (c) =>
                      (c.r - corAzul.r).abs() < 0.22 &&
                      (c.g - corAzul.g).abs() < 0.22 &&
                      (c.b - corAzul.b).abs() < 0.22 &&
                      c.b > c.r + 0.12,
                );
          }),
          findsOneWidget,
        );
        expect(
          find.text('Quando o Senhor nos libertou do cativeiro · Ana'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('fileira ímpar ocupa a largura toda; '
        'sem detalhe, card não fica vazio', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const roteiro = RoteiroCelebracao(
        titulo: 'Celebração do teminha',
        tema: 'Vida',
        dataHora: null,
        linhas: [
          LinhaRoteiro('Monição ambiental', 'Ana'),
          LinhaRoteiro('Canto de entrada'),
          LinhaRoteiro('Canto final', 'Todos'),
        ],
      );
      await tester.pumpWidget(
        const MaterialApp(home: ArteRoteiroScreen(roteiro: roteiro)),
      );
      await tester.pump();
      expect(find.text('Celebração'), findsOneWidget);
      // Detalhe vazio: cai para o nome da parte, nunca card em branco.
      expect(find.text('Canto de entrada'), findsOneWidget);
      final um = tester.getRect(find.text('Ana'));
      final tres = tester.getRect(find.text('Todos'));
      expect((tres.left - um.left).abs(), lessThan(2));
      expect(tres.width, greaterThan(um.width));
      expect(tester.takeException(), isNull);
    });
  });
}
