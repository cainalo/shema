/// Data/hora da celebração, aviso, escrita da parte e leitura paginada.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shema/models.dart';
import 'package:shema/preparacao_data.dart';
import 'package:shema/screens_preparacao_data.dart';
import 'package:shema/theme.dart';

void main() {
  group('migração do campo data antigo', () {
    test('ISO vira data da primeira celebração', () {
      final p = Preparacao.fromJson({
        'id': 'a',
        'nome': 'Teminha',
        'tipo': 'teminha',
        'data': '2026-12-26T19:00:00.000',
        'celebracoes': [
          {'titulo': 'Celebração', 'tipo': 'celebracao', 'partes': []},
        ],
      });
      expect(p.celebracoes.first.dataHora, DateTime(2026, 12, 26, 19));
    });

    test('dd/mm/aaaa com hora também migra', () {
      final p = Preparacao.fromJson({
        'id': 'a',
        'nome': 'Teminha',
        'data': '26/12/2026 19:30',
        'partes': [],
      });
      expect(p.celebracoes.first.dataHora, DateTime(2026, 12, 26, 19, 30));
    });

    test('texto livre não vira data', () {
      expect(interpretarDataAntiga('sábado que vem'), isNull);
      expect(interpretarDataAntiga('31/02/2026'), isNull);
      expect(interpretarDataAntiga(''), isNull);
    });

    test('data estruturada ganha do texto antigo', () {
      final p = Preparacao.fromJson({
        'id': 'a',
        'nome': 'Temão',
        'data': '2026-12-26T19:00:00.000',
        'celebracoes': [
          {'titulo': '1ª', 'dataHora': '2027-01-09T20:00:00.000', 'partes': []},
        ],
      });
      expect(p.celebracoes.first.dataHora, DateTime(2027, 1, 9, 20));
    });
  });

  group('marcar data e JSON', () {
    test('temão guarda data por celebração e data antiga em sincronia', () {
      final p = Preparacao.temao(id: 't', nome: 'Temão', membros: ['Ana']);
      p.marcarData(2, DateTime(2027, 1, 16, 19));
      p.marcarData(0, DateTime(2027, 1, 9, 20));
      final json = p.toJson();
      expect(json['data'], DateTime(2027, 1, 9, 20).toIso8601String());
      final volta = Preparacao.fromJson(json);
      expect(volta.celebracoes[0].dataHora, DateTime(2027, 1, 9, 20));
      expect(volta.celebracoes[1].dataHora, isNull);
      expect(volta.celebracoes[2].dataHora, DateTime(2027, 1, 16, 19));
      volta.marcarData(0, null);
      volta.marcarData(2, null);
      expect(volta.data, '');
    });

    test('aviso ligado por padrão e desligar sobrevive ao JSON', () {
      final p = Preparacao.teminha(id: 't', nome: 'Teminha');
      expect(p.avisoLigado, isTrue);
      p.avisoLigado = false;
      expect(Preparacao.fromJson(p.toJson()).avisoLigado, isFalse);
      // JSON antigo sem o campo: ligado.
      final antigo = p.toJson()..remove('avisoLigado');
      expect(Preparacao.fromJson(antigo).avisoLigado, isTrue);
    });
  });

  group('texto da parte', () {
    test('monição escrita sobrevive ao JSON e à sala (toJson completo)', () {
      final p = Preparacao.teminha(id: 't', nome: 'Teminha');
      final monicao = p.partes.firstWhere(
        (parte) => parte.nome == 'Monição da 1ª leitura',
      );
      monicao.texto = 'Irmãos, esta leitura fala do Bom Pastor.';
      monicao.nota = 'chegar cedo';
      final volta = Preparacao.fromJson(p.toJson());
      final parte = volta.partes.firstWhere(
        (parte) => parte.nome == 'Monição da 1ª leitura',
      );
      expect(parte.texto, 'Irmãos, esta leitura fala do Bom Pastor.');
      expect(parte.nota, 'chegar cedo');
    });

    test('JSON antigo sem texto lê vazio', () {
      final parte = PartePreparacao.fromJson({
        'nome': 'Monição ambiental',
        'nota': 'nota antiga',
      });
      expect(parte.texto, '');
      expect(parte.nota, 'nota antiga');
    });

    test('rótulos por categoria', () {
      PartePreparacao parte(String categoria, [String texto = '']) =>
          PartePreparacao(nome: 'x', categoria: categoria, texto: texto);
      expect(rotuloEscreverParte(parte('monicao')), 'Escrever a monição');
      expect(rotuloEscreverParte(parte('monicao-canto')), 'Escrever a monição');
      expect(rotuloEscreverParte(parte('catequese')), 'Escrever a catequese');
      expect(
        rotuloEscreverParte(parte('monicao', 'já escrevi')),
        'Minha monição',
      );
      expect(rotuloEscreverParte(parte('leitura')), 'Minhas anotações');
      expect(rotuloEscreverParte(parte('evangelho')), 'Minhas anotações');
      expect(rotuloEscreverParte(parte('canto')), 'Minhas anotações');
      expect(tituloTextoParte(parte('leitura')), 'Minhas anotações');
      expect(tituloTextoParte(parte('questionario')), 'Meu grupo');
    });
  });

  group('contagem e próxima celebração', () {
    final agora = DateTime(2026, 12, 19, 16); // sábado

    test('rótulos', () {
      expect(rotuloContagem(DateTime(2026, 12, 19, 19), agora: agora), 'em 3h');
      expect(
        rotuloContagem(DateTime(2026, 12, 19, 18, 30), agora: agora),
        'em 2h30',
      );
      expect(
        rotuloContagem(DateTime(2026, 12, 20, 19), agora: agora),
        'amanhã às 19h',
      );
      expect(
        rotuloContagem(DateTime(2026, 12, 26, 19), agora: agora),
        'em 7 dias · sáb, 26 de dez · 19h',
      );
      expect(
        rotuloContagem(DateTime(2026, 12, 18, 19), agora: agora),
        'já passou',
      );
    });

    test('próxima ignora passadas e sem data', () {
      final p = Preparacao.temao(id: 't', nome: 'Temão');
      p.marcarData(0, DateTime(2026, 12, 12, 19)); // passou
      p.marcarData(3, DateTime(2027, 1, 23, 19));
      p.marcarData(1, DateTime(2027, 1, 9, 19));
      final proxima = proximaCelebracaoMarcada([p], agora: agora);
      expect(proxima?.celebracao.titulo, contains('2ª'));
      expect(
        proximaCelebracaoMarcada([
          Preparacao.teminha(id: 'x', nome: 'Sem data'),
        ], agora: agora),
        isNull,
      );
    });
  });

  group('momentos do aviso', () {
    final agora = DateTime(2026, 12, 19, 16);

    test('1 dia antes e 2h antes', () {
      final momentos = momentosAviso(DateTime(2026, 12, 26, 19), agora: agora);
      expect(momentos.map((m) => m.quando), [
        DateTime(2026, 12, 25, 19),
        DateTime(2026, 12, 26, 17),
      ]);
      expect(momentos.map((m) => m.rotulo), ['amanhã', 'daqui a pouco']);
    });

    test('marcada para amanhã: só o de 2h antes', () {
      // 1 dia antes (hoje 10h) já passou; sobra o de 2h antes.
      final momentos = momentosAviso(DateTime(2026, 12, 20, 10), agora: agora);
      expect(momentos.single.quando, DateTime(2026, 12, 20, 8));
    });

    test('em cima da hora: aviso daqui a 1 minuto', () {
      final momentos = momentosAviso(DateTime(2026, 12, 19, 17), agora: agora);
      expect(momentos.single.quando, agora.add(const Duration(minutes: 1)));
    });

    test('passada: nenhum aviso; ids estáveis e distintos', () {
      expect(momentosAviso(DateTime(2026, 12, 18, 19), agora: agora), isEmpty);
      expect(idAviso('abc', 0, 0), idAviso('abc', 0, 0));
      expect(idAviso('abc', 0, 0), isNot(idAviso('abc', 0, 1)));
      expect(idAviso('abc', 0, 0), isNot(idAviso('xyz', 0, 0)));
      expect(idAviso('abc', 3, 1), lessThan(0x7fffffff));
    });
  });

  group('paginar leitura', () {
    test('texto curto é uma página; vazio também', () {
      expect(paginarTexto('Paz, irmãos.', maxCaracteres: 400), [
        'Paz, irmãos.',
      ]);
      expect(paginarTexto('  ', maxCaracteres: 400), ['']);
    });

    test('corta em frase e não perde palavras', () {
      final frase = 'O Senhor é o meu pastor e nada me faltará. ';
      final texto = frase * 30;
      final paginas = paginarTexto(texto, maxCaracteres: 200);
      expect(paginas.length, greaterThan(3));
      for (final pagina in paginas) {
        expect(pagina.length, lessThanOrEqualTo(200));
      }
      expect(contarPalavras(paginas.join(' ')), contarPalavras(texto));
    });

    test('parágrafos são respeitados', () {
      final texto = '${'a' * 90}\n\n${'b' * 90}\n\n${'c' * 90}';
      final paginas = paginarTexto(texto, maxCaracteres: 120);
      expect(paginas, ['a' * 90, 'b' * 90, 'c' * 90]);
    });
  });

  group('encontro de preparação', () {
    test('data, aviso próprio e tarefas sobrevivem ao JSON', () {
      final p = Preparacao.teminha(id: 't', nome: 'Teminha', membros: ['Ana']);
      p.encontroDataHora = DateTime(2026, 12, 22, 19, 30);
      p.avisoEncontroLigado = false;
      p.encontroTarefas.add(
        TarefaEncontro(tarefa: 'Levar a Bíblia', responsavel: 'Ana'),
      );
      final volta = Preparacao.fromJson(p.toJson());
      expect(volta.encontroDataHora, DateTime(2026, 12, 22, 19, 30));
      expect(volta.avisoEncontroLigado, isFalse);
      expect(volta.avisoLigado, isTrue); // avisos independentes
      expect(volta.encontroTarefas.single.tarefa, 'Levar a Bíblia');
      expect(volta.encontroTarefas.single.responsavel, 'Ana');
      // JSON antigo sem encontro: sem data, aviso ligado, sem tarefas.
      final antigo = Preparacao.fromJson({
        'id': 'x',
        'nome': 'Antiga',
        'partes': [],
      });
      expect(antigo.encontroDataHora, isNull);
      expect(antigo.avisoEncontroLigado, isTrue);
      expect(antigo.encontroTarefas, isEmpty);
    });

    test('próximo marco escolhe o encontro quando ele vem antes', () {
      final agora = DateTime(2026, 12, 19, 16);
      final p = Preparacao.teminha(id: 't', nome: 'Teminha');
      p.marcarData(0, DateTime(2026, 12, 26, 19));
      p.encontroDataHora = DateTime(2026, 12, 22, 19);
      var marco = proximoMarco([p], agora: agora);
      expect(marco?.ehEncontro, isTrue);
      expect(marco?.titulo, 'Encontro de preparação');
      // Encontro passado: o marco passa a ser a celebração.
      p.encontroDataHora = DateTime(2026, 12, 18, 19);
      marco = proximoMarco([p], agora: agora);
      expect(marco?.ehEncontro, isFalse);
      expect(marco?.dataHora, DateTime(2026, 12, 26, 19));
    });

    test('id do aviso do encontro não colide com celebrações', () {
      final ids = {
        for (var c = 0; c < 9; c++)
          for (var m = 0; m < 2; m++) idAviso('abc', c, m),
      };
      expect(ids.length, 18);
    });
  });

  group('telas', () {
    Future<void> montar(WidgetTester tester, Widget tela) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(theme: shemaTheme(), home: tela));
      await tester.pump();
    }

    testWidgets('editor salva com debounce e conta palavras', (tester) async {
      var salvo = '';
      await montar(
        tester,
        EditorTextoScreen(
          titulo: 'Minha monição',
          textoInicial: '',
          aoMudar: (texto) => salvo = texto,
        ),
      );
      await tester.enterText(
        find.byType(TextField),
        'Irmãos, escutemos esta leitura com o coração aberto.',
      );
      await tester.pump();
      expect(find.text('8 palavras'), findsOneWidget);
      expect(salvo, ''); // ainda no debounce
      await tester.pump(const Duration(milliseconds: 800));
      expect(salvo, contains('coração aberto'));
      expect(find.text('Salvo'), findsOneWidget);
    });

    testWidgets('leitura pagina em fonte grande', (tester) async {
      final texto = List.filled(
        24,
        'O Senhor é o meu pastor e nada me faltará nesta noite.',
      ).join(' ');
      await montar(
        tester,
        LeituraParteScreen(titulo: 'Minha monição', texto: texto),
      );
      expect(find.textContaining('de '), findsWidgets);
      final primeira = find.text('Próxima');
      expect(primeira, findsOneWidget);
      await tester.tap(primeira);
      await tester.pump();
      expect(find.textContaining('2 de '), findsOneWidget);
    });

    testWidgets('data: marcar dia e hora grava na celebração', (tester) async {
      final preparacao = Preparacao.teminha(id: 't', nome: 'Teminha');
      var salvou = 0;
      await montar(
        tester,
        DataCelebracaoScreen(preparacao: preparacao, aoSalvar: () => salvou++),
      );
      // Hub dos dois marcos.
      expect(find.text('Encontro de preparação'), findsOneWidget);
      expect(find.text('Celebração'), findsOneWidget);
      await tester.tap(find.text('Celebração'));
      await tester.pumpAndSettle();
      expect(find.text('Marcar data'), findsOneWidget);
      expect(find.text('Avisar 1 dia e 2h antes'), findsOneWidget);
      await tester.tap(find.text('Marcar data'));
      await tester.pumpAndSettle();
      expect(find.text('Que dia?'), findsOneWidget);
      // Um dia futuro qualquer do mês exibido (ou do seguinte).
      final hoje = DateTime.now();
      if (hoje.day > 20) {
        await tester.tap(find.byIcon(Icons.chevron_right_rounded).first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('15'));
      } else {
        await tester.tap(find.text('${hoje.day + 5}'));
      }
      await tester.pumpAndSettle();
      expect(find.text('Que hora?'), findsOneWidget);
      await tester.tap(find.text('20h'));
      await tester.pump();
      await tester.tap(find.text('Confirmar'));
      await tester.pumpAndSettle();
      final dataHora = preparacao.celebracoes.first.dataHora;
      expect(dataHora, isNotNull);
      expect(dataHora!.hour, 20);
      expect(dataHora.isAfter(DateTime.now()), isTrue);
      expect(salvou, greaterThan(0));
      expect(preparacao.data, dataHora.toIso8601String());
    });

    testWidgets('data: desligar o aviso grava na preparação', (tester) async {
      final preparacao = Preparacao.teminha(id: 't', nome: 'Teminha');
      await montar(
        tester,
        DataCelebracaoScreen(preparacao: preparacao, aoSalvar: () {}),
      );
      await tester.tap(find.text('Celebração'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(Switch));
      await tester.pump();
      expect(preparacao.avisoLigado, isFalse);
      expect(preparacao.avisoEncontroLigado, isTrue);
    });

    testWidgets('encontro: marcar data, tarefa e responsável', (tester) async {
      final preparacao = Preparacao.teminha(
        id: 't',
        nome: 'Teminha',
        membros: ['Ana', 'Pedro'],
      );
      await montar(
        tester,
        DataCelebracaoScreen(preparacao: preparacao, aoSalvar: () {}),
      );
      await tester.tap(find.text('Encontro de preparação'));
      await tester.pumpAndSettle();
      expect(find.text('Quem faz o quê'), findsOneWidget);
      await tester.tap(find.text('Marcar data e horário'));
      await tester.pumpAndSettle();
      final hoje = DateTime.now();
      if (hoje.day > 20) {
        await tester.tap(find.byIcon(Icons.chevron_right_rounded).first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('15'));
      } else {
        await tester.tap(find.text('${hoje.day + 3}'));
      }
      await tester.pumpAndSettle();
      await tester.tap(find.text('20h'));
      await tester.pump();
      await tester.tap(find.text('Confirmar'));
      await tester.pumpAndSettle();
      expect(preparacao.encontroDataHora, isNotNull);
      expect(preparacao.encontroDataHora!.hour, 20);
      // Nova tarefa com responsável do grupo. (Espera o aviso de
      // permissão sair da frente do botão.)
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nova tarefa'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Levar a Bíblia');
      await tester.tap(find.text('Salvar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ana'));
      await tester.pumpAndSettle();
      expect(preparacao.encontroTarefas.single.tarefa, 'Levar a Bíblia');
      expect(preparacao.encontroTarefas.single.responsavel, 'Ana');
      // Desligar o aviso do encontro não mexe no da celebração.
      await tester.tap(find.byType(Switch));
      await tester.pump();
      expect(preparacao.avisoEncontroLigado, isFalse);
      expect(preparacao.avisoLigado, isTrue);
    });
  });
}
