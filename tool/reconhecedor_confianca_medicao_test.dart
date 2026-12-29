// Medição de robustez do reconhecedor local (2026-12-29):
// 1) confiança baixa marca a faixa do erro sem vazar verso;
// 2) tremida de posição (jitter) nos acordes não derruba a
//    associação ao verso/posição.
// Rodar: flutter test tool/reconhecedor_confianca_medicao_test.dart
// Simulação sobre as 15 fichas reais do conjunto dourado: mede
// o pipeline, não o ML Kit — a correlação confiança×erro de
// verdade só se mede no aparelho, em sombra.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Rect;

import 'package:flutter_test/flutter_test.dart';
import 'package:shema/ficha_digital.dart';
import 'package:shema/ficha_sombra_local.dart';

const _acordePreto = {'a-marcha-e-dura', 'improperios', 'a-espada'};

/// Tokens do gabarito com confiança e tremida controladas.
/// [corromper] recebe o índice global da palavra de verso e
/// devolve o texto lido errado, ou null para leitura certa;
/// palavra corrompida vem com confiança baixa, o resto alta.
/// [tremida] desloca o acorde em x (fração da ficha),
/// alternando o sinal a cada acorde.
({List<ElementoVisualFicha> elementos, int corrompidas}) _tokens(
  FichaDigital gabarito, {
  required bool vermelho,
  String? Function(int indicePalavra, String palavra)? corromper,
  double tremida = 0,
}) {
  final elementos = <ElementoVisualFicha>[
    ElementoVisualFicha(
      gabarito.titulo.toUpperCase(),
      caixa: const Rect.fromLTWH(0.25, 0.04, 0.5, 0.03),
      vermelho: true,
      confianca: 0.95,
    ),
  ];
  var corrompidas = 0;
  var indicePalavra = 0;
  var indiceAcorde = 0;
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
        final sinal = indiceAcorde.isEven ? 1 : -1;
        indiceAcorde++;
        var x = versoEsquerda + acorde.posicao * versoLargura + sinal * tremida;
        for (final parte in acorde.texto.split(' ')) {
          elementos.add(
            ElementoVisualFicha(
              parte,
              caixa: Rect.fromLTWH(x, topo - passo * 0.42, 0.03, passo * 0.3),
              vermelho: vermelho,
              confianca: 0.95,
            ),
          );
          x += 0.035;
        }
      }
      var deslocamento = 0;
      for (final palavra in linha.texto.split(' ')) {
        final errada = corromper?.call(indicePalavra, palavra);
        indicePalavra++;
        if (errada != null) corrompidas++;
        elementos.add(
          ElementoVisualFicha(
            errada ?? palavra,
            caixa: Rect.fromLTWH(
              versoEsquerda + deslocamento / linha.texto.length * versoLargura,
              topo,
              palavra.length / linha.texto.length * versoLargura,
              passo * 0.34,
            ),
            confianca: errada == null ? 0.95 : 0.45,
          ),
        );
        deslocamento += palavra.length + 1;
      }
    }
  }
  return (elementos: elementos, corrompidas: corrompidas);
}

String _semAcento(String palavra) => palavra
    .replaceAll(RegExp('[áàâã]'), 'a')
    .replaceAll(RegExp('[éèê]'), 'e')
    .replaceAll(RegExp('[íìî]'), 'i')
    .replaceAll(RegExp('[óòôõ]'), 'o')
    .replaceAll(RegExp('[úùû]'), 'u')
    .replaceAll('ç', 'c');

void main() {
  test('confiança baixa e tremida sobre o conjunto dourado', () {
    final fichas = <String, FichaDigital>{};
    for (final arquivo in Directory('assets/fichas_b64').listSync()) {
      final nome = arquivo.path.split('/').last;
      if (!nome.endsWith('.json') || nome == 'manifest.json') continue;
      final digital = FichaDigital.fromJsonString(
        File(arquivo.path).readAsStringSync(),
      );
      if (digital != null) fichas[nome.replaceAll('.json', '')] = digital;
    }
    expect(fichas.length, 15);

    ResultadoSombraLocal rodar(
      String slug,
      FichaDigital gabarito, {
      String? Function(int, String)? corromper,
      double tremida = 0,
    }) {
      final tokens = _tokens(
        gabarito,
        vermelho: !_acordePreto.contains(slug),
        corromper: corromper,
        tremida: tremida,
      );
      return medirSombraLocal(
        elementos: tokens.elementos,
        gabarito: gabarito,
        divisoria: gabarito.colunas.length == 2 ? 0.5 : null,
        colunaUnica: gabarito.colunas.length == 1,
      );
    }

    // Cenário A: leitura certa, confiança alta — revisão zero.
    var revisoesLimpo = 0;
    for (final e in fichas.entries) {
      revisoesLimpo += rodar(e.key, e.value).revisoes.length;
    }

    // Cenário B: 1 palavra em cada 10 perde o acento (ou troca
    // rn→m quando não há acento) e vem com confiança 0,45.
    var corrompidas = 0;
    var tokensMarcados = 0;
    var faixasMarcadas = 0;
    var errosCaracteres = 0;
    var caracteres = 0;
    for (final e in fichas.entries) {
      var contador = 0;
      final tokens = _tokens(
        e.value,
        vermelho: !_acordePreto.contains(e.key),
        corromper: (indice, palavra) {
          if (indice % 10 != 9 || palavra.length < 3) return null;
          contador++;
          final sem = _semAcento(palavra);
          if (sem != palavra) return sem;
          final rn = palavra.replaceAll('rn', 'm');
          if (rn != palavra) return rn;
          // Sem acento nem rn: OCR come a última letra.
          return palavra.substring(0, palavra.length - 1);
        },
      );
      corrompidas += contador;
      final r = medirSombraLocal(
        elementos: tokens.elementos,
        gabarito: e.value,
        divisoria: e.value.colunas.length == 2 ? 0.5 : null,
        colunaUnica: e.value.colunas.length == 1,
      );
      tokensMarcados += r.tokensBaixaConfianca;
      faixasMarcadas += r.faixasBaixaConfianca;
      errosCaracteres += r.medicao.errosCaracteres;
      caracteres += r.medicao.caracteresGabarito;
      // Nenhuma revisão carrega palavra do verso.
      for (final revisao in r.revisoes) {
        expect(revisao, startsWith('confiança baixa'));
      }
    }

    // Cenário C: tremida de ±0,01 da largura da ficha no acorde
    // (foto torta/caixa imprecisa) — posição tem de aguentar.
    var acordes = 0;
    var posicaoCertaTremida = 0;
    var certosTremida = 0;
    for (final e in fichas.entries) {
      final r = rodar(e.key, e.value, tremida: 0.01);
      acordes += r.medicao.acordesGabarito;
      certosTremida += r.medicao.acordesCertos;
      posicaoCertaTremida += r.medicao.acordesPosicaoCerta;
    }

    final hoje = DateTime.now().toIso8601String().substring(0, 10);
    final pasta = Directory(
      '/home/hatch/workspace/goals/shema-app-do-caminho-neocatecumenal/'
      'hidden_files/reconhecedor-local',
    )..createSync(recursive: true);
    final dados = {
      'fichas': fichas.length,
      'limiarConfianca': limiarConfiancaRevisaoSombra,
      'revisoesLeituraLimpaConfiancaAlta': revisoesLimpo,
      'palavrasCorrompidasSimuladas': corrompidas,
      'tokensBaixaConfiancaMarcados': tokensMarcados,
      'faixasBaixaConfiancaMarcadas': faixasMarcadas,
      'errosCaracteresSimulados': errosCaracteres,
      'caracteresGabarito': caracteres,
      'tremidaAcorde': 0.01,
      'acordesCertosComTremida': certosTremida,
      'acordesPosicaoCertaComTremida': posicaoCertaTremida,
      'acordesGabarito': acordes,
    };
    File('${pasta.path}/confianca-$hoje.json')
        .writeAsStringSync(const JsonEncoder.withIndent('  ').convert(dados));
    File('${pasta.path}/confianca-$hoje.md').writeAsStringSync('''
# Reconhecedor local — confiança e tremida $hoje

Simulação sobre as 15 fichas reais do conjunto dourado. Mede o
pipeline (revisão focada + associação), não o ML Kit: a
correlação confiança×erro de verdade só se mede no aparelho,
em sombra, sem trocar o padrão.

- Leitura certa com confiança alta: $revisoesLimpo revisão(ões)
  nas 15 fichas (revisão falsa tem de ser zero).
- Erro simulado de verso (1 palavra em 10 sem acento, confiança
  0,45): $corrompidas palavras corrompidas, $tokensMarcados
  token(s) marcados em $faixasMarcadas faixa(s) para revisão
  focada; $errosCaracteres erros de caractere em $caracteres.
  Nenhuma revisão carrega texto de verso (o registro sobe pela
  ponte só com números).
- Tremida de ±0,01 da largura da ficha na caixa do acorde:
  acordes certos no verso $certosTremida/$acordes, na posição
  certa (tolerância 0,04) $posicaoCertaTremida/$acordes.

A IA/ponte continua o caminho principal; nada trocado. Faltam
pelo menos 15 fichas variadas para o critério de troca (30) e a
medição do ML Kit no aparelho em sombra.
''');
    // ignore: avoid_print
    print('confianca: $dados');
    expect(revisoesLimpo, 0);
    expect(tokensMarcados, corrompidas);
    expect(faixasMarcadas, greaterThan(0));
    expect(certosTremida, acordes);
  });
}
