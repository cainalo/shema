// Formato único da ficha Digital (regras de Cainã,
// 2026-12-22 20:07 e 20:14): todas as fichas com a mesma
// folha, colunas como na ficha original; duas colunas só
// quando a coluna única não cabe legível.
import 'package:flutter_test/flutter_test.dart';
import 'package:shema/ficha_digital.dart';

BlocoDigital _bloco(String? indicacao, int versos) => BlocoDigital(
  indicacao: indicacao,
  linhas: [for (var i = 0; i < versos; i++) LinhaDigital(texto: 'verso $i')],
);

void main() {
  test('proporção da folha é única, como a ficha física', () {
    expect(proporcaoFolhaFichaDigital, 1.02);
  });

  test('uma coluna continua uma, como na original', () {
    final ficha = FichaDigital(
      titulo: 'A TI LEVANTO MEUS OLHOS',
      colunas: [
        [
          _bloco('S.', 3),
          _bloco('S.', 4),
          _bloco('Mulheres:', 1),
          _bloco('Homens:', 1),
          _bloco('A.', 1),
        ],
      ],
    );
    final colunas = colunasExibicaoFichaDigital(ficha);
    expect(colunas.length, 1);
    expect(colunas[0], isNotEmpty);
    final versos = [
      for (final coluna in colunas)
        for (final bloco in coluna) ...bloco.linhas.map((l) => l.texto),
    ];
    expect(versos.length, ficha.totalVersos);
    final rotulos = [
      for (final coluna in colunas)
        for (final bloco in coluna) bloco.indicacao,
    ];
    expect(rotulos, ['S.', 'S.', 'Mulheres:', 'Homens:', 'A.']);
  });

  test('duas colunas mantêm as suas', () {
    final ficha = FichaDigital(
      titulo: 'X',
      colunas: [
        [_bloco('S.', 2)],
        [_bloco('A.', 2)],
      ],
    );
    final colunas = colunasExibicaoFichaDigital(ficha);
    expect(colunas.length, 2);
    expect(colunas[0].single.indicacao, 'S.');
    expect(colunas[1].single.indicacao, 'A.');
  });

  test('redistribuição em duas parte bloco único sem repetir rótulo', () {
    final ficha = FichaDigital(
      titulo: 'X',
      colunas: [
        [_bloco('S.', 6)],
      ],
    );
    final colunas = colunasDuasFichaDigital(ficha);
    expect(colunas.length, 2);
    expect(colunas[0].single.linhas.length, 3);
    expect(colunas[1].single.linhas.length, 3);
    expect(colunas[1].single.indicacao, '');
  });
}
