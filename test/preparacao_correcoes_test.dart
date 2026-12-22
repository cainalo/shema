import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shema/cantos_caminho.dart';
import 'package:shema/models.dart';
import 'package:shema/roteiro_arte.dart';
import 'package:shema/screens.dart';
import 'package:shema/store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('lista começa vazia, sem preparação semeada', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = ShemaStore();
    await store.carregar();
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: PreparacaoScreen(store: store)));
    await tester.pump();
    expect(store.preparacoes, isEmpty);
    expect(find.textContaining('Nenhuma preparação ainda'), findsOneWidget);
    expect(find.text('Teminha de sábado'), findsNothing);
    // Só um jeito de criar: o + redondo no canto direito,
    // 64x64 na mesma altura do escanear dos Cantos.
    expect(find.text('Nova preparação'), findsNothing);
    expect(find.bySemanticsLabel('Nova preparação'), findsOneWidget);
    final botao = tester.getRect(find.bySemanticsLabel('Nova preparação'));
    expect(botao.width, 64);
    expect(botao.height, 64);
    expect(botao.right, 390 - 18);
    expect(botao.bottom, 844 - 88);
    expect(tester.takeException(), isNull);
  });

  test('preparação semeada intocada sai na carga; a dele fica', () async {
    final semeada = Preparacao.teminha(
      id: 'seed',
      nome: 'Teminha de sábado',
      membros: ['Cainã'],
    );
    final dele = Preparacao.teminha(
      id: 'dele',
      nome: 'Teminha — O Bom Pastor',
      tema: 'O Bom Pastor',
    );
    expect(ehPreparacaoSemeada(semeada), isTrue);
    expect(ehPreparacaoSemeada(dele), isFalse);
    SharedPreferences.setMockInitialValues({
      'shema_preparacoes_v1': jsonEncode([
        semeada.toJson(comMidia: false),
        dele.toJson(comMidia: false),
      ]),
    });
    final store = ShemaStore();
    await store.carregar();
    expect(store.preparacoes.map((p) => p.id), ['dele']);
  });

  testWidgets('parte sem marcação e sem gravador; anotações na leitura', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final store = ShemaStore();
    await store.carregar();
    store.preparacoes = [
      Preparacao.teminha(id: 't', nome: 'Teminha — X', tema: 'X'),
    ];
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: PreparacaoScreen(store: store)));
    await tester.pump();
    await tester.tap(find.text('Teminha — X'));
    await tester.pumpAndSettle();
    expect(find.textContaining('sem responsável'), findsNothing);
    // Bloquinho da leitura: monição, leitura e canto de resposta
    // juntos; funções sozinhas ficam sozinhas.
    expect(find.text('Monição ambiental'), findsOneWidget);
    expect(find.text('Canto de entrada'), findsOneWidget);
    expect(find.text('Monição da 1ª leitura'), findsNothing);
    expect(find.text('Canto de resposta da 1ª leitura'), findsNothing);
    await tester.tap(find.text('1ª leitura'));
    await tester.pumpAndSettle();
    expect(find.text('Monição'), findsOneWidget);
    expect(find.text('Leitura'), findsOneWidget);
    expect(find.text('Canto de resposta'), findsOneWidget);
    await tester.tap(find.text('Leitura'));
    await tester.pumpAndSettle();
    expect(find.text('Minhas anotações'), findsOneWidget);
    expect(find.textContaining('Escrever a leitura'), findsNothing);
    expect(find.textContaining('sem responsável'), findsNothing);
    expect(find.textContaining('ninguém ainda'), findsNothing);
    expect(find.textContaining('Gravar'), findsNothing);
    expect(find.textContaining('ensaio'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  test('eucaristia tem todas as funções com referências do domingo', () {
    final partes = partesEucaristia(
      primeira: 'Is 11,1-10',
      salmo: 'Sl 72',
      segunda: 'Rm 15,4-9',
      evangelho: 'Mt 3,1-12',
    );
    expect(partes.map((p) => p.nome), [
      'Monição ambiental',
      'Canto de entrada',
      'Monição da 1ª leitura',
      '1ª leitura',
      'Salmo responsorial',
      'Monição da 2ª leitura',
      '2ª leitura',
      'Monição do Evangelho',
      'Evangelho',
      'Preces',
      'Canto do pão',
      'Canto da paz',
      'Canto do vinho',
      'Canto final',
    ]);
    expect(partes[3].referencia, 'Is 11,1-10');
    expect(partes[4].referencia, 'Sl 72');
    expect(partes[8].referencia, 'Mt 3,1-12');
  });

  testWidgets('Preparar Eucaristia traz a liturgia do domingo seguinte', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final store = ShemaStore();
    await store.carregar();
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: PreparacaoScreen(store: store)));
    await tester.pump();
    expect(find.text('Preparar Eucaristia'), findsNothing);
    await tester.tap(find.bySemanticsLabel('Nova preparação'));
    await tester.pumpAndSettle();
    expect(find.text('Teminha'), findsOneWidget);
    expect(find.text('Temão'), findsOneWidget);
    await tester.tap(find.text('Eucaristia'));
    await tester.pumpAndSettle();
    expect(store.preparacoes.single.tipo, 'eucaristia');
    // Celebração no sábado à noite, liturgia do domingo.
    final sabado = store.preparacoes.single.celebracoes.single.dataHora!;
    expect(sabado.weekday, DateTime.saturday);
    expect(sabado.hour, 19);
    expect(store.preparacoes.single.nome, contains('sábado'));
    expect(find.text('Monição ambiental'), findsOneWidget);
    expect(find.text('1ª leitura'), findsOneWidget);
    expect(find.text('Salmo responsorial'), findsOneWidget);
    final primeira = store.preparacoes.single.partes.firstWhere(
      (p) => p.nome == '1ª leitura',
    );
    expect(primeira.referencia, isNotEmpty);
    final segunda = store.preparacoes.single.partes.firstWhere(
      (p) => p.nome == '2ª leitura',
    );
    expect(segunda.referencia, isNotEmpty);
    // Sem alternativas facultativas despejadas na preparação.
    for (final parte in store.preparacoes.single.partes) {
      expect(parte.referencia, isNot(contains(' ou ')), reason: parte.nome);
    }
    // Arte do roteiro: salmo com a citação, como as leituras.
    final prep = store.preparacoes.single;
    final roteiro = roteiroDaCelebracao(prep, prep.celebracoes.single);
    final linhaSalmo =
        roteiro.linhas.firstWhere((l) => l.titulo == 'Salmo responsorial');
    final salmo = prep.partes.firstWhere((p) => p.nome == 'Salmo responsorial');
    expect(linhaSalmo.detalhe, contains(salmo.referencia));
    expect(roteiro.tituloArte,
        'Celebração ${sabado.day.toString().padLeft(2, '0')}/${sabado.month.toString().padLeft(2, '0')}');
    expect(tester.takeException(), isNull);
  });

  test('canto do catálogo mantém nome, etapa e cor exatos', () {
    final canto = cantoDoCatalogo('Shemá Israel');
    expect(canto, isNotNull);
    expect(canto!.etapa, 'Catecumenato');
    expect(canto.cor, 'Azul');
  });

  testWidgets('Cantos mostra o catálogo; gravar fica dentro do canto', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final store = ShemaStore();
    await store.carregar();
    store.cantos = [
      Canto(
        id: 'g1',
        titulo: 'A cabana dos pastores',
        autor: 'Cainã',
        estiloAutor: '',
      ),
      Canto(id: 'g2', titulo: 'Outro canto', autor: 'Maria', estiloAutor: ''),
    ];
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: CantosScreen(store: store)));
    await tester.pump();
    // Página principal é o catálogo, sem botão de gravar.
    expect(find.text('Cantos'), findsOneWidget);
    expect(find.text('A cabana dos pastores'), findsOneWidget);
    expect(find.text('Gravar'), findsNothing);
    expect(find.text('Gravar minha versão'), findsNothing);
    expect(find.text('Cantos do Caminho'), findsNothing);
    await tester.tap(find.text('A cabana dos pastores'));
    await tester.pumpAndSettle();
    expect(find.text('A cabana dos pastores'), findsOneWidget);
    expect(find.text('Branco · Pré-catecumenato'), findsOneWidget);
    expect(find.text('Gravar'), findsOneWidget);
    expect(find.text('Escanear minha ficha'), findsNothing);
    expect(find.text('Minha ficha'), findsNothing);
    expect(find.byIcon(Icons.settings), findsOneWidget);
    expect(find.text('Letra oficial'), findsNothing);
    expect(find.text('App Ressuscitou'), findsNothing);
    // Só a gravação deste canto aparece, para ouvir.
    expect(find.text('Cainã'), findsOneWidget);
    expect(find.text('Maria'), findsNothing);
    // Gravar abre com o nome exato fixo, sem campo de título.
    await tester.tap(find.text('Gravar'));
    await tester.pumpAndSettle();
    expect(find.text('Gravar canto'), findsOneWidget);
    expect(find.text('A cabana dos pastores'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('escolher canto na Preparação devolve o nome exato', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final store = ShemaStore();
    await store.carregar();
    final preparacao = Preparacao.teminha(
      id: 't',
      nome: 'Teminha — X',
      tema: 'X',
    );
    store.preparacoes = [preparacao];
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: PreparacaoScreen(store: store)));
    await tester.pump();
    await tester.tap(find.text('Teminha — X'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Canto de entrada'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Escolher canto'));
    await tester.pumpAndSettle();
    // Só o catálogo: sem escrever canto novo e sem contagem no fim.
    expect(find.text('Escrever outro canto'), findsNothing);
    expect(find.text('242 cantos'), findsNothing);
    await tester.tap(find.text('A cabana dos pastores'));
    await tester.pumpAndSettle();
    expect(find.text('Escolher este canto'), findsOneWidget);
    await tester.tap(find.text('Escolher este canto'));
    await tester.pumpAndSettle();
    expect(
      preparacao.celebracoes.first.partes[1].canto,
      'A cabana dos pastores',
    );
    expect(find.text('A cabana dos pastores'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('excluir preparação pede confirmação e apaga só aquela', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final store = ShemaStore();
    await store.carregar();
    store.preparacoes = [
      Preparacao.teminha(id: 'a', nome: 'Teminha — Vida', tema: 'Vida'),
      Preparacao.temao(id: 'b', nome: 'Temão — Pão', tema: 'Pão'),
    ];
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: PreparacaoScreen(store: store)));
    await tester.pump();
    expect(find.byTooltip('Excluir preparação'), findsNWidgets(2));

    // Voltar não apaga nada.
    await tester.tap(find.byTooltip('Excluir preparação').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('Excluir esta preparação?'), findsOneWidget);
    await tester.tap(find.text('Voltar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(store.preparacoes.map((p) => p.id), ['a', 'b']);

    // Excluir apaga só aquela; a outra fica.
    await tester.tap(find.byTooltip('Excluir preparação').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.tap(find.text('Excluir'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(store.preparacoes.map((p) => p.id), ['b']);
    expect(find.text('Teminha — Vida'), findsNothing);
    expect(find.text('Temão — Pão'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Evangelho sem escolher quem faz', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = ShemaStore();
    await store.carregar();
    store.preparacoes = [
      Preparacao.teminha(id: 't', nome: 'Teminha — X', tema: 'X'),
    ];
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: PreparacaoScreen(store: store)));
    await tester.pump();
    await tester.tap(find.text('Teminha — X'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Evangelho'), 200);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Evangelho').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.auto_stories));
    await tester.pumpAndSettle();
    expect(find.text('Escolher leitura'), findsOneWidget);
    expect(find.text('Quem faz'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tocar na referência abre a leitura completa', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = ShemaStore();
    await store.carregar();
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: PreparacaoScreen(store: store)));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Nova preparação'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eucaristia'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1ª leitura'));
    await tester.pumpAndSettle();
    final ref = store.preparacoes.single.partes
        .firstWhere((p) => p.nome == '1ª leitura')
        .referencia;
    expect(ref, isNotEmpty);
    await tester.tap(find.textContaining(ref.split(' ou ').first));
    await tester.pumpAndSettle();
    // Leitura completa da Bíblia do app aberta.
    expect(find.text(ref), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
