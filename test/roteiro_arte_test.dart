import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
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
      expect(r.texto, contains('Tema: A raiz de Jessé'));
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
      p.perguntas.setAll(0, ['Quem é Jesus para ti?', 'O que te impede?', 'E agora?']);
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

    test('QR carrega o roteiro e volta igual, sem servidor', () {
      final p = _teminha();
      final r = roteiroDaCelebracao(p, p.celebracoes.single);
      final dados = codificarRoteiroQr(r);
      expect(dados, isNotNull);
      final volta = decodificarRoteiroQr(dados!);
      expect(volta, isNotNull);
      expect(volta!.titulo, r.titulo);
      expect(volta.tema, r.tema);
      expect(volta.linhas.length, r.linhas.length);
      expect(volta.linhas[3].detalhe, r.linhas[3].detalhe);
      expect(decodificarRoteiroQr('https://example.com'), isNull);
    });
  });

  group('arte do roteiro', () {
    testWidgets('botões grandes: baixar, partilhar, mostrar QR', (
      tester,
    ) async {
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
      expect(find.text('Baixar arte'), findsOneWidget);
      expect(find.text('Partilhar'), findsOneWidget);
      expect(find.text('Mostrar QR'), findsOneWidget);
      expect(find.byType(ArteRoteiro), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Mostrar QR'));
      await tester.pumpAndSettle();
      expect(find.text('QR do roteiro'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
