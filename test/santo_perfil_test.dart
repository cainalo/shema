import 'package:flutter_test/flutter_test.dart';
import 'package:shema/santos_base.dart';
import 'package:shema/santos_completos.dart';

void main() {
  test('6 santos completos têm perfil social rico', () {
    expect(santosCompletos.length, 6);
    for (final e in santosCompletos.entries) {
      expect(e.value.arroba, startsWith('@'), reason: e.key);
      expect(e.value.bio, isNotEmpty, reason: e.key);
      expect(e.value.localAnos, isNotEmpty, reason: e.key);
      expect(e.value.destaques.length, greaterThanOrEqualTo(3),
          reason: e.key);
      expect(e.value.posts, isNotEmpty, reason: e.key);
      for (final d in e.value.destaques) {
        expect(d.telas, isNotEmpty, reason: '${e.key}/${d.titulo}');
        for (final t in d.telas) {
          expect(t.texto, isNotEmpty);
        }
      }
    }
  });

  test('base continua íntegra para o perfil genérico', () {
    expect(santosBase.length, greaterThanOrEqualTo(161));
    for (final s in santosBase) {
      expect(s.nome, isNotEmpty);
      expect(s.fatos, isNotEmpty, reason: s.nome);
    }
  });
}
