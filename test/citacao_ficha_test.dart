// Citação da ficha → ligação canto ↔ leitura (2026-12-22):
// parser/validação, registro no aparelho ao guardar a ficha,
// pendência de revisão sem inventar ligação e a leva nova da
// lista fixa ("A cabana dos pastores" = Ct 1,2-8).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shema/cantos_biblia.dart';
import 'package:shema/citacao_ficha.dart';
import 'package:shema/ficha_canto.dart';

FichaDigital _digital(String? referencia) => FichaDigital(
  titulo: 'A CABANA DOS PASTORES',
  referencia: referencia,
  colunas: const [
    [
      BlocoDigital(
        indicacao: 'S.',
        linhas: [LinhaDigital(texto: 'Que me beijes com beijos de sua boca')],
      ),
    ],
  ],
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() => passagensDasFichas.clear());

  group('parser da citação impressa', () {
    test('formatos da ficha ligam validados', () {
      final cabana = analisarCitacaoFicha('A cabana dos pastores', 'Ct 1,2-8');
      expect(cabana.ok, isTrue);
      expect(cabana.passagens.single.referencia, 'Ct 1,2-8');
      expect(cabana.passagens.single.livro, 'SNG');
      expect(cabana.passagens.single.inicio, 2);
      expect(cabana.passagens.single.fim, 8);

      expect(
        analisarCitacaoFicha(
          'X',
          'Cântico dos Cânticos 1, 2-8',
        ).passagens.single.referencia,
        'Ct 1,2-8',
      );
      final salmo = analisarCitacaoFicha('X', 'Sl 23').passagens.single;
      expect(salmo.referencia, 'Sl 23');
      expect(salmo.fim, 6);
      // Padrão do livro: LXX (hebraico) — vale o hebraico.
      expect(
        analisarCitacaoFicha('X', 'Salmo 129 (130)').passagens.single.capitulo,
        130,
      );
      final ave = analisarCitacaoFicha('Ave Maria I', 'Lc 1,28 e 42');
      expect(ave.passagens.map((p) => p.referencia), ['Lc 1,28', 'Lc 1,42']);
      final duas = analisarCitacaoFicha('X', 'Is 61,1-3 / Lc 4,16-21');
      expect(duas.passagens.length, 2);
      expect(
        analisarCitacaoFicha('Abba, Pai', 'Referência: Rm 8,15').ok,
        isTrue,
      );
    });

    test('ausente/ilegível/ambígua vai para revisão, sem ligação', () {
      for (final referencia in [
        null,
        '',
        'Ct 1,2ss',
        'Xyz 1,1',
        'Sl 151',
        'Ct 1,2-99',
        'Ct 9,1',
        'alguma coisa',
      ]) {
        final resultado = analisarCitacaoFicha('X', referencia);
        expect(resultado.ok, isFalse, reason: '$referencia');
        expect(resultado.passagens, isEmpty, reason: '$referencia');
        expect(resultado.revisao, isNotNull, reason: '$referencia');
      }
    });
  });

  group('lista fixa, leva de 2026-12-22', () {
    test('A cabana dos pastores ligada nos dois sentidos', () {
      expect(
        passagensDoCanto('A cabana dos pastores').single.referencia,
        'Ct 1,2-8',
      );
      expect(
        cantosDaPassagem('SNG', 1, 8).map((p) => p.canto),
        contains('A cabana dos pastores'),
      );
      expect(versiculoTemCanto('SNG', 1, 2), isTrue);
      expect(cantosComPassagem, 126);
    });
  });

  group('registro no aparelho', () {
    test('guardar a ficha liga; apagar desfaz; revisão registra', () async {
      final base = await Directory.systemTemp.createTemp('citacao_ficha');
      addTearDown(() => base.delete(recursive: true));

      // Canto fora da lista fixa: a ligação nasce só da ficha.
      await guardarFicha(
        'Ressuscitou',
        null,
        'versos',
        base,
        _digital('1Cor 15,3-8'),
      );
      expect(passagensDoCanto('Ressuscitou').single.referencia, '1Cor 15,3-8');
      expect(versiculoTemCanto('1CO', 15, 4), isTrue);
      expect(await citacoesFichasEmRevisao(base), isEmpty);

      // Reabrir o app: o registro salvo religa sozinho.
      passagensDasFichas.clear();
      expect(passagensDoCanto('Ressuscitou'), isEmpty);
      await carregarCitacoesDasFichas(base, (_) async => '{"fichas":[]}');
      expect(passagensDoCanto('Ressuscitou').single.referencia, '1Cor 15,3-8');

      // Ficha sem citação: nenhuma ligação inventada, pendência
      // registrada para revisão.
      await guardarFicha('Ressuscitou', null, 'versos', base, _digital(null));
      expect(passagensDoCanto('Ressuscitou'), isEmpty);
      final revisao = await citacoesFichasEmRevisao(base);
      expect(revisao.keys, contains('Ressuscitou'));

      // Apagar a ficha limpa registro e ligação da ficha.
      await guardarFicha(
        'Ressuscitou',
        null,
        'versos',
        base,
        _digital('1Cor 15,3-8'),
      );
      expect(passagensDoCanto('Ressuscitou'), isNotEmpty);
      await apagarFicha('Ressuscitou', base);
      expect(passagensDoCanto('Ressuscitou'), isEmpty);
      expect(await citacoesFichasEmRevisao(base), isEmpty);
    });

    test('ficha antiga sem registro e embutida ligam na abertura', () async {
      final base = await Directory.systemTemp.createTemp('citacao_antiga');
      addTearDown(() => base.delete(recursive: true));
      final pasta = await pastaFichas(base);
      // Digital guardada antes desta função existir.
      await File('${pasta.path}/ressuscitou.json')
          .writeAsString(_digital('1Cor 15,3-8').toJsonString());
      final manifesto = jsonEncode({
        'versao': 1,
        'fichas': [
          {
            'slug': 'a-espada',
            'nome': 'A Espada',
            'temEscaneada': false,
            'temDigital': true,
            'temTranscrita': true,
            'referencia': 'Mt 10,34',
            'citacaoRevisao': false,
          },
        ],
      });
      await carregarCitacoesDasFichas(base, (_) async => manifesto);
      expect(passagensDoCanto('Ressuscitou').single.referencia, '1Cor 15,3-8');
      expect(passagensDoCanto('A Espada').single.referencia, 'Mt 10,34');
      expect(versiculoTemCanto('MAT', 10, 34), isTrue);
    });
  });
}
