import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shema/biblia.dart';
import 'package:shema/liturgia.dart';
import 'package:shema/liturgia_refs.dart';
import 'package:shema/santos_base.dart';
import 'package:shema/screens.dart';
import 'package:shema/store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('liturgia completa', () {
    test('21/12/2026 tem texto: Ct ou Sf resolve na Bíblia do app', () async {
      final l = liturgiaDoDia(DateTime(2026, 12, 21));
      expect(l.referenciasCompletas, isTrue);
      expect(l.leituras.first.referencia, contains('Ct 2,8-14'));
      final biblia = await Biblia.carregar();
      for (final leitura in l.leituras) {
        expect(
          biblia.resolver(leitura.referencia),
          isNotEmpty,
          reason: '${leitura.rotulo} ${leitura.referencia}',
        );
      }
    });

    test('todo dia de 2026 a 2028 tem referências completas', () {
      var dia = DateTime(2026, 1, 1);
      final fim = DateTime(2029, 1, 1);
      final semRefs = <String>[];
      while (dia.isBefore(fim)) {
        final l = liturgiaDoDia(dia);
        if (!l.referenciasCompletas || l.leituras.length < 3) {
          semRefs.add('${dia.toIso8601String()} ${l.titulo}');
        }
        dia = dia.add(const Duration(days: 1));
      }
      expect(semRefs, isEmpty, reason: semRefs.take(20).join('\n'));
    });

    test('toda referência das tabelas resolve com texto', () async {
      final biblia = await Biblia.carregar();
      final vazias = <String>[];
      for (final entrada in refsLiturgia.entries) {
        for (final campo in entrada.value.split('|')) {
          if (campo.trim().isEmpty) continue;
          // Ramos traz entrada e Paixão no mesmo campo.
          final refs = campo.contains('Paixão:')
              ? campo
                    .split('; Paixão:')
                    .map((p) => p.replaceFirst('Entrada: ', '').trim())
                    .toList()
              : [campo];
          for (final ref in refs) {
            if (biblia.resolver(ref).isEmpty) {
              vazias.add('${entrada.key} -> $ref');
            }
          }
        }
      }
      expect(vazias, isEmpty, reason: vazias.take(30).join('\n'));
    });

    test('anos A, B e C e ciclo semanal I/II mudam as leituras', () {
      // Domingos do Tempo Comum em anos seguidos.
      final a = liturgiaDoDia(DateTime(2026, 6, 14));
      final b = liturgiaDoDia(DateTime(2027, 6, 13));
      final c = liturgiaDoDia(DateTime(2028, 6, 11));
      expect(
        {a.cicloDominical, b.cicloDominical, c.cicloDominical},
        {'A', 'B', 'C'},
      );
      expect(
        a.leituras.last.referencia == b.leituras.last.referencia &&
            b.leituras.last.referencia == c.leituras.last.referencia,
        isFalse,
      );
      // Féria do Tempo Comum: primeira leitura muda entre I e II.
      final i = liturgiaDoDia(DateTime(2026, 6, 15));
      final ii = liturgiaDoDia(DateTime(2027, 6, 14));
      expect(i.cicloSemanal, isNot(ii.cicloSemanal));
    });

    test('santo do dia com história na base ampliada', () {
      final hoje = liturgiaDoDia(DateTime(2026, 12, 21));
      expect(hoje.santo, contains('Pedro Canísio'));
      expect(santoInfoPorData(DateTime(2026, 12, 21))?.fatos.length, 3);
      expect(santosBase.length, greaterThanOrEqualTo(100));
      // Aparecida com nome canônico e leituras próprias.
      final aparecida = liturgiaDoDia(DateTime(2026, 10, 12));
      expect(aparecida.titulo, contains('Conceição Aparecida'));
      expect(
        aparecida.leituras.map((e) => e.referencia),
        contains('Jo 2,1-11'),
      );
    });

    testWidgets('abre direto na liturgia completa, sem botões extras', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      final store = ShemaStore();
      await store.carregar();
      await tester.pumpWidget(
        MaterialApp(
          home: LiturgiaScreen(store: store, data: DateTime(2026, 12, 21)),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      // Sem página intermediária nem botões removidos.
      expect(find.text('Entrar na liturgia'), findsNothing);
      expect(find.text('CNBB'), findsNothing);
      expect(find.text('Intenção'), findsNothing);
      expect(find.text('Bíblia'), findsNothing);
      // Leituras já na página, com referência e santo do dia.
      expect(find.text('Primeira leitura'), findsOneWidget);
      expect(find.textContaining('Ct 2,8-14'), findsOneWidget);
      expect(find.textContaining('Santo do dia'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Evangelho'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump();
      expect(find.textContaining('Lc 1,39-45'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
    testWidgets('setas e Hoje acima da barra inferior, nas extremidades', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      final store = ShemaStore();
      await store.carregar();
      await tester.pumpWidget(MaterialApp(home: LiturgiaScreen(store: store)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      final esquerda = tester.getRect(find.byIcon(Icons.chevron_left).last);
      final direita = tester.getRect(find.byIcon(Icons.chevron_right).last);
      final hoje = tester.getRect(find.text('Hoje'));
      // Logo acima da barra inferior (que ocupa até ~80px da base),
      // esquerda/direita nas extremidades e Hoje centralizado.
      expect(esquerda.bottom, lessThan(844 - 80));
      expect(esquerda.bottom, greaterThan(844 - 140));
      expect(esquerda.left, lessThan(40));
      expect(direita.right, greaterThan(350));
      expect(hoje.center.dx, closeTo(195, 2));
      expect(hoje.center.dy, closeTo(esquerda.center.dy, 2));
      // O degradê passa por baixo das setas e da data: na pilha
      // ele vem antes dos botões da base, nunca tampando.
      final degrade = find.byKey(const ValueKey('degrade-base-rolagem'));
      expect(degrade, findsOneWidget);
      final pilha = tester.widget<Stack>(
        find.ancestor(of: degrade, matching: find.byType(Stack)).first,
      );
      final indiceDegrade = pilha.children.indexWhere(
        (filho) => filho.key == const ValueKey('degrade-base-rolagem'),
      );
      expect(indiceDegrade, greaterThanOrEqualTo(0));
      expect(indiceDegrade, lessThan(pilha.children.length - 1));
      expect(tester.takeException(), isNull);
    });
  });

  test('todo domingo tem primeira, salmo, segunda e Evangelho', () {
    var dia = DateTime(2026, 1, 4);
    final faltas = <String>[];
    while (dia.year <= 2031) {
      final l = liturgiaDoDia(dia);
      final rotulos = l.leituras.map((e) => e.rotulo).toList();
      for (final r in [
        'Primeira leitura',
        'Salmo responsorial',
        'Segunda leitura',
        'Evangelho',
      ]) {
        final tem =
            rotulos.contains(r) ||
            (r == 'Evangelho' && rotulos.any((x) => x.startsWith('Evangelho')));
        if (!tem) {
          faltas.add('$dia ${l.titulo} sem $r: $rotulos');
        }
      }
      dia = dia.add(const Duration(days: 7));
    }
    expect(faltas, isEmpty, reason: faltas.take(20).join('\n'));
  });

  test('27/12/2026 é Sagrada Família com segunda leitura', () {
    final l = liturgiaDoDia(DateTime(2026, 12, 27));
    expect(l.titulo, 'Sagrada Família de Jesus, Maria e José');
    expect(
      l.leituras.map((e) => '${e.rotulo}: ${e.referencia}'),
      contains('Segunda leitura: Cl 3,12-21 ou 3,12-17 ou Hb 11,8.11-12.17-19'),
    );
  });
}
