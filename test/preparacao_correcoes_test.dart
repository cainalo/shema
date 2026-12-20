import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shema/cantos_caminho.dart';
import 'package:shema/models.dart';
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
    expect(find.text('Nova preparação'), findsWidgets);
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
    await tester.tap(find.text('1ª leitura'));
    await tester.pumpAndSettle();
    expect(find.text('Minhas anotações'), findsOneWidget);
    expect(find.textContaining('Escrever a leitura'), findsNothing);
    expect(find.textContaining('sem responsável'), findsNothing);
    expect(find.textContaining('ninguém ainda'), findsNothing);
    expect(find.textContaining('Gravar'), findsNothing);
    expect(find.textContaining('ensaio'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  test('canto do catálogo tem caminho oficial, sem letra embutida', () {
    final canto = cantoDoCatalogo('Shemá Israel');
    expect(canto, isNotNull);
    expect(canto!.etapa, 'Catecumenato');
    expect(canto.cor, 'Azul');
    expect(
      urlOficialCanto(canto),
      'https://cn.org.br/portal/ressuscitou-catecumenato/',
    );
    expect(urlAppRessuscitou, contains('br.org.cn.ressuscitou'));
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
    expect(find.text('Escanear minha ficha'), findsOneWidget);
    expect(find.text('Letra oficial'), findsOneWidget);
    expect(find.text('App Ressuscitou'), findsOneWidget);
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
}
