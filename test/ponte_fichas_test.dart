import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:shema/ficha_canto.dart';
import 'package:shema/ponte_fichas.dart';

const _digital = FichaDigital(
  titulo: 'CANTO',
  colunas: [
    [
      BlocoDigital(
        indicacao: 'S.',
        linhas: [
          LinhaDigital(
            texto: 'Verso do Muse.',
            acordes: [AcordeDigital(texto: 'La m', posicao: 0)],
          ),
        ],
      ),
    ],
  ],
);

class _PonteFake implements PonteFichas {
  _PonteFake({
    this.retorno,
    this.indisponivel = false,
    this.retornoInvalido = false,
  });
  final ResultadoIaFicha? retorno;
  final bool indisponivel;
  final bool retornoInvalido;
  final envios = <String>[];
  final prontas = <String>[];
  final sombras = <int>[];
  var buscas = 0;

  @override
  Future<void> enviarPendente({
    required String slug,
    required String nome,
    required String assinatura,
    required Uint8List imagemTratada,
  }) async {
    if (indisponivel) throw const PonteIndisponivel('sem rota');
    envios.add('$slug:$assinatura');
  }

  @override
  Future<void> enviarPronta({
    required String slug,
    required String nome,
    required String assinatura,
    Uint8List? imagemTratada,
    required FichaDigital digital,
    required String poema,
  }) async {
    if (indisponivel) throw const PonteIndisponivel('sem rota');
    prontas.add('$slug:${digital.referencia}:$poema');
  }

  @override
  Future<void> enviarSombra({
    required String assinatura,
    required List<Map<String, Object?>> registros,
  }) async {
    if (indisponivel) throw const PonteIndisponivel('sem rota');
    sombras.add(registros.length);
  }

  @override
  Future<ResultadoIaFicha?> buscarResultado({
    required String slug,
    required String assinatura,
  }) async {
    if (indisponivel) throw const PonteIndisponivel('sem rota');
    if (retornoInvalido) {
      throw const RetornoPonteInvalido('entrega pronta ilegível');
    }
    buscas++;
    return retorno;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory base;
  setUp(() async {
    base = await Directory.systemTemp.createTemp('dabar-ponte-');
  });
  tearDown(() async {
    if (await base.exists()) await base.delete(recursive: true);
  });

  Future<void> pendente() =>
      guardarFicha('Canto um', Uint8List.fromList([1, 2, 3]), '', base);

  test('retorno da ponte vira Digital e Transcrita sem perda', () {
    final resultado = resultadoPonteDeJson({
      'estado': 'pronta',
      'digital': jsonDecode(_digital.toJsonString()),
      'poema': 'Verso do Muse.',
    });
    expect(resultado, isNotNull);
    expect(resultado!.digital.titulo, 'CANTO');
    expect(
      resultado.digital.colunas.first.first.linhas.first.acordes.single.texto,
      'La m',
    );
    expect(resultado.poema, 'Verso do Muse.');
    expect(resultadoPonteDeJson({'estado': 'aguardando'}), isNull);
  });

  test('pagina como número não derruba a entrega pronta', () {
    // Defeito de 2026-12-22 ("A ti levanto meus olhos"): as
    // entregas foram com `pagina: 27` (número) e o cast para
    // String fazia o app descartar a entrega pronta como se
    // ainda estivesse aguardando — selo preso para sempre.
    final digital = jsonDecode(_digital.toJsonString()) as Map;
    digital['pagina'] = 27;
    final resultado = resultadoPonteDeJson({
      'estado': 'pronta',
      'digital': digital,
      'poema': 'Verso do Muse.',
    });
    expect(resultado, isNotNull);
    expect(resultado!.digital.pagina, '27');
  });

  test('retorno pronto ilegível não cai para a IA nem bloqueia', () async {
    await pendente();
    var iaChamada = false;
    final resumo = await FilaFichasIa.instancia.processar(
      base: base,
      ponteFichas: _PonteFake(retornoInvalido: true),
      reconstrutorIa: (bytes, {aoStatus}) async {
        iaChamada = true;
        throw StateError('IA não devia ser chamada');
      },
    );
    expect(resumo.concluidas, 0);
    expect(resumo.restantes, 1);
    expect(iaChamada, isFalse);
    // E continua pendente para a próxima abertura tentar de novo.
    expect(await fichasPendentesIa(base), ['canto-um']);
  });

  test('fila sobe para a ponte e salva o retorno do Muse', () async {
    await pendente();
    final ponte = _PonteFake(
      retorno: const ResultadoIaFicha(
        digital: _digital,
        poema: 'Verso do Muse.',
      ),
    );
    var iaChamada = false;
    final avisos = <String>[];
    final resumo = await FilaFichasIa.instancia.processar(
      base: base,
      ponteFichas: ponte,
      avisarFichaPronta: (nome) async => avisos.add(nome),
      reconstrutorIa: (bytes, {aoStatus}) async {
        iaChamada = true;
        throw StateError('IA não devia ser chamada');
      },
    );
    expect(resumo.concluidas, 1);
    // Notificação de ficha pronta: uma vez, com o nome do canto
    // (no teste, canto fora do catálogo cai para o slug).
    expect(avisos, ['canto-um']);
    // Rodar a fila de novo não repete o aviso da mesma entrega.
    await FilaFichasIa.instancia.processar(
      base: base,
      ponteFichas: ponte,
      avisarFichaPronta: (nome) async => avisos.add(nome),
    );
    expect(avisos, ['canto-um']);
    expect(iaChamada, isFalse);
    expect(ponte.envios, hasLength(1));
    final ficha = await carregarFicha('Canto um', base);
    expect(ficha!.digital!.titulo, 'CANTO');
    expect(ficha.texto, 'Verso do Muse.');
  });

  test('aguardando o Muse não gasta IA nem reenvia a mesma foto', () async {
    await pendente();
    final ponte = _PonteFake();
    var iaChamada = false;
    Future<ResultadoIaFicha> ia(
      Uint8List bytes, {
      void Function(String)? aoStatus,
    }) async {
      iaChamada = true;
      throw StateError('IA não devia ser chamada');
    }

    var resumo = await FilaFichasIa.instancia.processar(
      base: base,
      ponteFichas: ponte,
      reconstrutorIa: ia,
    );
    expect(resumo.concluidas, 0);
    expect(resumo.restantes, 1);
    resumo = await FilaFichasIa.instancia.processar(
      base: base,
      ponteFichas: ponte,
      reconstrutorIa: ia,
    );
    expect(ponte.envios, hasLength(1));
    expect(ponte.buscas, 2);
    expect(iaChamada, isFalse);
  });

  test('ficha já pronta sincroniza uma vez, sem sobrescrever', () async {
    // Como "A cabana dos pastores" no aparelho dele: reconstruída
    // e transcrita, com a citação marcada na Digital.
    const pronta = FichaDigital(
      titulo: 'A CABANA DOS PASTORES',
      referencia: 'Ct 1,2-8',
      colunas: [
        [
          BlocoDigital(
            indicacao: 'S.',
            linhas: [LinhaDigital(texto: 'Que me beijes')],
          ),
        ],
      ],
    );
    await guardarFicha(
      'A cabana dos pastores',
      Uint8List.fromList([9, 9, 9]),
      'Que me beijes',
      base,
      pronta,
    );
    final ponte = _PonteFake();
    expect(await sincronizarFichasProntasPonte(base: base, ponte: ponte), 1);
    expect(ponte.prontas, ['a-cabana-dos-pastores:Ct 1,2-8:Que me beijes']);
    // Segunda abertura: mesma assinatura, não reenvia.
    expect(await sincronizarFichasProntasPonte(base: base, ponte: ponte), 0);
    expect(ponte.prontas, hasLength(1));
    // A ficha do aparelho continua exatamente como estava.
    final ficha = await carregarFicha('A cabana dos pastores', base);
    expect(ficha!.digital!.referencia, 'Ct 1,2-8');
    expect(ficha.texto, 'Que me beijes');
    // E a fila, mesmo sem pendente, sincroniza a pronta.
    final ponte2 = _PonteFake();
    final base2 = await Directory.systemTemp.createTemp('dabar-ponte2-');
    addTearDown(() => base2.delete(recursive: true));
    await guardarFicha(
      'A cabana dos pastores',
      Uint8List.fromList([9, 9, 9]),
      'Que me beijes',
      base2,
      pronta,
    );
    final avisos = <String>[];
    final resumo = await FilaFichasIa.instancia.processar(
      base: base2,
      ponteFichas: ponte2,
      avisarFichaPronta: (nome) async => avisos.add(nome),
    );
    expect(resumo.concluidas, 0);
    // Sincronização de ficha já pronta não notifica.
    expect(avisos, isEmpty);
    expect(ponte2.prontas, hasLength(1));
    expect(ponte2.envios, isEmpty);
  });

  test('ponte indisponível cai para a reserva da IA', () async {
    await pendente();
    final resumo = await FilaFichasIa.instancia.processar(
      base: base,
      ponteFichas: _PonteFake(indisponivel: true),
      reconstrutorIa: (bytes, {aoStatus}) async =>
          const ResultadoIaFicha(digital: _digital, poema: 'Verso da IA.'),
    );
    expect(resumo.concluidas, 1);
    expect((await carregarFicha('Canto um', base))!.texto, 'Verso da IA.');
  });
}
