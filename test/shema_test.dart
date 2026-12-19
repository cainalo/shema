import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shema/avatar.dart';
import 'package:shema/liturgia.dart';
import 'package:shema/models.dart';
import 'package:shema/room.dart';
import 'package:shema/screens.dart';
import 'package:shema/store.dart';
import 'package:shema/update.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('avatar', () {
    test('codifica e decodifica sem perder nada', () {
      const estilo = EstiloAvatar(
        personagem: 'salmista',
        cor: 3,
        acessorio: 'violao',
        expressao: 'cantando',
        moldura: 'raios',
        pele: 4,
        cabelo: 2,
        roupa: 5,
      );
      final volta = EstiloAvatar.decodificar(estilo.codificar());
      expect(volta.codificar(), estilo.codificar());
    });

    test('texto inválido cai no padrão', () {
      expect(EstiloAvatar.decodificar(null).personagem, 'irmao');
      expect(EstiloAvatar.decodificar('lixo').cor, 0);
      expect(EstiloAvatar.decodificar('v1|c=99').cor, coresAvatar.length - 1);
    });
  });

  group('perfil e progressão', () {
    test('sequência de dias e moedas do dia', () {
      final perfil = Perfil();
      expect(perfil.registrarDia(DateTime(2026, 12, 19)), 15);
      expect(perfil.registrarDia(DateTime(2026, 12, 19)), 0);
      expect(perfil.sequenciaDias, 1);
      perfil.registrarDia(DateTime(2026, 12, 20));
      expect(perfil.sequenciaDias, 2);
      perfil.registrarDia(DateTime(2026, 12, 25));
      expect(perfil.sequenciaDias, 1);
    });

    test('título sobe com pontos e título da loja é preservado', () {
      final perfil = Perfil();
      perfil.ganhar(pontosGanhos: 500, area: 'festival');
      expect(perfil.titulo, 'Salmista em formação');
      expect(perfil.pontosPorArea['festival'], 500);
      perfil.titulo = 'Voz que acorda a casa';
      perfil.ganhar(pontosGanhos: 10);
      expect(perfil.titulo, 'Voz que acorda a casa');
    });

    test('loja: compra, equipa e não compra sem moedas', () async {
      SharedPreferences.setMockInitialValues({});
      final store = ShemaStore();
      await store.carregar();
      store.perfil.moedas = 200;
      final coroa = catalogoLoja.firstWhere((i) => i.id == 'acc-coroa');
      expect(store.comprar(coroa), isTrue);
      expect(store.perfil.estilo.acessorio, 'coroa');
      expect(store.perfil.moedas, 80);
      expect(store.comprar(coroa), isFalse);
      final medalha = catalogoLoja.firstWhere((i) => i.id == 'med-festival');
      expect(store.comprar(medalha), isFalse);
    });

    test('ranking mistura você e bots marcados', () async {
      SharedPreferences.setMockInitialValues({});
      final store = ShemaStore();
      await store.carregar();
      store.perfil.pontos = 2000;
      final ranking = store.ranking();
      expect(ranking.first.bot, isFalse);
      expect(ranking.where((r) => r.bot).length, botsSolo.length);
      final porArea = store.ranking(area: 'festival');
      expect(porArea.length, ranking.length);
    });
  });

  group('motor da sala', () {
    SalaEngine salaComTurma() {
      final engine = SalaEngine(nomeSala: 'Encontro', codigo: 'ABC123');
      engine.entrar('anfitriao', 'Cainã', '');
      engine.entrar('marta', 'Marta', '');
      engine.entrar('pedro', 'Pedro', '');
      return engine;
    }

    test('roteiro: fila pelos mais votados', () {
      final fila = SalaEngine.filaPorVotos({
        'a': ['festival', 'mural'],
        'b': ['festival', 'desafio'],
        'c': ['mural'],
      });
      expect(fila.first, anyOf('festival', 'mural'));
      expect(fila, containsAll(['festival', 'mural', 'desafio']));
      expect(fila.length, 3);
    });

    test('festival completo: anonimato, voto e pontos', () {
      final engine = salaComTurma();
      expect(
        engine.aplicar('anfitriao', {
          'tipo': 'iniciar_atividade',
          'area': 'festival',
          'tema': 'Canto de acolhida',
        }),
        isNull,
      );
      for (final id in ['anfitriao', 'marta', 'pedro']) {
        expect(
          engine.aplicar(id, {
            'tipo': 'enviar_entrada',
            'titulo': 'Tema',
            'base64': 'QUJD',
          }),
          isNull,
        );
      }
      // Enviar é enviar.
      expect(
        engine.aplicar('marta', {'tipo': 'enviar_entrada', 'base64': 'QUJD'}),
        isNotNull,
      );
      // Autor anônimo antes do resultado.
      final visao = engine.visaoPara('marta');
      final entradasVisao = visao['entradas'] as List;
      expect((entradasVisao.first as Map).containsKey('autorNome'), isFalse);

      expect(engine.aplicar('anfitriao', {'tipo': 'abrir_votacao'}), isNull);
      final entradaMarta = engine.entradas
          .firstWhere((e) => e.autorId == 'marta')
          .id;
      // Ninguém vota em si.
      expect(
        engine.aplicar('marta', {
          'tipo': 'votar_competicao',
          'entradaId': entradaMarta,
        }),
        isNotNull,
      );
      engine.aplicar('anfitriao', {
        'tipo': 'votar_competicao',
        'entradaId': entradaMarta,
      });
      engine.aplicar('pedro', {
        'tipo': 'votar_competicao',
        'entradaId': entradaMarta,
      });
      engine.aplicar('marta', {
        'tipo': 'votar_competicao',
        'entradaId': engine.entradas.firstWhere((e) => e.autorId == 'pedro').id,
      });
      expect(engine.aplicar('anfitriao', {'tipo': 'fechar_votacao'}), isNull);
      // Marta: 2 votos * 30 + 20 participação + 50 bônus = 130.
      expect(engine.jogadores['marta']!.pontosEncontro, 130);
      // Autor revelado no resultado.
      final visaoFinal = engine.visaoPara('marta');
      expect(
        ((visaoFinal['entradas'] as List).first as Map).containsKey(
          'autorNome',
        ),
        isTrue,
      );
    });

    test('recolhimento trava competição e mural, libera preparação', () {
      final engine = salaComTurma();
      engine.aplicar('anfitriao', {'tipo': 'recolhimento', 'valor': true});
      expect(
        engine.aplicar('anfitriao', {
          'tipo': 'iniciar_atividade',
          'area': 'festival',
        }),
        isNotNull,
      );
      expect(
        engine.aplicar('anfitriao', {
          'tipo': 'iniciar_atividade',
          'area': 'preparacao',
        }),
        isNull,
      );
      // Convidado não muda o recolhimento.
      expect(
        engine.aplicar('marta', {'tipo': 'recolhimento', 'valor': false}),
        isNotNull,
      );
    });

    test('preparação: assumir, ensaio e pronto pontua', () {
      final engine = salaComTurma();
      engine.aplicar('marta', {'tipo': 'preparacao_assumir', 'parte': 'Salmo'});
      final parte = engine.preparacao.partes.firstWhere(
        (p) => p.nome == 'Salmo',
      );
      expect(parte.responsavel, 'Marta');
      expect(parte.estado, 'ensaiando');
      engine.aplicar('marta', {
        'tipo': 'preparacao_estado',
        'parte': 'Salmo',
        'estado': 'pronto',
      });
      expect(parte.estado, 'pronto');
      expect(engine.jogadores['marta']!.pontosEncontro, 5);
    });

    test('reconexão mantém lugar e votos', () {
      final engine = salaComTurma();
      engine.aplicar('anfitriao', {'tipo': 'abrir_roteiro'});
      engine.aplicar('marta', {
        'tipo': 'votar_roteiro',
        'areas': ['festival'],
      });
      engine.desconectar('marta');
      expect(engine.jogadores['marta']!.conectado, isFalse);
      engine.entrar('marta', 'Marta', '');
      expect(engine.jogadores['marta']!.conectado, isTrue);
      expect(engine.votosRoteiro['marta'], ['festival']);
      expect(engine.jogadores.length, 3);
    });

    test('mural da sala: partilhar, reagir e remover', () {
      final engine = salaComTurma();
      final partilha = Partilha(
        id: 'p1',
        tipo: 'foto',
        autor: 'Marta',
        estiloAutor: '',
        base64: 'QUJD',
        consentimento: true,
      );
      engine.aplicar('marta', {
        'tipo': 'partilhar_mural',
        'partilha': partilha.toJson(),
      });
      expect(engine.mural.length, 1);
      engine.aplicar('pedro', {'tipo': 'reagir_mural', 'id': 'p1'});
      expect(engine.mural.first.reacoes, contains('pedro'));
      // Pedro não remove partilha da Marta; anfitrião remove.
      expect(
        engine.aplicar('pedro', {'tipo': 'remover_mural', 'id': 'p1'}),
        isNotNull,
      );
      expect(
        engine.aplicar('anfitriao', {'tipo': 'remover_mural', 'id': 'p1'}),
        isNull,
      );
      expect(engine.mural, isEmpty);
    });

    test('visão do convidado reconstrói o motor', () {
      final engine = salaComTurma();
      engine.aplicar('anfitriao', {'tipo': 'abrir_roteiro'});
      final copia = SalaEngine.deVisao(engine.visaoPara('marta'));
      expect(copia.fase, 'roteiro');
      expect(copia.anfitriaoId, 'anfitriao');
      expect(copia.jogadores.length, 3);
    });

    test('QR de entrada vai e volta', () {
      final lido = SalaSessao.lerQrEntrada(
        'shema://entrar?endereco=192.168.0.10:8741&codigo=ABC123',
      );
      expect(lido?.endereco, '192.168.0.10:8741');
      expect(lido?.codigo, 'ABC123');
      expect(SalaSessao.lerQrEntrada('qualquer coisa'), isNull);
    });
  });

  group('liturgia diária', () {
    test('19/12/2026: Advento, Raiz de Jessé e referências verificadas', () {
      final l = liturgiaDoDia(DateTime(2026, 12, 19));
      expect(l.titulo, 'Sábado da 3ª Semana do Advento');
      expect(l.tempo, 'Advento');
      expect(l.cor, 'Roxo');
      expect(l.cicloDominical, 'B');
      expect(l.cicloSemanal, 'I');
      expect(l.santo, 'Beato Urbano V');
      expect(l.antifonaEspecial, contains('Raiz de Jessé'));
      expect(l.referenciasCompletas, isTrue);
      expect(l.leituras.map((e) => e.referencia), contains('Jz 13,2-7.24-25a'));
      expect(l.leituras.map((e) => e.referencia), contains('Lc 1,5-25'));
      expect(l.salmo, contains('Sl 70(71)'));
      expect(l.refraoSalmo, contains('Minha boca se encha de louvor'));
    });

    test('calendário calculado: tempos, ciclos e Brasil', () {
      expect(
        liturgiaDoDia(DateTime(2026, 11, 29)).titulo,
        '1º Domingo do Advento',
      );
      expect(
        liturgiaDoDia(DateTime(2026, 12, 13)).cor,
        'Roxo (rosa permitido)',
      );
      expect(liturgiaDoDia(DateTime(2026, 12, 25)).titulo, 'Natal do Senhor');
      expect(liturgiaDoDia(DateTime(2027, 1, 3)).titulo, 'Epifania do Senhor');
      expect(
        liturgiaDoDia(DateTime(2026, 2, 18)).titulo,
        'Quarta-feira de Cinzas',
      );
      expect(
        liturgiaDoDia(DateTime(2026, 4, 5)).titulo,
        'Domingo da Páscoa da Ressurreição',
      );
      expect(
        liturgiaDoDia(DateTime(2026, 5, 24)).titulo,
        'Domingo de Pentecostes',
      );
      expect(
        liturgiaDoDia(DateTime(2026, 6, 4)).titulo,
        contains('Corpus Christi'),
      );
      expect(
        liturgiaDoDia(DateTime(2026, 10, 12)).titulo,
        contains('Aparecida'),
      );
      expect(
        liturgiaDoDia(DateTime(2026, 11, 22)).titulo,
        contains('Rei do Universo'),
      );
    });

    test('fora da base verificada não inventa referência', () {
      final l = liturgiaDoDia(DateTime(2026, 6, 1));
      expect(l.referenciasCompletas, isFalse);
      expect(l.leituras.first.referencia, contains('CNBB'));
      expect(l.reflexao, isNotEmpty);
      expect(l.proposito, isNotEmpty);
    });

    testWidgets('navega dias, páginas e prepara a celebração', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      final store = ShemaStore();
      await store.carregar();
      store.perfil.nome = 'Cainã';
      await tester.pumpWidget(
        MaterialApp(
          home: LiturgiaScreen(store: store, data: DateTime(2026, 12, 19)),
        ),
      );
      await tester.pump();
      expect(find.text('Sábado da 3ª Semana do Advento'), findsOneWidget);
      expect(find.textContaining('Raiz de Jessé'), findsWidgets);
      await tester.tap(find.byTooltip('Dia seguinte'));
      await tester.pump();
      expect(find.text('4º Domingo do Advento'), findsOneWidget);
      await tester.tap(find.byTooltip('Dia anterior'));
      await tester.pump();
      await tester.tap(find.text('Próxima'));
      await tester.pump();
      expect(find.text('Leituras do dia'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (w) => w is RichText && w.text.toPlainText().contains('Lc 1,5-25'),
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Próxima'));
      await tester.pump();
      expect(find.text('Salmo e antífonas'), findsOneWidget);
      await tester.tap(find.text('Próxima'));
      await tester.pump();
      expect(find.text('Reflexão e propósito'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Preparar a celebração'));
      await tester.pumpAndSettle();
      expect(store.preparacoes.first.nome, contains('Liturgia'));
      expect(
        store.preparacoes.first.partes
            .firstWhere((p) => p.nome == 'Leituras')
            .nota,
        contains('Lc 1,5-25'),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('atualização', () {
    test('compara versões com build', () {
      expect(compararVersoes('1.0.0+2', '1.0.0+1'), greaterThan(0));
      expect(compararVersoes('1.1.0+1', '1.0.9+99'), greaterThan(0));
      expect(compararVersoes('1.0.0+1', '1.0.0+1'), 0);
    });
  });

  group('telas', () {
    Future<ShemaStore> storePronta() async {
      SharedPreferences.setMockInitialValues({});
      final store = ShemaStore();
      await store.carregar();
      store.perfil.nome = 'Cainã';
      return store;
    }

    testWidgets('home mostra sala, áreas e rodapé', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final store = await storePronta();
      await tester.pumpWidget(MaterialApp(home: HomeScreen(store: store)));
      await tester.pump();
      expect(find.text('SHEMÁ'), findsOneWidget);
      expect(find.text('Criar sala'), findsOneWidget);
      expect(find.text('Entrar com QR'), findsOneWidget);
      expect(find.text('LITURGIA'), findsOneWidget);
      expect(find.text('MURAL'), findsOneWidget);
      expect(find.text('FESTIVAL'), findsOneWidget);
      expect(find.text('Ranking'), findsOneWidget);
      // Card é gráfico: nenhuma ilustração miniatura na home.
      expect(find.byType(Image), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('capa entra na área ao tocar', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final store = await storePronta();
      store.perfil.areasVisitadas = {'mural'};
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: FilledButton(
                  onPressed: () =>
                      abrirArea(context, store, areaPorId('mural')),
                  child: const Text('abrir'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
      expect(find.text('MURAL'), findsOneWidget);
      await tester.tap(find.text('Toque para entrar'));
      await tester.pumpAndSettle();
      expect(find.text('Partilhar foto ou vídeo'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('editor de personagem salva nome e estilo', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final store = await storePronta();
      await tester.pumpWidget(
        MaterialApp(home: EditorPersonagemScreen(store: store)),
      );
      await tester.pump();
      expect(find.text('Personagem'), findsWidgets);
      expect(find.text('Salvar personagem'), findsOneWidget);
      await tester.tap(find.text('Salvar personagem'));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    testWidgets('sala solo: lobby com bots e roteiro', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final store = await storePronta();
      final sessao = SalaSessao.soloSimulado(
        meuId: 'eu',
        meuNome: 'Cainã',
        meuEstilo: store.perfil.estilo.codificar(),
      );
      addTearDown(sessao.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: SalaScreen(store: store, sessao: sessao),
        ),
      );
      await tester.pump();
      expect(find.text('Quem já chegou'), findsOneWidget);
      expect(find.text('Marta'), findsOneWidget);
      await tester.tap(find.text('Votar no roteiro do encontro'));
      await tester.pump();
      expect(find.text('O que a turma quer fazer?'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
    test('ilustrações de tela inteira: áreas e tempos litúrgicos', () {
      for (final area in areas) {
        expect(
          area.imagem,
          area.id == 'liturgia'
              ? 'assets/capas/album.webp'
              : 'assets/capas/${area.id}.webp',
        );
      }
      expect(capaDoTempo(DateTime(2026, 12, 19)), 'assets/capas/advento.webp');
      expect(tempoLiturgico(DateTime(2026, 12, 19))?.nome, 'Advento');
      expect(tempoLiturgico(DateTime(2026, 12, 25))?.nome, 'Natal do Senhor');
      expect(capaDoTempo(DateTime(2026, 12, 25)), 'assets/capas/home.webp');
      expect(tempoLiturgico(DateTime(2027, 1, 6))?.nome, 'Epifania');
      // Páscoa de 2026: 5 de abril; Quaresma começa 18 de fevereiro.
      expect(tempoLiturgico(DateTime(2026, 2, 18))?.nome, 'Quaresma');
      expect(tempoLiturgico(DateTime(2026, 4, 5))?.nome, 'Tempo Pascal');
      expect(tempoLiturgico(DateTime(2026, 5, 24))?.nome, 'Tempo Pascal');
      expect(tempoLiturgico(DateTime(2026, 8, 15))?.nome, 'Assunção de Maria');
      expect(tempoLiturgico(DateTime(2026, 6, 1)), isNull);
      expect(capaDoTempo(DateTime(2026, 6, 1)), 'assets/capas/home.webp');
    });

    testWidgets('abertura em tela inteira entra ao tocar', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      var entrou = false;
      await tester.pumpWidget(
        MaterialApp(
          home: AberturaShema(
            agora: DateTime(2026, 12, 19),
            aoEntrar: () => entrou = true,
          ),
        ),
      );
      await tester.pump();
      expect(find.text('SHEMÁ'), findsOneWidget);
      expect(find.text('Advento'), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
      await tester.tap(find.text('Toque para entrar'));
      expect(entrou, isTrue);
      expect(tester.takeException(), isNull);
    });
  });
}
