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

  test('ficha pronta ligada por padrão e copiável', () {
    const prefs = PreferenciasNotificacao();
    expect(prefs.fichaPronta, isTrue);
    expect(prefs.copiar(fichaPronta: false).fichaPronta, isFalse);
    // Não entra no plano diário: é aviso imediato da ponte.
    expect(
      planejarNotificacoes(
        const PreferenciasNotificacao(
          liturgia: false,
          terco: false,
          exame: false,
          angelusMeioDia: false,
          fichaPronta: true,
        ),
        agora: DateTime(2026, 12, 22),
      ),
      isEmpty,
    );
  });

  test('tudo desligado não agenda nada; hora formata', () {
    expect(
      planejarNotificacoes(
        const PreferenciasNotificacao(
          liturgia: false,
          terco: false,
          exame: false,
          angelusMeioDia: false,
        ),
        agora: DateTime(2026, 12, 22),
      ),
      isEmpty,
    );
    expect(formatarHora(7 * 60), '07:00');
    expect(formatarHora(21 * 60 + 30), '21:30');
  });

  test('rotina recomendada: só Liturgia e Angelus do meio-dia ligados', () {
    const prefs = PreferenciasNotificacao();
    expect(prefs.liturgia, isTrue);
    expect(prefs.horaLiturgia, 7 * 60);
    expect(prefs.angelusMeioDia, isTrue);
    expect(prefs.horaAngelusMeioDia, 12 * 60);
    // O resto do plano vem marcado, desligado.
    expect(prefs.oferecimento, isFalse);
    expect(prefs.horaOferecimento, 6 * 60 + 30);
    expect(prefs.angelusManha, isFalse);
    expect(prefs.horaAngelusManha, 6 * 60);
    expect(prefs.misericordia, isFalse);
    expect(prefs.horaMisericordia, 15 * 60);
    expect(prefs.angelusTarde, isFalse);
    expect(prefs.horaAngelusTarde, 18 * 60);
    expect(prefs.terco, isFalse);
    expect(prefs.exame, isFalse);
    expect(TipoNotificacao.angelusMeioDia.recomendado, isTrue);
    expect(TipoNotificacao.angelusManha.recomendado, isFalse);
    expect(TipoNotificacao.angelusTarde.recomendado, isFalse);
  });

  test('Angelus do meio-dia agenda todo dia e abre a oração', () {
    final plano = planejarNotificacoes(
      const PreferenciasNotificacao(liturgia: false),
      agora: DateTime(2026, 12, 22, 8),
    );
    expect(plano.length, 30);
    expect(plano.every((n) => n.titulo == 'Angelus'), isTrue);
    expect(plano.every((n) => n.payload == 'oracao:angelus'), isTrue);
    expect(plano.every((n) => n.oracao), isTrue);
    expect(plano.first.quando, DateTime(2026, 12, 22, 12));
  });

  test('no Tempo Pascal o Angelus vira Regina Caeli', () {
    // Páscoa de 2027: 28 de março. Semana seguinte é Tempo Pascal.
    final (titulo, corpo, payload) = textoRotina(
      TipoNotificacao.angelusMeioDia,
      DateTime(2027, 4, 5),
    );
    expect(titulo, 'Regina Caeli');
    expect(corpo, contains('alegrai-vos'));
    expect(payload, 'oracao:regina-caeli');
    expect(
      nomeTipoHoje(TipoNotificacao.angelusMeioDia, DateTime(2027, 4, 5)),
      'Regina Caeli',
    );
    // Fora da Páscoa, Angelus normal.
    expect(
      textoRotina(TipoNotificacao.angelusMeioDia, DateTime(2026, 12, 22)).$1,
      'Angelus',
    );
  });

  test('rotina inteira ligada: payloads abrem cada oração', () {
    final plano = planejarNotificacoes(
      const PreferenciasNotificacao(
        oferecimento: true,
        angelusManha: true,
        misericordia: true,
        angelusTarde: true,
        terco: true,
        exame: true,
      ),
      agora: DateTime(2026, 12, 22, 5),
      dias: 1,
    );
    final payloads = plano.map((n) => n.payload).toList();
    expect(payloads, [
      'oracao:angelus', // 06:00
      'oracao:oferecimento-do-dia', // 06:30
      'liturgia', // 07:00
      'oracao:angelus', // 12:00
      'oracao:hora-da-misericordia', // 15:00
      'terco', // 18:00
      'oracao:angelus', // 18:00
      'oracao:exame-da-noite', // 21:30
    ]);
    expect(plano.map((n) => n.id).toSet().length, plano.length);
  });

  test('copiarTipo liga e muda a hora sem mexer nos outros', () {
    const prefs = PreferenciasNotificacao();
    final novo = prefs.copiarTipo(
      TipoNotificacao.misericordia,
      ligado: true,
      hora: 15 * 60 + 30,
    );
    expect(novo.misericordia, isTrue);
    expect(novo.horaMisericordia, 15 * 60 + 30);
    expect(novo.angelusMeioDia, prefs.angelusMeioDia);
    expect(novo.horaLiturgia, prefs.horaLiturgia);
  });
}
