import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shema/avatar.dart';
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
      expect(find.text('SHEMA'), findsOneWidget);
      expect(find.text('Criar sala'), findsOneWidget);
      expect(find.text('Entrar com QR'), findsOneWidget);
      expect(find.text('MURAL'), findsOneWidget);
      expect(find.text('FESTIVAL'), findsOneWidget);
      expect(find.text('Ranking'), findsOneWidget);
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
  });
}
