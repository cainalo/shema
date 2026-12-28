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
      // Título da arte com a data real; texto sem marca, com a
      // função escrita e o nome na frente.
      expect(r.tituloArte, 'Celebração 19/12');
      expect(r.texto, startsWith('Celebração 19/12\nTema: A raiz de Jessé'));
      expect(r.texto, contains('1. Monição ambiental: Ana'));
      expect(r.texto, contains('Canto de entrada: Canto de entrada teste'));
      expect(r.texto, isNot(contains('SHEMÁ')));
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

    test('duas páginas cortam no começo de um bloquinho', () {
      final p = _teminha();
      final r = roteiroDaCelebracao(p, p.celebracoes.single);
      final paginas = dividirLinhasRoteiro(r.linhas);
      expect(paginas.length, 2);
      expect(paginas[0].length + paginas[1].length, r.linhas.length);
      expect(
        paginas[1].first.titulo.startsWith('Monição') ||
            paginas[1].first.titulo.startsWith('Canto de entrada'),
        isTrue,
      );
      expect(
        (paginas[0].length - paginas[1].length).abs(),
        lessThanOrEqualTo(3),
      );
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

  group('tema da época do ano', () {
    test('data cai no tema do tempo litúrgico', () {
      expect(temaEpocaParaData(DateTime(2026, 12, 22)).nome, 'Advento');
      expect(temaEpocaParaData(DateTime(2026, 12, 27)).nome, 'Natal');
      expect(temaEpocaParaData(DateTime(2026, 2, 18)).nome, 'Quaresma');
      expect(temaEpocaParaData(DateTime(2026, 4, 3)).nome, 'Semana Santa');
      expect(temaEpocaParaData(DateTime(2026, 4, 5)).nome, 'Páscoa');
      expect(temaEpocaParaData(DateTime(2026, 5, 24)).nome, 'Pentecostes');
      expect(temaEpocaParaData(DateTime(2026, 7, 12)).nome, 'Tempo Comum');
      // Tema é formatação: paleta e tipografia próprias por época,
      // sem fundo/textura embutidos no tema.
      for (final tema in temasEpocaArte) {
        expect(tema.estiloArte.nome, tema.nome);
      }
      final natal = temasEpocaArte.firstWhere((t) => t.nome == 'Natal');
      final quaresma = temasEpocaArte.firstWhere((t) => t.nome == 'Quaresma');
      expect(natal.fonteTitulo, 'ShemaSerif');
      expect(natal.tituloMaiusculas, isFalse);
      expect(quaresma.fonteTitulo, 'Roboto');
      expect(quaresma.tituloMaiusculas, isTrue);
      expect(natal.raioCard, greaterThan(quaresma.raioCard));
    });
  });

  group('arte do roteiro', () {
    testWidgets('título com data, tema, função com nome na frente; '
        'montar arte, baixar, partilhar, mostrar QR', (tester) async {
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
      expect(find.text('Montar arte'), findsOneWidget);
      expect(find.text('Baixar'), findsOneWidget);
      expect(find.text('Partilhar'), findsOneWidget);
      expect(find.text('QR'), findsOneWidget);
      expect(find.byType(ArteRoteiro), findsOneWidget);
      // Título "Celebração 01/01" com a data real, e o tema.
      // Advento formata o título em caixa alta espaçada.
      expect(find.text('CELEBRAÇÃO 19/12'), findsOneWidget);
      expect(find.text('A raiz de Jessé'), findsOneWidget);
      // Sem marca do app, sem título antigo e sem ícones de
      // som/música nos cards.
      expect(find.text('SHEMÁ'), findsNothing);
      expect(find.text('Celebração do teminha'), findsNothing);
      expect(find.byIcon(Icons.music_note), findsNothing);
      expect(find.byIcon(Icons.campaign), findsNothing);
      // Card: função pequenininha em cima, nome embaixo.
      expect(find.text('1'), findsOneWidget);
      expect(find.text('MONIÇÃO AMBIENTAL'), findsOneWidget);
      expect(find.text('Ana'), findsOneWidget);
      expect(find.text('CANTO DE ENTRADA'), findsOneWidget);
      expect(find.text('Canto de entrada teste'), findsOneWidget);
      expect(find.text('1ª LEITURA'), findsOneWidget);
      expect(find.text('Is 11,1-10 · Cainã'), findsOneWidget);
      final funcao = tester.getRect(find.text('MONIÇÃO AMBIENTAL'));
      final nome = tester.getRect(find.text('Ana'));
      expect(funcao.top, lessThan(nome.top));
      final fonteFuncao = tester
          .widget<Text>(find.text('MONIÇÃO AMBIENTAL'))
          .style!
          .fontSize!;
      final fonteNome = tester.widget<Text>(find.text('Ana')).style!.fontSize!;
      expect(fonteFuncao, lessThan(fonteNome));
      // Painel Montar arte: estilos, colunas e cantos.
      await tester.tap(find.text('Montar arte'));
      await tester.pumpAndSettle();
      expect(find.text('Oliva'), findsOneWidget);
      expect(find.text('Marfim'), findsOneWidget);
      expect(find.text('Céu'), findsOneWidget);
      expect(find.text('FUNDO'), findsOneWidget);
      expect(find.text('Caverna'), findsOneWidget);
      // Época do ano: celebração de 19/12 nasce no Advento
      // (formatação) e um toque no Natal troca fontes/cores sem
      // impor imagem de fundo nem textura.
      expect(find.text('ÉPOCA DO ANO'), findsOneWidget);
      expect(
        tester.widget<ArteRoteiro>(find.byType(ArteRoteiro)).temaEpoca?.nome,
        'Advento',
      );
      await tester.tap(find.text('Natal').first);
      await tester.pumpAndSettle();
      final arteNatal = tester.widget<ArteRoteiro>(find.byType(ArteRoteiro));
      expect(arteNatal.temaEpoca?.nome, 'Natal');
      expect(arteNatal.estilo.nome, 'Natal');
      expect(arteNatal.fundoImagem, isNull);
      expect(arteNatal.textura.nome, 'Nenhuma');
      expect(find.text('TEXTURA'), findsOneWidget);
      expect(find.text('Papel'), findsOneWidget);
      await tester.ensureVisible(find.text('Papel'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Papel'));
      await tester.pumpAndSettle();
      expect(find.byType(TexturaFundoArte), findsWidgets);
      expect(find.text('Pílula'), findsOneWidget);
      expect(find.text('1 coluna'), findsOneWidget);
      expect(find.text('Quadrado'), findsOneWidget);
      await tester.tap(find.text('Marfim'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('1 coluna'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('1 coluna'));
      await tester.pumpAndSettle();
      expect(find.text('MONIÇÃO AMBIENTAL'), findsOneWidget);
      // Duas partes: divide em duas páginas, distribuindo bem.
      expect(find.text('2 partes'), findsOneWidget);
      await tester.ensureVisible(find.text('2 partes'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('2 partes'));
      await tester.pumpAndSettle();
      expect(find.text('Página 1 de 2'), findsOneWidget);
      expect(find.textContaining('· 1/2'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.chevron_right));
      await tester.pumpAndSettle();
      expect(find.text('Página 2 de 2'), findsOneWidget);
      expect(find.text('CANTO FINAL'), findsOneWidget);
      await tester.ensureVisible(find.text('1 parte'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('1 parte'));
      await tester.pumpAndSettle();
      expect(find.text('Página 1 de 2'), findsNothing);
      await tester.tap(find.text('Montar arte'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('QR'));
      await tester.pumpAndSettle();
      expect(find.text('QR do roteiro'), findsOneWidget);
      // Advento formata o título em caixa alta espaçada.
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
        // Função com o nome na frente, nos cards menores.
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
        // Cor do canto mantida no card do canto: no estilo limpo
        // aprovado é cor chapada dela, com sombra macia.
        final corAzul = Color(corFundoCanto('Azul'));
        expect(
          find.byWidgetPredicate((w) {
            if (w is! Container || w.decoration is! BoxDecoration) {
              return false;
            }
            final d = w.decoration! as BoxDecoration;
            final cores = <Color>[?d.color, ...?d.gradient?.colors];
            return (d.boxShadow?.isNotEmpty ?? false) &&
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
      // Sem data, a arte nasce no tema da época de hoje: o título
      // segue a caixa aprovada da época (Natal e Páscoa em caixa
      // normal, Advento/Quaresma em maiúsculas), idem o rótulo.
      final temaHoje = temaEpocaParaData(DateTime.now());
      expect(
        find.text(temaHoje.tituloMaiusculas ? 'CELEBRAÇÃO' : 'Celebração'),
        findsOneWidget,
      );
      // Detalhe vazio: cai para o nome da parte, nunca card em branco.
      expect(
        find.text(
          temaHoje.rotuloMaiusculas ? 'CANTO DE ENTRADA' : 'Canto de entrada',
        ),
        findsOneWidget,
      );
      final um = tester.getRect(find.text('Ana'));
      final tres = tester.getRect(find.text('Todos'));
      expect((tres.left - um.left).abs(), lessThan(2));
      // Card da fileira ímpar ocupa a largura toda (texto à esquerda).
      expect(tester.takeException(), isNull);
    });

    testWidgets('marfim: canto branco é branco puro e card geral é '
        'tingido; tocar na arte abre ela inteira', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final marfim = estilosArte.firstWhere((e) => e.nome == 'Marfim');
      const roteiro = RoteiroCelebracao(
        titulo: 'Celebração do teminha',
        tema: 'Vida',
        dataHora: null,
        linhas: [
          LinhaRoteiro('Monição ambiental', 'Ana'),
          LinhaRoteiro('Canto de entrada', 'Ressuscitou', 'canto', 'Branco'),
          LinhaRoteiro('Canto final', 'Amém, amém, amém', 'canto', 'Amarelo'),
        ],
      );
      await tester.pumpWidget(
        MaterialApp(
          home: ArteRoteiro(roteiro: roteiro, estilo: marfim),
        ),
      );
      await tester.pump();
      final decoracoes = tester
          .widgetList<Container>(find.byType(Container))
          .map((c) => c.decoration)
          .whereType<BoxDecoration>()
          .toList();
      // Canto branco: branco chapado, sem degradê acinzentando.
      expect(
        decoracoes.any((d) => d.color == Colors.white && d.gradient == null),
        isTrue,
      );
      // Card geral do marfim: tingido, nunca branco puro.
      expect(marfim.corCartao, isNot(Colors.white));
      // Página: tocar na arte abre a arte inteira em tela cheia.
      await tester.pumpWidget(
        const MaterialApp(home: ArteRoteiroScreen(roteiro: roteiro)),
      );
      await tester.pump();
      await tester.tap(find.byType(ArteRoteiro));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.close), findsOneWidget);
      expect(find.byType(InteractiveViewer), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      expect(find.byType(InteractiveViewer), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });
}
