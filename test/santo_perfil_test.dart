import 'package:flutter_test/flutter_test.dart';
import 'package:shema/santos_base.dart';
import 'package:shema/santos_completos.dart';

void main() {
  test('santos completos têm perfil social rico', () {
    // 19 até 31/12 + 10 das levas 2026-12-24/25 (1/1 a 11/1, Basílio e
    // Gregório separados em 2/1).
    expect(santosCompletos.length, 29);
    for (final e in santosCompletos.entries) {
      expect(e.value.arroba, startsWith('@'), reason: e.key);
      expect(e.value.bio, isNotEmpty, reason: e.key);
      expect(e.value.localAnos, isNotEmpty, reason: e.key);
      expect(e.value.destaques.length, greaterThanOrEqualTo(2), reason: e.key);
      expect(e.value.posts, isNotEmpty, reason: e.key);
      for (final d in e.value.destaques) {
        expect(d.telas, isNotEmpty, reason: '${e.key}/${d.titulo}');
        for (final t in d.telas) {
          expect(t.texto, isNotEmpty);
        }
      }
    }
  });

  test('São João Câncio: cada parte diferente, stories com cena', () {
    final c = santosCompletos['São João Câncio']!;
    // Stories são o dia a dia: toda tela com cena própria.
    final cenas = [
      for (final d in c.destaques)
        for (final t in d.telas) t,
    ];
    expect(cenas.length, greaterThanOrEqualTo(3));
    for (final t in cenas) {
      expect(t.imagem, startsWith('assets/santos_b64/joao-cancio-story-'));
    }
    // Nenhum texto de story se repete no feed nem na História.
    final feed = c.posts.map((p) => p.texto).join(' ');
    final historia = c.historia.join(' ');
    for (final t in cenas) {
      expect(feed.contains(t.texto), isFalse, reason: t.titulo);
      expect(historia.contains(t.texto), isFalse, reason: t.titulo);
    }
    for (final p in c.posts) {
      expect(historia.contains(p.texto), isFalse, reason: p.titulo);
    }
  });

  test('base continua íntegra para o perfil genérico', () {
    expect(santosBase.length, greaterThanOrEqualTo(168));
    for (final s in santosBase) {
      expect(s.nome, isNotEmpty);
      expect(s.fatos, isNotEmpty, reason: s.nome);
    }
  });
}
