import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shema/models.dart';
import 'package:shema/screens.dart';
import 'package:shema/store.dart';
import 'package:shema/tempo_liturgico.dart';
import 'package:shema/theme.dart';
import 'package:shema/update.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('cor e decoração do tempo', () {
    // Datas de 2026 conferidas: Páscoa 5/4, Pentecostes 24/5,
    // Advento desde 29/11, Gaudete 13/12, Laetare 15/3.
    final casos = <(DateTime, String, String, MotivoLiturgico)>[
      (DateTime(2026, 12, 19), 'Advento', 'Roxo', MotivoLiturgico.velas),
      (DateTime(2026, 12, 13), 'Advento', 'Rosa', MotivoLiturgico.velas),
      (
        DateTime(2026, 12, 25),
        'Tempo do Natal',
        'Branco',
        MotivoLiturgico.estrela,
      ),
      (
        DateTime(2026, 1, 4),
        'Tempo do Natal',
        'Branco',
        MotivoLiturgico.estrela,
      ),
      (DateTime(2026, 6, 1), 'Tempo Comum', 'Verde', MotivoLiturgico.oliveira),
      (DateTime(2026, 2, 18), 'Quaresma', 'Roxo', MotivoLiturgico.deserto),
      (DateTime(2026, 3, 15), 'Quaresma', 'Rosa', MotivoLiturgico.velas),
      (DateTime(2026, 3, 29), 'Quaresma', 'Vermelho', MotivoLiturgico.cruz),
      (
        DateTime(2026, 4, 2),
        'Tríduo Pascal',
        'Branco',
        MotivoLiturgico.solNascente,
      ),
      (DateTime(2026, 4, 3), 'Tríduo Pascal', 'Vermelho', MotivoLiturgico.cruz),
      (
        DateTime(2026, 4, 5),
        'Tempo Pascal',
        'Branco',
        MotivoLiturgico.solNascente,
      ),
      (
        DateTime(2026, 5, 24),
        'Tempo Pascal',
        'Vermelho',
        MotivoLiturgico.chamas,
      ),
      (DateTime(2026, 11, 1), 'Tempo Comum', 'Branco', MotivoLiturgico.halos),
      (DateTime(2026, 11, 2), 'Tempo Comum', 'Preto', MotivoLiturgico.velas),
      (DateTime(2026, 8, 16), 'Tempo Comum', 'Branco', MotivoLiturgico.mariano),
      (
        DateTime(2026, 12, 26),
        'Tempo do Natal',
        'Vermelho',
        MotivoLiturgico.chamas,
      ),
    ];
    for (final (data, tempo, cor, motivo) in casos) {
      test('$data é $tempo $cor', () {
        final d = decoracaoDoDia(data);
        expect(d.nomeTempo, tempo);
        expect(d.nomeCor, cor);
        expect(d.paleta.motivo, motivo);
        expect(d.frase, isNotEmpty);
      });
    }

    test('imagens das festas', () {
      expect(
        decoracaoDoDia(DateTime(2026, 12, 25)).imagem,
        'assets/capas/natal.webp',
      );
      expect(
        decoracaoDoDia(DateTime(2026, 4, 5)).imagem,
        'assets/capas/pascoa.webp',
      );
      expect(
        decoracaoDoDia(DateTime(2026, 2, 18)).imagem,
        'assets/capas/quaresma.webp',
      );
      expect(
        decoracaoDoDia(DateTime(2026, 5, 24)).imagem,
        'assets/capas/pentecostes.webp',
      );
      expect(
        decoracaoDoDia(DateTime(2026, 12, 19)).imagem,
        'assets/capas/advento.webp',
      );
    });

    test('programação muda por semana e antífona', () {
      expect(
        decoracaoDoDia(DateTime(2026, 12, 19)).tituloCurto,
        'Ó Raiz de Jessé',
      );
      expect(decoracaoDoDia(DateTime(2026, 12, 1)).tituloCurto, 'Vigia');
      expect(decoracaoDoDia(DateTime(2026, 2, 23)).tituloCurto, 'Deserto');
      expect(
        decoracaoDoDia(DateTime(2026, 4, 6)).tituloCurto,
        'Oito dias de aleluia',
      );
      expect(decoracaoDoDia(DateTime(2026, 11, 2)).acao, AcaoTempo.intencao);
    });

    test('santo do dia com frase sem biografia inventada', () {
      final d = decoracaoDoDia(DateTime(2026, 12, 26));
      expect(d.liturgia.santo, contains('Estêvão'));
      expect(fraseDoSanto(d.liturgia), isNotEmpty);
      expect(decoracaoDoDia(DateTime(2026, 12, 19)).temSanto, isTrue);
    });

    test('contraste do acento sobre a noite', () {
      for (final paleta in [
        PaletaLiturgica.roxa,
        PaletaLiturgica.rosa,
        PaletaLiturgica.verde,
        PaletaLiturgica.branca,
        PaletaLiturgica.vermelha,
        PaletaLiturgica.preta,
      ]) {
        final l1 = paleta.acentoClaro.computeLuminance();
        final l2 = ShemaColors.noite.computeLuminance();
        final contraste = (l1 + 0.05) / (l2 + 0.05);
        expect(contraste, greaterThan(4.5), reason: paleta.nomeCor);
      }
    });
  });

  group('atualização com prévia e espera', () {
    test('prévia vem da release, bloco novo e linha antiga', () {
      expect(
        novidadesDaRelease(
          'Shema-Version: 1.6.0+8\n'
          'Shema-Novidades: A cor do tempo; Festas decoradas; Santo do dia',
        ).map((n) => n.titulo),
        ['A cor do tempo', 'Festas decoradas', 'Santo do dia'],
      );
      final bloco = novidadesDaRelease(
        'Shema-Version: 2.26.0+51\n'
        'Shema-Novidades:\n'
        '- Ficha no teu tom | Todas as notas acompanham. | '
        'assets/novidades/ficha-tom-bracadeira.webp\n'
        '- Canto limpo | Só as três versões e Gravar. | '
        'assets/novidades/canto-vidro.webp\n'
        '\n## Dabar\n',
      );
      expect(bloco, hasLength(2));
      expect(bloco.first.titulo, 'Ficha no teu tom');
      expect(bloco.first.descricao, 'Todas as notas acompanham.');
      expect(bloco.first.imagem, 'assets/novidades/ficha-tom-bracadeira.webp');
      expect(novidadesDaRelease('sem linha'), isEmpty);
    });

    test('download dentro do app: progresso, tamanho e APK válido', () {
      // Progresso real para a barra da espera; sem total, indeterminado.
      expect(progressoDownload(0, 100), 0);
      expect(progressoDownload(42, 100), closeTo(0.42, 0.001));
      expect(progressoDownload(120, 100), 1);
      expect(progressoDownload(10, 0), isNull);
      expect(progressoDownload(10, -1), isNull);
      // Tamanho em pt-BR para acompanhar a espera.
      expect(formatarTamanho(512 * 1024), '512 KB');
      expect(formatarTamanho(70 * 1024 * 1024), '70,0 MB');
      // Só abre o instalador se o baixado for mesmo um APK (ZIP).
      expect(
        apkPareceValido([0x50, 0x4B, 0x03, 0x04], 70 * 1024 * 1024),
        isTrue,
      );
      expect(apkPareceValido('<htm'.codeUnits, 70 * 1024 * 1024), isFalse);
      expect(apkPareceValido([0x50, 0x4B, 0x03, 0x04], 500), isFalse);
    });

    testWidgets('tela inteira opaca, stories e baixar sempre visível', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: TelaAtualizacao(
            agora: DateTime(2026, 12, 25),
            atualizacao: const AtualizacaoInfo(
              versao: '2.26.0+51',
              urlDownload: 'https://example.com/Shema.apk',
              novidades: [
                NovidadeAtualizacao(
                  titulo: 'Ficha no teu tom',
                  descricao: 'Todas as notas acompanham.',
                  imagem: 'assets/intencoes/fe.webp',
                ),
                NovidadeAtualizacao(
                  titulo: 'Canto limpo',
                  descricao: 'Só as três versões e Gravar.',
                  imagem: 'assets/intencoes/comunidade.webp',
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Tem Dabar novo!'), findsOneWidget);
      expect(find.text('Versão 2.26.0'), findsOneWidget);
      expect(find.text('Ficha no teu tom'), findsOneWidget);
      // Baixar não fica escondido atrás das stories.
      expect(find.text('Baixar atualização'), findsOneWidget);
      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
      expect(scaffold.backgroundColor, ShemaColors.fundoLimpo);
      expect(find.byType(Dialog), findsNothing);
      // Tocar no lado direito passa a story, como stories.
      await tester.tapAt(const Offset(340, 420));
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('Canto limpo'), findsOneWidget);
      expect(find.text('Baixar atualização'), findsOneWidget);
      // Voltar não sai da tela de atualização.
      final popScope = tester.widget<PopScope>(find.byType(PopScope).first);
      expect(popScope.canPop, isFalse);
      expect(tester.takeException(), isNull);
    });
  });

  group('home e abertura decoradas', () {
    testWidgets('home mostra tempo, cor e santo sem corte', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final store = ShemaStore();
      await store.carregar();
      for (final tamanho in [const Size(390, 844), const Size(844, 390)]) {
        tester.view.physicalSize = tamanho;
        tester.view.devicePixelRatio = 1;
        await tester.pumpWidget(
          MaterialApp(
            home: HomeScreen(store: store, agora: DateTime(2026, 12, 19)),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull, reason: '$tamanho');
      }
      tester.view.physicalSize = const Size(390, 844);
      await tester.pumpWidget(
        MaterialApp(
          home: HomeScreen(store: store, agora: DateTime(2026, 12, 19)),
        ),
      );
      await tester.pump();
      expect(find.text('Advento'), findsOneWidget);
      expect(find.text('Cor Roxo'), findsOneWidget);
      expect(find.textContaining('Urbano'), findsOneWidget);
      addTearDown(tester.view.reset);
    });

    testWidgets('abertura de Natal entra ao tocar', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      var entrou = false;
      await tester.pumpWidget(
        MaterialApp(
          home: AberturaShema(
            agora: DateTime(2026, 12, 25),
            aoEntrar: () => entrou = true,
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Nasceu para nós'), findsOneWidget);
      expect(find.text('Tempo do Natal · Branco'), findsOneWidget);
      await tester.tap(find.text('Entrar'));
      expect(entrou, isTrue);
      expect(tester.takeException(), isNull);
    });
  });

  group('organização da preparação', () {
    testWidgets('temão: perguntas dentro da 3ª celebração', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final store = ShemaStore();
      await store.carregar();
      store.preparacoes = [
        Preparacao.temao(
          id: 't',
          nome: 'Temão — O Bom Pastor',
          membros: ['Cainã', 'Ana'],
        ),
      ];
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(home: PreparacaoScreen(store: store)),
      );
      await tester.pump();
      // Lista de preparações, sem perguntas soltas.
      expect(find.text('Perguntas do questionário'), findsNothing);
      await tester.tap(find.text('Temão — O Bom Pastor'));
      await tester.pumpAndSettle();
      // Página do temão: grupo, datas e as 4 celebrações.
      expect(find.text('Grupo'), findsOneWidget);
      expect(find.text('Datas'), findsOneWidget);
      expect(find.text('1ª celebração'), findsOneWidget);
      expect(find.text('3ª celebração — questionário'), findsOneWidget);
      expect(find.text('Perguntas do questionário'), findsNothing);
      await tester.tap(find.text('3ª celebração — questionário'));
      await tester.pumpAndSettle();
      // Dentro da 3ª: perguntas primeiro, depois os grupos.
      expect(find.text('Perguntas do questionário'), findsOneWidget);
      expect(find.text('Grupo na casa de Cainã'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('teminha abre direto na celebração, na ordem', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final store = ShemaStore();
      await store.carregar();
      store.preparacoes = [
        Preparacao.teminha(
          id: 't',
          nome: 'Teminha de sábado',
          membros: ['Ana'],
        ),
      ];
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(home: PreparacaoScreen(store: store)),
      );
      await tester.pump();
      await tester.tap(find.text('Teminha de sábado'));
      await tester.pumpAndSettle();
      expect(find.text('Celebração'), findsOneWidget);
      expect(find.text('Monição ambiental'), findsOneWidget);
      expect(find.text('Canto de entrada'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
