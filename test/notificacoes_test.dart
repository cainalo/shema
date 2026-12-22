import 'package:flutter_test/flutter_test.dart';
import 'package:shema/notificacoes.dart';

void main() {
  test('plano agenda 30 dias por tipo ligado, só futuro', () {
    final plano = planejarNotificacoes(
      const PreferenciasNotificacao(
        liturgia: true,
        terco: true,
        exame: false,
        horaLiturgia: 7 * 60,
        horaTerco: 18 * 60,
      ),
      agora: DateTime(2026, 12, 22, 8),
    );
    final liturgia = plano.where((n) => n.titulo == 'Liturgia do dia');
    final terco = plano.where((n) => n.titulo == 'Hora do terço');
    // Hoje às 7h já passou: 29 de Liturgia; terço de hoje ainda vem: 30.
    expect(liturgia.length, 29);
    expect(terco.length, 30);
    expect(
      plano.every((n) => n.quando.isAfter(DateTime(2026, 12, 22, 8))),
      isTrue,
    );
    expect(plano.map((n) => n.id).toSet().length, plano.length);
  });

  test('corpo da Liturgia traz celebração e Evangelho do dia', () {
    final (titulo, corpo) = textoLiturgia(DateTime(2026, 12, 25));
    expect(titulo, 'Liturgia do dia');
    expect(corpo, contains('Natal'));
    expect(corpo, contains('Evangelho:'));
  });

  test('tudo desligado não agenda nada; hora formata', () {
    expect(
      planejarNotificacoes(
        const PreferenciasNotificacao(
          liturgia: false,
          terco: false,
          exame: false,
        ),
        agora: DateTime(2026, 12, 22),
      ),
      isEmpty,
    );
    expect(formatarHora(7 * 60), '07:00');
    expect(formatarHora(21 * 60 + 30), '21:30');
  });
}
