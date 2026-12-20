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

  testWidgets('tocar no canto abre nome, etapa e caminho oficial', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final store = ShemaStore();
    await store.carregar();
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: CantosScreen(store: store)));
    await tester.pump();
    await tester.tap(find.text('Cantos do Caminho'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('A cabana dos pastores'));
    await tester.pumpAndSettle();
    expect(find.text('A cabana dos pastores'), findsOneWidget);
    expect(find.text('Branco · Pré-catecumenato'), findsOneWidget);
    expect(find.text('Letra oficial'), findsOneWidget);
    expect(find.text('App Ressuscitou'), findsOneWidget);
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
