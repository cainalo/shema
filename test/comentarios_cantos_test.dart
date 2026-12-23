// Comentários por versículo e ligação canto ↔ passagem (2.12.0):
// estrutura íntegra, faixas dentro da Bíblia real do app, nomes de
// canto exatos do catálogo e a folha do versículo abrindo comentário
// e canto sem quebrar as marcações.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shema/biblia.dart';
import 'package:shema/cantos_biblia.dart';
import 'package:shema/cantos_caminho.dart';
import 'package:shema/comentarios_biblia.dart';
import 'package:shema/icones_versiculo.dart';
import 'package:shema/screens.dart';
import 'package:shema/theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('comentários da Bíblia', () {
    test('terceira leva cobre os 73 livros', () {
      expect(livrosComComentario.length, 73);
      expect(
        livrosComComentario,
        containsAll([
          'GEN',
          'DEU',
          'PSA',
          'ISA',
          'EZK',
          'MAL',
          'MAT',
          'ACT',
          'ROM',
          'HEB',
          'REV',
        ]),
      );
      expect(comentariosBiblia.length, greaterThanOrEqualTo(1514));
      expect(versiculosComComentario, greaterThanOrEqualTo(8502));
      for (final livro in ['MAT', 'MRK', 'LUK', 'JHN']) {
        expect(
          comentariosBiblia.where((c) => c.livro == livro).length,
          greaterThanOrEqualTo(25),
          reason: livro,
        );
      }
    });

    test('todo comentário é redação própria atribuída, com título', () {
      for (final comentario in comentariosBiblia) {
        expect(comentario.autor, 'Comentário do Dabar');
        expect(comentario.fonte, contains('Redação do Dabar'));
        expect(comentario.titulo.trim(), isNotEmpty);
        expect(comentario.texto.trim().split(' ').length, greaterThan(35));
        expect(comentario.inicio, lessThanOrEqualTo(comentario.fim));
      }
    });

    test('faixas existem na Bíblia embutida', () async {
      final biblia = await Biblia.carregar();
      for (final comentario in comentariosBiblia) {
        final livro = biblia.porCodigo(comentario.livro);
        expect(livro, isNotNull, reason: comentario.referencia);
        expect(
          comentario.capitulo,
          inInclusiveRange(1, livro!.capitulos.length),
          reason: comentario.referencia,
        );
        final versiculos = livro.capitulos[comentario.capitulo - 1];
        expect(
          comentario.fim,
          lessThanOrEqualTo(versiculos.length),
          reason: comentario.referencia,
        );
        expect(
          biblia.versiculo(
            comentario.livro,
            comentario.capitulo,
            comentario.inicio,
          ),
          isNotNull,
          reason: comentario.referencia,
        );
      }
    });

    test('consulta por versículo acha a passagem certa', () {
      // Bem-aventuranças e Magnificat têm comentário; um versículo
      // fora das faixas, não.
      expect(versiculoTemComentario('MAT', 5, 3), isTrue);
      expect(comentariosDoVersiculo('LUK', 1, 46).single.titulo, isNotEmpty);
      expect(versiculoTemComentario('MAT', 1, 1), isFalse);
      expect(versiculoTemComentario('GEN', 1, 1), isTrue);
      expect(versiculoTemComentario('ACT', 2, 42), isTrue);
      expect(versiculoTemComentario('PSA', 23, 1), isTrue);
      expect(versiculoTemComentario('REV', 21, 1), isTrue);
      expect(versiculoTemComentario('ISA', 1, 1), isFalse);
      expect(comentariosDoVersiculo('JHN', 8, 12).single.referencia, 'Jo 8,12');
    });
  });

  group('cantos ligados às passagens', () {
    test('só nomes exatos do catálogo, sem inventar canto', () {
      final nomes = catalogoCantosCaminho.map((canto) => canto.nome).toSet();
      for (final passagem in passagensDosCantos) {
        expect(nomes, contains(passagem.canto), reason: passagem.canto);
      }
      expect(cantosComPassagem, greaterThanOrEqualTo(100));
      expect(cantosComPassagem, lessThan(nomes.length));
    });

    test('faixas existem na Bíblia embutida', () async {
      final biblia = await Biblia.carregar();
      for (final passagem in passagensDosCantos) {
        final livro = biblia.porCodigo(passagem.livro);
        expect(livro, isNotNull, reason: passagem.referencia);
        expect(
          passagem.capitulo,
          inInclusiveRange(1, livro!.capitulos.length),
          reason: '${passagem.canto} ${passagem.referencia}',
        );
        final versiculos = livro.capitulos[passagem.capitulo - 1];
        expect(passagem.inicio, greaterThanOrEqualTo(1));
        expect(
          passagem.fim,
          lessThanOrEqualTo(versiculos.length),
          reason: '${passagem.canto} ${passagem.referencia}',
        );
      }
    });

    test('consulta nos dois sentidos', () {
      // Sl 23 é "O Senhor é meu pastor".
      expect(
        cantosDaPassagem('PSA', 23, 1).map((p) => p.canto),
        contains('O Senhor é meu pastor'),
      );
      expect(passagensDoCanto('Magnificat').single.referencia, 'Lc 1,46-55');
      expect(passagensDoCanto('Shemá Israel').single.referencia, 'Dt 6,4-9');
      // Ave Maria tem duas passagens; canto sem citação segura, nenhuma.
      expect(passagensDoCanto('Ave Maria I').length, 2);
      expect(passagensDoCanto('Ressuscitou'), isEmpty);
      expect(versiculoTemCanto('LUK', 1, 46), isTrue);
      expect(versiculoTemCanto('GEN', 1, 1), isFalse);
    });
  });

  testWidgets('leitura mostra os dois ícones e a folha abre os dois', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final biblia = await tester.runAsync(Biblia.carregar);
    final mateus = biblia!.porCodigo('MAT')!;
    await tester.pumpWidget(
      MaterialApp(
        theme: shemaTheme(),
        home: LeituraBibliaScreen(
          titulo: 'Mateus 5',
          versiculos: mateus.versiculosDoCapitulo(5),
          livro: mateus,
          capitulo: 5,
          versiculoInicial: 13,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));

    // Mt 5,13 tem comentário e canto (Vós sois a luz do mundo).
    expect(find.byType(IconeComentarioVersiculo), findsWidgets);
    expect(find.byType(IconeCantoVersiculo), findsWidgets);

    await tester.ensureVisible(find.byType(IconeComentarioVersiculo).at(12));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byType(IconeComentarioVersiculo).at(12));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Comentário do Dabar'), findsOneWidget);
    expect(find.text('Vós sois a luz do mundo'), findsWidgets);
    // Marcações continuam na mesma folha.
    await tester.scrollUntilVisible(
      find.text('Sublinhar'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Sublinhar'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
