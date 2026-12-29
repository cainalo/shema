import 'dart:io';
import 'dart:ui' show Rect;

import 'package:flutter_test/flutter_test.dart';
import 'package:shema/ficha_digital.dart';
import 'package:shema/ficha_sombra_local.dart';

/// Fichas do conjunto dourado em que o acorde é preto na
/// escaneada (só o título é vermelho) — medido em 2026-12-23.
const _acordePreto = {'a-marcha-e-dura', 'improperios', 'a-espada'};

/// Tokens como o ML Kit os entregaria se lesse perfeito:
/// geometria montada a partir da Digital aprovada (gabarito),
/// acorde partido nos espaços ("Fa maj 7" → 3 tokens) e
/// indicação S./A. colada no primeiro verso do bloco. Mede o
/// pipeline local (gramática + associação + posição) contra o
/// conteúdo real das 15 fichas; a leitura do ML Kit em si só
/// se mede no aparelho, em sombra.
List<ElementoVisualFicha> _tokensDoGabarito(
  FichaDigital gabarito, {
  required bool acordeVermelho,
  String Function(String acorde)? confundir,
}) {
  final elementos = <ElementoVisualFicha>[
    ElementoVisualFicha(
      gabarito.titulo.toUpperCase(),
      caixa: const Rect.fromLTWH(0.25, 0.04, 0.5, 0.03),
      vermelho: true,
    ),
  ];
  final duasColunas = gabarito.colunas.length == 2;
  for (var c = 0; c < gabarito.colunas.length; c++) {
    final x0 = duasColunas ? (c == 0 ? 0.03 : 0.515) : 0.03;
    final x1 = duasColunas ? (c == 0 ? 0.485 : 0.97) : 0.97;
    final larguraColuna = x1 - x0;
    final versoEsquerda = x0 + larguraColuna * 0.02;
    final versoLargura = larguraColuna * 0.90;
    final linhas = [
      for (final bloco in gabarito.colunas[c])
        for (var i = 0; i < bloco.linhas.length; i++) (bloco.linhas[i], null),
    ];
    final passo = 0.72 / (linhas.length + 1);
    for (var i = 0; i < linhas.length; i++) {
      final (linha, indicacao) = linhas[i];
      final topoVerso = 0.20 + passo * (i + 1);
      for (final acorde in linha.acordes) {
        final texto = confundir?.call(acorde.texto) ?? acorde.texto;
        var x = versoEsquerda + acorde.posicao * versoLargura;
        for (final parte in texto.split(' ')) {
          elementos.add(
            ElementoVisualFicha(
              parte,
              caixa: Rect.fromLTWH(
                x,
                topoVerso - passo * 0.42,
                0.03,
                passo * 0.3,
              ),
              vermelho: acordeVermelho,
            ),
          );
          x += 0.035;
        }
      }
      // Verso palavra a palavra, como o ML Kit entrega os
      // elementos; a indicação S./A. fica fora da simulação
      // (a análise já a separa, testado em outro lugar) para a
      // posição do acorde ser comparável à do gabarito.
      final palavras = linha.texto.split(' ');
      final totalCaracteres = linha.texto.length;
      var deslocamento = 0;
      for (final palavra in palavras) {
        final x = versoEsquerda + deslocamento / totalCaracteres * versoLargura;
        elementos.add(
          ElementoVisualFicha(
            palavra,
            caixa: Rect.fromLTWH(
              x,
              topoVerso,
              palavra.length / totalCaracteres * versoLargura,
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

Map<String, FichaDigital> _conjuntoDourado() {
  final fichas = <String, FichaDigital>{};
  for (final arquivo in Directory('assets/fichas_b64').listSync()) {
    final nome = arquivo.path.split('/').last;
    if (!nome.endsWith('.json') || nome == 'manifest.json') continue;
    final digital = FichaDigital.fromJsonString(
      File(arquivo.path).readAsStringSync(),
    );
    if (digital != null) {
      fichas[nome.replaceAll('.json', '')] = digital;
    }
  }
  return fichas;
}

void main() {
  final dourado = _conjuntoDourado();

  test('conjunto dourado tem as 15 fichas reais', () {
    expect(dourado.length, 15);
  });

  group('sombra sobre as fichas reais (leitura perfeita simulada)', () {
    for (final entrada in dourado.entries) {
      test(entrada.key, () {
        final gabarito = entrada.value;
        final resultado = medirSombraLocal(
          elementos: _tokensDoGabarito(
            gabarito,
            acordeVermelho: !_acordePreto.contains(entrada.key),
          ),
          gabarito: gabarito,
          divisoria: gabarito.colunas.length == 2 ? 0.5 : null,
          colunaUnica: gabarito.colunas.length == 1,
        );
        final m = resultado.medicao;
        final (versosGab, acordesGab) = achatarDigital(gabarito);
        final (versosLidos, acordesLidos) = achatarDigital(
          resultado.digitalLocal,
        );
        final detalhe =
            'gab versos=$versosGab\nlidos=$versosLidos\n'
            'gab acordes=${acordesGab.map((a) => '${a.verso}:${a.texto}@${a.posicao.toStringAsFixed(2)}').toList()}\n'
            'lidos acordes=${acordesLidos.map((a) => '${a.verso}:${a.texto}@${a.posicao.toStringAsFixed(2)}').toList()}\n'
            'revisoes=${resultado.revisoes}';
        expect(m.tituloCerto, isTrue, reason: 'título');
        expect(m.versosPerdidos, 0, reason: detalhe);
        expect(m.versosInventados, 0, reason: detalhe);
        expect(m.errosCaracteres, 0, reason: detalhe);
        expect(m.acordesCertos, m.acordesGabarito, reason: detalhe);
        // Posição: a análise pura ancora com teto 0,92 do verso;
        // acorde do gabarito além disso (fim de verso longo)
        // fica fora da tolerância de 0,04 — limitação conhecida
        // e medida, não escondida.
        expect(
          m.fracaoAcordesPosicaoCerta,
          greaterThanOrEqualTo(0.95),
          reason: 'acordes na posição certa',
        );
      });
    }
  });

  test('confusões de OCR nos acordes reais são recuperadas', () {
    String confundir(String acorde) => acorde
        .replaceAll('Mi-', 'M1-')
        .replaceAll('Sib', 'S1b')
        .replaceAll('Sol-', 'S0l-')
        .replaceAll('Do', 'D0');
    var acordes = 0;
    var certos = 0;
    var revisoes = 0;
    var correcoes = 0;
    for (final entrada in dourado.entries) {
      final gabarito = entrada.value;
      final resultado = medirSombraLocal(
        elementos: _tokensDoGabarito(
          gabarito,
          acordeVermelho: !_acordePreto.contains(entrada.key),
          confundir: confundir,
        ),
        gabarito: gabarito,
        divisoria: gabarito.colunas.length == 2 ? 0.5 : null,
        colunaUnica: gabarito.colunas.length == 1,
      );
      acordes += resultado.medicao.acordesGabarito;
      certos += resultado.medicao.acordesCertos;
      revisoes += resultado.revisoes.length;
      correcoes += resultado.correcoesAplicadas;
    }
    expect(acordes, 591);
    expect(certos, acordes, reason: 'gramática recupera a confusão');
    expect(correcoes, greaterThan(0));
    expect(revisoes, greaterThan(0), reason: 'correção marcada p/ revisão');
  });

  test('verso que começa com solfejo não vira faixa de acordes', () {
    final gabarito = FichaDigital(
      titulo: 'Teste',
      colunas: [
        [
          BlocoDigital(
            indicacao: 'S.',
            linhas: [
              LinhaDigital(texto: 'Sol nasce sobre a terra'),
              LinhaDigital(texto: 'La la la, cantai ao Senhor'),
            ],
          ),
        ],
      ],
    );
    final resultado = medirSombraLocal(
      elementos: _tokensDoGabarito(gabarito, acordeVermelho: false),
      gabarito: gabarito,
      colunaUnica: true,
    );
    expect(resultado.medicao.versosExatos, 2);
    expect(resultado.medicao.versosInventados, 0);
  });

  test('medição vira registro enxuto para acumular no aparelho', () {
    final gabarito = dourado.values.first;
    final resultado = medirSombraLocal(
      elementos: _tokensDoGabarito(gabarito, acordeVermelho: true),
      gabarito: gabarito,
      divisoria: gabarito.colunas.length == 2 ? 0.5 : null,
      colunaUnica: gabarito.colunas.length == 1,
    );
    final json = resultado.toJson();
    expect(json['acordesGabarito'], resultado.medicao.acordesGabarito);
    expect(json.containsKey('versos'), isFalse);
  });

  test('confiança baixa do OCR vira revisão sem texto de verso', () {
    final gabarito = FichaDigital(
      titulo: 'Teste',
      colunas: [
        [
          BlocoDigital(
            indicacao: 'S.',
            linhas: [
              LinhaDigital(texto: 'Cantai ao Senhor um canto novo'),
              LinhaDigital(texto: 'porque ele fez maravilhas'),
            ],
          ),
        ],
      ],
    );
    List<ElementoVisualFicha> comConfianca(double? confianca) => [
      for (final e in _tokensDoGabarito(gabarito, acordeVermelho: false))
        ElementoVisualFicha(
          e.texto,
          caixa: e.caixa,
          vermelho: e.vermelho,
          // Só uma palavra do primeiro verso vem incerta.
          confianca: e.texto == 'Senhor' ? confianca : 0.95,
        ),
    ];
    final incerto = medirSombraLocal(
      elementos: comConfianca(0.42),
      gabarito: gabarito,
      colunaUnica: true,
    );
    expect(incerto.tokensBaixaConfianca, 1);
    expect(incerto.faixasBaixaConfianca, 1);
    expect(incerto.revisoes.length, 1);
    expect(incerto.revisoes.single, contains('confiança baixa'));
    expect(incerto.revisoes.single, contains('0,42'));
    // O registro sobe pela ponte só com números: nada do verso.
    expect(incerto.revisoes.single, isNot(contains('Senhor')));
    expect(incerto.toJson()['tokensBaixaConfianca'], 1);
    expect(incerto.toJson()['faixasBaixaConfianca'], 1);

    final certo = medirSombraLocal(
      elementos: comConfianca(0.95),
      gabarito: gabarito,
      colunaUnica: true,
    );
    expect(certo.tokensBaixaConfianca, 0);
    expect(certo.faixasBaixaConfianca, 0);
    expect(certo.revisoes, isEmpty);

    // Sem confiança informada (leitura antiga), nada é marcado:
    // ausência de dado não vira revisão falsa.
    final semDado = medirSombraLocal(
      elementos: _tokensDoGabarito(gabarito, acordeVermelho: false),
      gabarito: gabarito,
      colunaUnica: true,
    );
    expect(semDado.tokensBaixaConfianca, 0);
    expect(semDado.revisoes, isEmpty);
  });

  test('acorde na última sílaba não é cortado para 0,92', () {
    // Caso real do conjunto dourado (A voz do meu amado): acorde
    // a 0,97 do verso caía para 0,92 pelo teto de ancoragem e
    // saía da tolerância de posição (0,04).
    final coluna = colunaDaRevisao(
      'Eis que ele vem saltando pelos montes [Mi] fim',
    );
    final acorde = coluna.single.linhas.single.acordes.single;
    expect(acorde.posicao, greaterThan(0.92));
  });
}
