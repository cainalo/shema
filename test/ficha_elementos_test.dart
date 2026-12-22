// Elementos a mais da ficha (Cainã, 2026-12-22 20:41): BIS
// lateral com traço e abrangência, etapa, nota de rodapé e
// diagramas de acorde — capturados das escaneadas, nunca
// inventados, BIS nunca como verso.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shema/ficha_digital.dart';

FichaDigital _embutida(String slug) => FichaDigital.fromJsonString(
  File('assets/fichas_b64/$slug.json').readAsStringSync(),
)!;

void main() {
  test('BIS capturado com abrangência, fora dos versos', () {
    final cabana = _embutida('a-cabana-dos-pastores');
    expect(cabana.etapa, 'PRÉ-CATECUMENATO');
    expect(cabana.bis.single.rotulo, 'BIS');
    expect(cabana.bis.single.cobre(0, 4, 0), isTrue);
    expect(cabana.bis.single.cobre(0, 5, 1), isTrue);
    expect(cabana.bis.single.cobre(0, 3, 0), isFalse);

    final olhos = _embutida('a-ti-levanto-meus-olhos');
    expect(olhos.bis.single.rotulo, 'BIS A.');
    expect(olhos.colunas[0][0].linhas.length, 2);

    final voz = _embutida('a-voz-do-meu-amado');
    expect(voz.bis.length, 2);
    expect(voz.bis[0].cobre(0, 4, 2), isTrue);
    expect(voz.bis[1].cobre(1, 6, 0), isTrue);

    // Nenhuma das 15 tem BIS como verso.
    final manifesto = jsonDecode(
      File('assets/fichas_b64/manifest.json').readAsStringSync(),
    ) as Map<String, Object?>;
    for (final info
        in (manifesto['fichas'] as List).cast<Map<String, Object?>>()) {
      final ficha = _embutida(info['slug'] as String);
      for (final coluna in ficha.colunas) {
        for (final bloco in coluna) {
          for (final linha in bloco.linhas) {
            expect(
              RegExp(r'^BIS(\s+[SA]\.)?$').hasMatch(linha.texto.trim()),
              isFalse,
              reason: '${info['slug']}: BIS como verso',
            );
          }
        }
      }
    }
  });

  test('rodapé e diagramas como impressos', () {
    final espada = _embutida('a-espada');
    expect(espada.notasRodape, ['* Pode-se substituir por Sol# dim 7']);
    expect(espada.diagramas.single.nome, 'Sol# dim 7');
    expect(espada.diagramas.single.cordas, [1, 0, 1, 0, -1, -1]);

    final vitima = _embutida('a-vitima-pascal');
    expect(vitima.posicaoDiagramas, 'centro');
    expect(vitima.diagramas.map((d) => d.nome), ['Re- 9', 'Fa maj 7']);
    expect(vitima.diagramas[0].cordas, [0, 3, 2, 3, null, null]);
    expect(vitima.diagramas[1].cordas, [0, 1, 2, 3, null, null]);

    final improperios = _embutida('improperios');
    expect(improperios.diagramas.single.nome, 'La- 6');
    expect(improperios.diagramas.single.cordas, [2, 1, 2, 2, 0, null]);
  });

  test('elementos sobrevivem ao JSON e transpõem o diagrama', () {
    final espada = _embutida('a-espada');
    final volta = FichaDigital.fromJsonString(espada.toJsonString())!;
    expect(volta.diagramas.single.cordas, espada.diagramas.single.cordas);
    expect(volta.notasRodape, espada.notasRodape);

    final transposta = espada.transpostaPara(1).exibida;
    expect(transposta.diagramas.single.nome, 'La dim 7');
    expect(transposta.notasRodape.single, '* Pode-se substituir por La dim 7');
    // A forma da mão não muda: só o nome acompanha o tom.
    expect(transposta.diagramas.single.cordas, espada.diagramas.single.cordas);
  });

  test('fonte respeita a reserva do BIS sem quebrar verso', () {
    final voz = _embutida('a-voz-do-meu-amado');
    final colunas = colunasExibicaoFichaDigital(voz);
    final comBis = fonteVersoFichaDigital(
      colunas: colunas,
      larguraFolha: 1000,
      alturaUtil: 800,
      escala: 1,
      bis: voz.bis,
    );
    expect(comBis, greaterThan(8));
    expect(comBis, lessThanOrEqualTo(fonteMaximaVersoFichaDigital));
  });
}
