import 'package:flutter_test/flutter_test.dart';
import 'package:shema/santos_base.dart';
import 'package:shema/santos_completos.dart';

void main() {
  test('martirológio: leva de dezembro a fevereiro', () {
    expect(santosBase.length, greaterThanOrEqualTo(168));
    expect(diasDoAnoCobertos, greaterThanOrEqualTo(163));
    // Janeiro inteiro coberto.
    for (var dia = 1; dia <= 31; dia++) {
      expect(
        santosDoDia(DateTime(2027, 1, dia)),
        isNotEmpty,
        reason: 'janeiro $dia sem santo',
      );
    }
    // Próximos dias a partir de 23/12/2026.
    expect(
      santoInfoPorData(DateTime(2026, 12, 23))?.nome,
      contains('João Câncio'),
    );
    expect(santoInfoPorData(DateTime(2026, 12, 25))?.nome, contains('Natal'));
    expect(santoInfoPorData(DateTime(2027, 1, 6))?.nome, contains('Epifania'));
    // 2/1: Basílio e Gregório separados, um perfil para cada um.
    expect(
      santosDoDia(DateTime(2027, 1, 2)).map((s) => s.nome),
      containsAll(['São Basílio Magno', 'São Gregório Nazianzeno']),
    );
  });

  test('vários santos no mesmo dia cabem', () {
    final dia20 = santosDoDia(DateTime(2027, 1, 20));
    expect(
      dia20.map((s) => s.nome),
      containsAll(['São Sebastião', 'São Fabiano']),
    );
  });

  test('páginas completas com história, oração e imagem', () {
    expect(santosCompletos.length, greaterThanOrEqualTo(29));
    for (final e in santosCompletos.entries) {
      expect(santoInfoPorNome(e.key), isNotNull, reason: e.key);
      expect(e.value.historia.length, greaterThanOrEqualTo(3), reason: e.key);
      expect(e.value.atributos, isNotEmpty, reason: e.key);
      if (e.value.imagem.isNotEmpty) {
        expect(e.value.imagem, startsWith('assets/santos_b64/'));
        expect(e.value.imagemCredito, isNotEmpty, reason: e.key);
      }
    }
    final comImagem = santosCompletos.values
        .where((c) => c.imagem.isNotEmpty)
        .length;
    expect(comImagem, greaterThanOrEqualTo(5));
  });

  test('nenhum santo sem fatos nem data válida', () {
    final padrao = RegExp(r'^(\d{1,2})-(\d{1,2})$');
    for (final s in santosBase) {
      expect(s.fatos.length, greaterThanOrEqualTo(3), reason: s.nome);
      if (s.data == 'movel') continue;
      final m = padrao.firstMatch(s.data);
      expect(m, isNotNull, reason: '${s.nome} ${s.data}');
      expect(int.parse(m!.group(1)!), inInclusiveRange(1, 12));
      expect(int.parse(m.group(2)!), inInclusiveRange(1, 31));
    }
  });
}
