import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:shema/ficha_canto.dart';

const _digital = FichaDigital(
  titulo: 'CANTO',
  colunas: [
    [
      BlocoDigital(
        indicacao: 'S.',
        linhas: [LinhaDigital(texto: 'Verso reconstruído.')],
      ),
    ],
  ],
);

ResultadoIaFicha _resultado() =>
    const ResultadoIaFicha(digital: _digital, poema: 'Verso reconstruído.');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory base;
  setUp(() async {
    base = await Directory.systemTemp.createTemp('dabar-fila-ia-');
  });
  tearDown(() async {
    if (await base.exists()) await base.delete(recursive: true);
  });

  Future<void> pendente(String nome, int byte) =>
      guardarFicha(nome, Uint8List.fromList([byte, byte, byte]), '', base);

  test('fila deriva das salvas sem digital nem transcrita', () async {
    await pendente('Canto um', 1);
    await pendente('Canto dois', 2);
    await guardarFicha(
      'Canto pronto',
      Uint8List.fromList([3]),
      'Verso.',
      base,
      _digital,
    );
    // Só transcrita pode ter correção manual: não entra.
    await guardarFicha('Canto manual', Uint8List.fromList([4]), 'Verso.', base);

    expect(await fichasPendentesIa(base), ['canto-um', 'canto-dois']);
    expect(fichaPendenteIa(await carregarFicha('Canto um', base)), isTrue);
    expect(fichaPendenteIa(await carregarFicha('Canto pronto', base)), isFalse);
  });

  test(
    'sem créditos para, segura a verificação e depois conclui tudo',
    () async {
      await pendente('Canto um', 1);
      await pendente('Canto dois', 2);
      var chamadas = 0;
      Future<ResultadoIaFicha> semCreditos(
        Uint8List bytes, {
        void Function(String)? aoStatus,
      }) async {
        chamadas++;
        throw const FormatException('payment_required');
      }

      final agora = DateTime(2026, 12, 22, 16);
      final fila = FilaFichasIa.instancia;
      var resumo = await fila.processar(
        base: base,
        reconstrutorIa: semCreditos,
        agora: agora,
      );
      expect(resumo.parouSemCreditos, isTrue);
      expect(resumo.tentadas, 1);
      expect(resumo.restantes, 2);
      expect(chamadas, 1);

      // Reabrir o app logo depois não bate na IA de novo.
      resumo = await fila.processar(
        base: base,
        reconstrutorIa: semCreditos,
        agora: agora.add(const Duration(minutes: 30)),
      );
      expect(resumo.tentadas, 0);
      expect(chamadas, 1);

      // Créditos voltaram: conclui as duas, na ordem, sem pedir.
      resumo = await fila.processar(
        base: base,
        reconstrutorIa: (bytes, {aoStatus}) async {
          chamadas++;
          return _resultado();
        },
        agora: agora.add(const Duration(hours: 2)),
      );
      expect(resumo.concluidas, 2);
      expect(resumo.restantes, 0);
      expect(resumo.nomesConcluidos, ['canto-um', 'canto-dois']);
      for (final nome in ['Canto um', 'Canto dois']) {
        final ficha = await carregarFicha(nome, base);
        expect(ficha!.digital, isNotNull);
        expect(ficha.texto, 'Verso reconstruído.');
      }
    },
  );

  test('virada do mês verifica mesmo dentro do intervalo', () async {
    await pendente('Canto um', 1);
    var chamadas = 0;
    Future<ResultadoIaFicha> semCreditos(
      Uint8List bytes, {
      void Function(String)? aoStatus,
    }) async {
      chamadas++;
      throw const FormatException('Os créditos de IA acabaram');
    }

    final fila = FilaFichasIa.instancia;
    await fila.processar(
      base: base,
      reconstrutorIa: semCreditos,
      agora: DateTime(2026, 12, 31, 23, 30),
    );
    final resumo = await fila.processar(
      base: base,
      reconstrutorIa: (bytes, {aoStatus}) async => _resultado(),
      agora: DateTime(2027, 1, 1, 0, 10),
    );
    expect(chamadas, 1);
    expect(resumo.concluidas, 1);
  });

  test('ficha ilegível sai da fila sem travar as outras', () async {
    await pendente('Canto ruim', 9);
    await pendente('Canto bom', 8);
    var chamadas = 0;
    Future<ResultadoIaFicha> reconstrutor(
      Uint8List bytes, {
      void Function(String)? aoStatus,
    }) async {
      chamadas++;
      if (bytes.first == 9) {
        throw const FormatException('A IA não reconheceu uma ficha legível.');
      }
      return _resultado();
    }

    final fila = FilaFichasIa.instancia;
    var resumo = await fila.processar(base: base, reconstrutorIa: reconstrutor);
    expect(resumo.concluidas, 1);
    expect(resumo.restantes, 1);
    expect(chamadas, 2);

    // A mesma foto ilegível não é reenviada sozinha.
    resumo = await fila.processar(base: base, reconstrutorIa: reconstrutor);
    expect(resumo.tentadas, 0);
    expect(chamadas, 2);
  });

  test('foto trocada durante a IA não é sobrescrita', () async {
    await pendente('Canto um', 1);
    final resumo = await FilaFichasIa.instancia.processar(
      base: base,
      reconstrutorIa: (bytes, {aoStatus}) async {
        await pendente('Canto um', 7);
        return _resultado();
      },
    );
    expect(resumo.concluidas, 0);
    final ficha = await carregarFicha('Canto um', base);
    expect(ficha!.imagemBytes!.first, 7);
    expect(ficha.digital, isNull);
  });

  test('classifica erro de créditos', () {
    expect(
      erroSemCreditosIa(const FormatException('payment_required')),
      isTrue,
    );
    expect(
      erroSemCreditosIa(const FormatException('Os créditos de IA acabaram')),
      isTrue,
    );
    expect(erroSemCreditosIa(const FormatException('Sem internet')), isFalse);
  });
}
