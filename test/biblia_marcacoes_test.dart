import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shema/biblia.dart';
import 'package:shema/biblia_marcacoes.dart';
import 'package:shema/screens.dart';
import 'package:shema/theme.dart';

Versiculo lucas15() => const Versiculo(
  1,
  5,
  'Nos dias de Herodes, rei da Judeia, havia um sacerdote chamado Zacarias.',
  livroCodigo: 'LUK',
  livroNome: 'Lucas',
  livroAbrev: 'Lc',
);

/// Assenta transições sem esperar pelo cursor a piscar dos campos
/// com autofocus, que nunca deixa o pumpAndSettle terminar.
Future<void> assentar(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await BibliaMarcacoes.instancia.recarregar();
  });

  group('versículo com livro', () {
    test('referência, citação e chave', () {
      final v = lucas15();
      expect(v.referencia, 'Lucas 1,5');
      expect(v.citacao, contains('Zacarias'));
      expect(v.citacao, endsWith('— Lucas 1,5'));
      expect(v.chave, 'LUK|1|5');
    });

    test('mesma chave no capítulo, na liturgia e na busca', () async {
      final biblia = await Biblia.carregar();
      final doCapitulo = biblia.porCodigo('LUK')!.versiculosDoCapitulo(1)[4];
      final daLiturgia = biblia.resolver('Lc 1,5-25').first;
      final daBusca = biblia
          .buscarTexto('Zacarias')
          .versiculos
          .firstWhere(
            (v) => v.livroCodigo == 'LUK' && v.capitulo == 1 && v.numero == 5,
          );
      expect(doCapitulo.chave, 'LUK|1|5');
      expect(daLiturgia.chave, doCapitulo.chave);
      expect(daBusca.chave, doCapitulo.chave);
      expect(daLiturgia.livroNome, 'Lucas');
    });

    test('referência com nome completo do livro', () async {
      final biblia = await Biblia.carregar();
      expect(biblia.resolver('Lucas 1,5').single.chave, 'LUK|1|5');
      expect(biblia.resolver('lucas 1,5').single.chave, 'LUK|1|5');
      expect(biblia.resolver('1 Coríntios 13,4').single.livroCodigo, '1CO');
      expect(biblia.resolver('Gênesis 1,1').single.livroCodigo, 'GEN');
      expect(biblia.resolver('Sl 23').length, greaterThan(3));
      expect(biblia.resolver('palavra solta'), isEmpty);
    });

    test('busca por texto sem acento nem caixa', () async {
      final biblia = await Biblia.carregar();
      final busca = biblia.buscarTexto('zacarias');
      expect(busca.total, greaterThan(0));
      expect(busca.versiculos.any((v) => v.chave == 'LUK|1|5'), isTrue);
      expect(biblia.buscarTexto('joao').total, greaterThan(0));
      expect(biblia.buscarTexto('x').total, 0);
      expect(normalizarTexto('Coração'), 'coracao');
    });
  });

  group('marcações salvas no aparelho', () {
    test('cor, sublinhado, favorito e nota persistem', () async {
      final marcacoes = BibliaMarcacoes();
      await marcacoes.carregar();
      final v = lucas15();
      await marcacoes.definirCor(v, CorMarcacao.oliva);
      await marcacoes.alternarSublinhado(v);
      await marcacoes.alternarFavorito(v);
      await marcacoes.definirNota(v, 'O anjo anuncia a Zacarias.');

      final relido = BibliaMarcacoes();
      await relido.carregar();
      final marcacao = relido.de(v)!;
      expect(marcacao.cor, CorMarcacao.oliva);
      expect(marcacao.sublinhado, isTrue);
      expect(marcacao.favorito, isTrue);
      expect(marcacao.nota, 'O anjo anuncia a Zacarias.');
      expect(marcacao.referencia, 'Lucas 1,5');
      expect(relido.favoritos.length, 1);
      expect(relido.comNota.length, 1);
      expect(relido.marcadas.length, 1);
      expect(relido.capituloTemMarcacao('LUK', 1), isTrue);
      expect(relido.capituloTemMarcacao('LUK', 2), isFalse);
    });

    test('tirar tudo apaga a marcação', () async {
      final marcacoes = BibliaMarcacoes();
      await marcacoes.carregar();
      final v = lucas15();
      await marcacoes.definirCor(v, CorMarcacao.dourado);
      expect(marcacoes.todas.length, 1);
      await marcacoes.definirCor(v, null);
      expect(marcacoes.todas, isEmpty);
      await marcacoes.alternarFavorito(v);
      await marcacoes.alternarFavorito(v);
      expect(marcacoes.todas, isEmpty);
      final relido = BibliaMarcacoes();
      await relido.carregar();
      expect(relido.todas, isEmpty);
    });

    test('nota vazia apaga só a nota', () async {
      final marcacoes = BibliaMarcacoes();
      await marcacoes.carregar();
      final v = lucas15();
      await marcacoes.alternarFavorito(v);
      await marcacoes.definirNota(v, 'nota');
      await marcacoes.definirNota(v, '  ');
      expect(marcacoes.de(v)!.favorito, isTrue);
      expect(marcacoes.de(v)!.nota, isEmpty);
      expect(marcacoes.comNota, isEmpty);
    });

    test('versículo sem livro não marca nem regista', () async {
      final marcacoes = BibliaMarcacoes();
      await marcacoes.carregar();
      const solto = Versiculo(1, 1, 'texto');
      await marcacoes.definirCor(solto, CorMarcacao.azul);
      await marcacoes.registrarLeitura(solto);
      expect(marcacoes.todas, isEmpty);
      expect(marcacoes.historico, isEmpty);
    });
  });

  group('histórico e continuar', () {
    test('um registro por capítulo, mais recente primeiro', () async {
      final marcacoes = BibliaMarcacoes();
      await marcacoes.carregar();
      await marcacoes.registrarLeitura(lucas15());
      await marcacoes.registrarLeitura(
        const Versiculo(
          2,
          1,
          'texto',
          livroCodigo: 'LUK',
          livroNome: 'Lucas',
          livroAbrev: 'Lc',
        ),
      );
      await marcacoes.registrarLeitura(
        const Versiculo(
          1,
          26,
          'texto',
          livroCodigo: 'LUK',
          livroNome: 'Lucas',
          livroAbrev: 'Lc',
        ),
      );
      expect(marcacoes.historico.length, 2);
      expect(marcacoes.ultimaLeitura!.titulo, 'Lucas 1');
      expect(marcacoes.ultimaLeitura!.versiculo, 26);

      final relido = BibliaMarcacoes();
      await relido.carregar();
      expect(relido.historico.length, 2);
      await relido.removerDoHistorico(relido.historico.first);
      expect(relido.historico.length, 1);
      await relido.limparHistorico();
      expect(relido.historico, isEmpty);
    });

    test('histórico tem teto', () async {
      final marcacoes = BibliaMarcacoes();
      await marcacoes.carregar();
      for (var c = 1; c <= 40; c++) {
        await marcacoes.registrarLeitura(
          Versiculo(
            c,
            1,
            'texto',
            livroCodigo: 'PSA',
            livroNome: 'Salmos',
            livroAbrev: 'Sl',
          ),
        );
      }
      expect(marcacoes.historico.length, 30);
      expect(marcacoes.ultimaLeitura!.capitulo, 40);
    });
  });

  group('leitura tocável', () {
    Future<void> abrirLeitura(WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await Biblia.carregar();
      await tester.runAsync(() => BibliaMarcacoes.instancia.recarregar());
      await tester.pumpWidget(
        MaterialApp(
          theme: shemaTheme(),
          home: LeituraBibliaScreen(
            titulo: 'Lucas 1',
            versiculos: [
              lucas15(),
              const Versiculo(
                1,
                6,
                'Ambos eram justos diante de Deus.',
                livroCodigo: 'LUK',
                livroNome: 'Lucas',
                livroAbrev: 'Lc',
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('tocar seleciona e abre as ferramentas', (tester) async {
      await abrirLeitura(tester);
      await tester.tap(find.textContaining('Zacarias', findRichText: true));
      await tester.pumpAndSettle();
      expect(find.text('Lucas 1,5'), findsOneWidget);
      expect(find.text('Sublinhar'), findsOneWidget);
      expect(find.text('Favoritar'), findsOneWidget);
      expect(find.text('Escrever nota'), findsOneWidget);
      expect(find.text('Copiar citação'), findsOneWidget);
      expect(find.text('Partilhar citação'), findsOneWidget);
      for (final cor in CorMarcacao.values) {
        expect(find.bySemanticsLabel(cor.nome), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('marcar com cor, sublinhar e favoritar salva', (tester) async {
      await abrirLeitura(tester);
      await tester.tap(find.textContaining('Zacarias', findRichText: true));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Oliva'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sublinhar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Favoritar'));
      await tester.pumpAndSettle();
      final marcacao = BibliaMarcacoes.instancia.de(lucas15())!;
      expect(marcacao.cor, CorMarcacao.oliva);
      expect(marcacao.sublinhado, isTrue);
      expect(marcacao.favorito, isTrue);
      await tester.tap(find.byTooltip('Fechar'));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.star), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('escrever nota guarda e aparece na leitura', (tester) async {
      await abrirLeitura(tester);
      await tester.tap(find.textContaining('Zacarias', findRichText: true));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Escrever nota'));
      await assentar(tester);
      expect(find.text('Nota · Lucas 1,5'), findsOneWidget);
      await tester.enterText(
        find.byType(TextField),
        'Deus ouviu a oração de Zacarias.',
      );
      await tester.tap(find.text('Salvar nota'));
      await assentar(tester);
      await tester.pump(const Duration(milliseconds: 600));
      expect(
        BibliaMarcacoes.instancia.de(lucas15())!.nota,
        'Deus ouviu a oração de Zacarias.',
      );
      expect(find.text('Deus ouviu a oração de Zacarias.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('copiar e partilhar a citação', (tester) async {
      String? copiado;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (chamada) async {
          if (chamada.method == 'Clipboard.setData') {
            copiado = (chamada.arguments as Map)['text'] as String;
          }
          return null;
        },
      );
      String? partilhado;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('br.com.cainalo.shema/partilha'),
        (chamada) async {
          partilhado = (chamada.arguments as Map)['texto'] as String;
          return true;
        },
      );
      addTearDown(() {
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        );
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          const MethodChannel('br.com.cainalo.shema/partilha'),
          null,
        );
      });

      await abrirLeitura(tester);
      await tester.tap(find.textContaining('Zacarias', findRichText: true));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Copiar citação'));
      await tester.pumpAndSettle();
      expect(copiado, contains('Zacarias'));
      expect(copiado, endsWith('— Lucas 1,5'));
      expect(find.text('Citação copiada'), findsOneWidget);

      await tester.tap(find.textContaining('Zacarias', findRichText: true));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Partilhar citação'));
      await tester.pumpAndSettle();
      expect(partilhado, endsWith('— Lucas 1,5'));
      expect(tester.takeException(), isNull);
    });

    testWidgets('leitura regista o ponto para continuar', (tester) async {
      await abrirLeitura(tester);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
      expect(BibliaMarcacoes.instancia.ultimaLeitura!.titulo, 'Lucas 1');
      expect(BibliaMarcacoes.instancia.ultimaLeitura!.versiculo, 5);
    });
  });

  group('páginas da Bíblia', () {
    Future<void> abrirBiblia(
      WidgetTester tester, {
      Size tamanho = const Size(390, 844),
    }) async {
      tester.view.physicalSize = tamanho;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await Biblia.carregar();
      await tester.pumpWidget(
        MaterialApp(theme: shemaTheme(), home: const BibliaScreen()),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('continuar, marcações e histórico', (tester) async {
      final marcacoes = BibliaMarcacoes.instancia;
      await tester.runAsync(() async {
        await marcacoes.recarregar();
        await marcacoes.registrarLeitura(lucas15());
        await marcacoes.definirCor(lucas15(), CorMarcacao.dourado);
        await marcacoes.alternarFavorito(lucas15());
        await marcacoes.definirNota(lucas15(), 'Nota de teste');
      });
      await abrirBiblia(tester);
      expect(find.text('Continuar · Lucas 1'), findsOneWidget);
      expect(find.text('Buscar'), findsOneWidget);
      expect(find.text('Marcações'), findsOneWidget);
      expect(find.text('Histórico'), findsOneWidget);
      // Sem sobreposição: Antigo Testamento e Gênesis nascem
      // abaixo dos botões, mesmo com o Continuar no topo.
      final botoesBase = tester.getRect(find.text('Histórico')).bottom;
      expect(
        tester.getRect(find.text('Antigo Testamento')).top,
        greaterThanOrEqualTo(botoesBase),
      );
      expect(
        tester.getRect(find.text('Gênesis')).top,
        greaterThanOrEqualTo(botoesBase),
      );
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Marcações'));
      await tester.pumpAndSettle();
      expect(find.text('Lucas 1,5'), findsOneWidget);
      expect(find.text('Nota de teste'), findsOneWidget);
      // Filtros escondidos: botão redondo mostra no topo.
      expect(find.text('Favoritos'), findsNothing);
      await tester.tap(find.bySemanticsLabel('Mostrar filtros'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Favoritos'));
      await tester.pumpAndSettle();
      expect(find.text('Lucas 1,5'), findsOneWidget);
      await tester.tap(find.text('Notas'));
      await tester.pumpAndSettle();
      expect(find.text('Lucas 1,5'), findsOneWidget);
      // Tocar na marcação volta ao capítulo, na página do versículo.
      await tester.tap(find.text('Lucas 1,5'));
      await tester.pumpAndSettle();
      expect(find.text('Lucas 1'), findsOneWidget);
      expect(
        find.textContaining('turno sacerdotal de Abias', findRichText: true),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('histórico mostra o ponto e continua', (tester) async {
      await tester.runAsync(() async {
        await BibliaMarcacoes.instancia.recarregar();
        await BibliaMarcacoes.instancia.registrarLeitura(lucas15());
      });
      await abrirBiblia(tester);
      await tester.tap(find.text('Histórico'));
      await tester.pumpAndSettle();
      expect(find.text('Lucas 1'), findsOneWidget);
      expect(find.text('Versículo 5'), findsOneWidget);
      await tester.tap(find.text('Lucas 1'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Zacarias', findRichText: true), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('busca por referência e por palavra', (tester) async {
      await abrirBiblia(tester);
      await tester.tap(find.text('Buscar'));
      await assentar(tester);
      await tester.enterText(find.byType(TextField), 'Lucas 1,5');
      await tester.tap(find.text('Buscar').last);
      await assentar(tester);
      expect(find.text('Ler a referência'), findsOneWidget);
      await tester.tap(find.text('Lucas 1,5').last);
      await assentar(tester);
      expect(find.text('Lucas 1'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('busca por palavra encontra o versículo', (tester) async {
      await abrirBiblia(tester);
      await tester.tap(find.text('Buscar'));
      await assentar(tester);
      await tester.enterText(
        find.byType(TextField),
        'turno sacerdotal de Abias',
      );
      await tester.tap(find.text('Buscar').last);
      await assentar(tester);
      expect(find.textContaining('resultado'), findsOneWidget);
      expect(find.text('Lucas 1,5'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('sem estouro deitado: Bíblia e leitura', (tester) async {
      await tester.runAsync(() async {
        await BibliaMarcacoes.instancia.recarregar();
        await BibliaMarcacoes.instancia.registrarLeitura(lucas15());
      });
      await abrirBiblia(tester, tamanho: const Size(844, 390));
      expect(find.text('Continuar · Lucas 1'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Continuar · Lucas 1'));
      await tester.pumpAndSettle();
      expect(find.text('Lucas 1'), findsOneWidget);
      expect(tester.takeException(), isNull);
      // Ferramentas também cabem deitado.
      await tester.ensureVisible(
        find.textContaining('Zacarias', findRichText: true).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.textContaining('Zacarias', findRichText: true).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Partilhar citação'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
