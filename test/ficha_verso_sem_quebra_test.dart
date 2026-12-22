// Verso nunca quebra de linha (regra de Cainã, 2026-12-22
// 20:14): cada verso da ficha original é uma linha só na
// Digital, fonte no padrão proporcional da ficha escaneada —
// quem diminui para caber é a fonte, nunca o verso parte.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shema/ficha_digital.dart';

double _largura(String texto, double fonte, bool destaque) {
  final medidor = TextPainter(
    text: TextSpan(
      text: texto,
      style: TextStyle(
        fontFamily: 'Roboto',
        letterSpacing: 0,
        fontSize: fonte,
        height: 1.12,
        fontWeight: destaque ? FontWeight.w800 : FontWeight.w500,
      ),
    ),
    textDirection: TextDirection.ltr,
    textScaler: TextScaler.noScaling,
  )..layout();
  return medidor.size.width;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('nas 15 embutidas, todo verso cabe inteiro numa linha', () {
    final manifesto = jsonDecode(
      File('assets/fichas_b64/manifest.json').readAsStringSync(),
    ) as Map<String, Object?>;
    final fichas = (manifesto['fichas'] as List).cast<Map<String, Object?>>();
    expect(fichas.length, 15);
    for (final info in fichas) {
      final slug = info['slug'] as String;
      final ficha = FichaDigital.fromJsonString(
        File('assets/fichas_b64/$slug.json').readAsStringSync(),
      )!;
      final colunas = colunasExibicaoFichaDigital(ficha);
      // Colunas como na ficha original.
      expect(colunas.length, ficha.colunas.length, reason: slug);
      final fonte = fonteVersoFichaDigital(
        colunas: colunas,
        larguraFolha: 1000,
        alturaUtil: 800,
        escala: 1,
      );
      // Nada de letra grande: teto proporcional da ficha física.
      expect(
        fonte,
        lessThanOrEqualTo(fonteMaximaVersoFichaDigital),
        reason: slug,
      );
      final larguraColuna =
          (1000 - 92 - 54 * (colunas.length - 1)) / colunas.length;
      for (final coluna in colunas) {
        for (final bloco in coluna) {
          final rotulo = larguraRotuloFichaDigital([bloco], fonte);
          for (final linha in bloco.linhas) {
            expect(
              _largura(linha.texto, fonte, linha.destaque) + rotulo,
              lessThanOrEqualTo(larguraColuna + 0.5),
              reason: '$slug: verso quebraria: ${linha.texto}',
            );
          }
        }
      }
    }
  });

  test('verso longo diminui a fonte em vez de quebrar', () {
    final ficha = FichaDigital(
      titulo: 'X',
      colunas: [
        [
          BlocoDigital(
            indicacao: 'S.',
            linhas: [
              LinhaDigital(
                texto:
                    'Como os olhos dos servos estão fitos nas mãos de '
                    'seus senhores,',
              ),
            ],
          ),
        ],
        [
          BlocoDigital(
            indicacao: 'A.',
            linhas: [LinhaDigital(texto: 'curto')],
          ),
        ],
      ],
    );
    final colunas = colunasExibicaoFichaDigital(ficha);
    final fonte = fonteVersoFichaDigital(
      colunas: colunas,
      larguraFolha: 1000,
      alturaUtil: 800,
      escala: 1,
    );
    final larguraColuna = (1000 - 92 - 54) / 2;
    final versoLongo = colunas[0].single.linhas.single;
    expect(
      _largura(versoLongo.texto, fonte, false) +
          larguraRotuloFichaDigital([colunas[0].single], fonte),
      lessThanOrEqualTo(larguraColuna + 0.5),
    );
    expect(fonte, lessThan(fonteMaximaVersoFichaDigital));
    expect(math.max(fonte, 0), fonte);
  });
}
