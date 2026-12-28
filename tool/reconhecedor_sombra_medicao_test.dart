// Medição agregada do modo sombra sobre o conjunto dourado.
// Rodar: flutter test tool/reconhecedor_sombra_medicao_test.dart
// Escreve o relatório em hidden_files/reconhecedor-local/ do goal.
// Leitura perfeita simulada a partir do gabarito: mede o pipeline
// local (gramática + associação + posição), não o ML Kit — esse
// só se mede no aparelho, em sombra, sem trocar o padrão.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Rect;

import 'package:flutter_test/flutter_test.dart';
import 'package:shema/ficha_digital.dart';
import 'package:shema/ficha_sombra_local.dart';

const _acordePreto = {'a-marcha-e-dura', 'improperios', 'a-espada'};

List<ElementoVisualFicha> _tokens(FichaDigital gabarito, bool vermelho) {
  final elementos = <ElementoVisualFicha>[
    ElementoVisualFicha(
      gabarito.titulo.toUpperCase(),
      caixa: const Rect.fromLTWH(0.25, 0.04, 0.5, 0.03),
      vermelho: true,
    ),
  ];
  final duas = gabarito.colunas.length == 2;
  for (var c = 0; c < gabarito.colunas.length; c++) {
    final x0 = duas ? (c == 0 ? 0.03 : 0.515) : 0.03;
    final x1 = duas ? (c == 0 ? 0.485 : 0.97) : 0.97;
    final larguraColuna = x1 - x0;
    final versoEsquerda = x0 + larguraColuna * 0.02;
    final versoLargura = larguraColuna * 0.90;
    final linhas = [for (final bloco in gabarito.colunas[c]) ...bloco.linhas];
    final passo = 0.72 / (linhas.length + 1);
    for (var i = 0; i < linhas.length; i++) {
      final linha = linhas[i];
      final topo = 0.20 + passo * (i + 1);
      for (final acorde in linha.acordes) {
        var x = versoEsquerda + acorde.posicao * versoLargura;
        for (final parte in acorde.texto.split(' ')) {
          elementos.add(
            ElementoVisualFicha(
              parte,
              caixa: Rect.fromLTWH(x, topo - passo * 0.42, 0.03, passo * 0.3),
              vermelho: vermelho,
            ),
          );
          x += 0.035;
        }
      }
      var deslocamento = 0;
      for (final palavra in linha.texto.split(' ')) {
        elementos.add(
          ElementoVisualFicha(
            palavra,
            caixa: Rect.fromLTWH(
              versoEsquerda + deslocamento / linha.texto.length * versoLargura,
              topo,
              palavra.length / linha.texto.length * versoLargura,
              passo * 0.34,
            ),
          ),
        );
        deslocamento += palavra.length + 1;
      }
    }
  }
  return elementos;
}

void main() {
  test('relatório agregado da sombra no conjunto dourado', () {
    final linhasRelatorio = <String>[];
    final dados = <String, Object?>{};
    var versos = 0, acordes = 0, acordesCertos = 0, posicaoCerta = 0;
    var caracteres = 0, errosCaracteres = 0, titulosCertos = 0, fichas = 0;
    final arquivos = Directory('assets/fichas_b64').listSync()
      ..sort((a, b) => a.path.compareTo(b.path));
    for (final arquivo in arquivos) {
      final nome = arquivo.path.split('/').last;
      if (!nome.endsWith('.json') || nome == 'manifest.json') continue;
      final slug = nome.replaceAll('.json', '');
      final gabarito = FichaDigital.fromJsonString(
        File(arquivo.path).readAsStringSync(),
      )!;
      final r = medirSombraLocal(
        elementos: _tokens(gabarito, !_acordePreto.contains(slug)),
        gabarito: gabarito,
        divisoria: gabarito.colunas.length == 2 ? 0.5 : null,
        colunaUnica: gabarito.colunas.length == 1,
      );
      final m = r.medicao;
      fichas++;
      versos += m.versosGabarito;
      acordes += m.acordesGabarito;
      acordesCertos += m.acordesCertos;
      posicaoCerta += m.acordesPosicaoCerta;
      caracteres += m.caracteresGabarito;
      errosCaracteres += m.errosCaracteres;
      if (m.tituloCerto) titulosCertos++;
      dados[slug] = r.toJson();
      linhasRelatorio.add(
        '| $slug | ${m.versosExatos}/${m.versosGabarito} | '
        '${m.acordesCertos}/${m.acordesGabarito} | '
        '${m.acordesPosicaoCerta}/${m.acordesGabarito} |',
      );
    }
    final hoje = DateTime.now().toIso8601String().substring(0, 10);
    final pasta = Directory(
      '/home/hatch/workspace/goals/shema-app-do-caminho-neocatecumenal/'
      'hidden_files/reconhecedor-local',
    )..createSync(recursive: true);
    File('${pasta.path}/sombra-$hoje.json').writeAsStringSync(
      const JsonEncoder.withIndent('  ').convert({
        'fichas': fichas,
        'titulosCertos': titulosCertos,
        'versos': versos,
        'caracteres': caracteres,
        'errosCaracteres': errosCaracteres,
        'acordes': acordes,
        'acordesCertos': acordesCertos,
        'acordesPosicaoCerta': posicaoCerta,
        'porFicha': dados,
      }),
    );
    File('${pasta.path}/sombra-$hoje.md').writeAsStringSync('''
# Reconhecedor local — modo sombra $hoje

Pipeline local (gramática + associação + posição) medido sobre as
$fichas fichas reais do conjunto dourado, com leitura perfeita
simulada a partir do gabarito aprovado (acorde partido nos
espaços, acorde preto nas 3 fichas em que ele é preto). Mede o
pipeline, não o ML Kit: a leitura de verdade só se mede no
aparelho, em sombra, sem trocar o padrão.

- Títulos certos: $titulosCertos/$fichas
- Versos: $versos, caracteres $caracteres, erros $errosCaracteres
- Acordes certos no verso certo: $acordesCertos/$acordes
- Acordes na posição certa (tolerância 0,04): $posicaoCerta/$acordes
  — o que falta é o teto de ancoragem 0,92 da análise pura em
  acorde no fim de verso longo, limitação conhecida e medida.

| ficha | versos exatos | acordes certos | posição certa |
|---|---|---|---|
${linhasRelatorio.join('\n')}

A IA/ponte continua o caminho principal; nada trocado. Faltam
pelo menos 15 fichas variadas para o critério de troca (30) e a
medição do ML Kit no aparelho em sombra.
''');
    // ignore: avoid_print
    print(
      'sombra: fichas=$fichas titulos=$titulosCertos versos=$versos '
      'acordes=$acordesCertos/$acordes posicao=$posicaoCerta/$acordes '
      'errosCaracteres=$errosCaracteres',
    );
    expect(fichas, 15);
  });
}
