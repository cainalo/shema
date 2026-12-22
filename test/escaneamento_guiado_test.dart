import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shema/camera_ficha.dart';
import 'package:shema/ficha_canto.dart';

/// Quadro em pé já (girar90: false) com papel enchendo a moldura
/// da coluna e faixas de tinta como linhas de texto.
Uint8List quadroColuna({int papel = 240, bool tinta = true}) {
  const largura = 360;
  const altura = 640;
  final quadro = Uint8List(largura * altura);
  for (var y = 0; y < altura; y++) {
    for (var x = 0; x < largura; x++) {
      var valor = papel;
      if (tinta && y % 28 < 7 && x % 9 < 6) valor = 35;
      quadro[y * largura + x] = valor;
    }
  }
  return quadro;
}

LinhaFichaOcr linha(String texto, double x, double y, {double conf = 0.95}) =>
    LinhaFichaOcr(
      texto,
      caixa: Rect.fromLTWH(x, y, 0.34, 0.03),
      confianca: conf,
    );

/// Aproximação honesta: só as linhas daquela região, com
/// caixas locais do recorte (coluna enche a largura).
LeituraCapturaFicha leituraRegiao(EtapaGuiada etapa) => switch (etapa) {
  EtapaGuiada.cabecalho => LeituraCapturaFicha(
    linhas: [
      linha('CANTO DE EXEMPLO', 0.25, 0.30),
      linha('Mateus 1, 18ss', 0.35, 0.55),
    ],
    elementos: const [],
  ),
  EtapaGuiada.colunaEsquerda => LeituraCapturaFicha(
    linhas: [
      for (var i = 0; i < 8; i++)
        LinhaFichaOcr(
          'Verso esquerdo numero $i da ficha',
          caixa: Rect.fromLTWH(0.06, 0.06 + i * 0.11, 0.84, 0.05),
          confianca: 0.95,
        ),
    ],
    elementos: const [],
  ),
  EtapaGuiada.colunaDireita => LeituraCapturaFicha(
    linhas: [
      for (var i = 0; i < 8; i++)
        LinhaFichaOcr(
          'Verso direito numero $i da ficha',
          caixa: Rect.fromLTWH(0.06, 0.06 + i * 0.11, 0.84, 0.05),
          confianca: 0.95,
        ),
    ],
    elementos: const [],
  ),
  EtapaGuiada.fichaInteira => leituraInteira(),
};

LeituraCapturaFicha leituraInteira() => LeituraCapturaFicha(
  divisoria: 0.46,
  fimCabecalho: 0.12,
  linhas: [
    linha('CANTO DE EXEMPLO', 0.30, 0.03),
    linha('Mateus 1, 18ss', 0.38, 0.08),
    for (var i = 0; i < 8; i++)
      linha('Verso esquerdo numero $i da ficha', 0.05, 0.16 + i * 0.09),
    for (var i = 0; i < 8; i++)
      linha('Verso direito numero $i da ficha', 0.52, 0.16 + i * 0.09),
  ],
  elementos: [
    ElementoVisualFicha(
      'Mi-',
      caixa: const Rect.fromLTWH(0.06, 0.13, 0.05, 0.02),
      vermelho: true,
      confianca: 0.9,
    ),
  ],
);

void main() {
  test('analisador de região aprova coluna aproximada estável', () {
    final analisador = AnalisadorRegiao();
    QualidadeQuadro? qualidade;
    for (var i = 0; i < 8; i++) {
      qualidade = analisador.analisar(
        quadroColuna(),
        360,
        640,
        EtapaGuiada.colunaEsquerda,
        girar90: false,
      );
    }
    expect(qualidade!.pronto, isTrue);
    expect(qualidade.mensagem, 'Verde: toca para fotografar');
  });

  test('analisador de região pede luz e texto', () {
    final escuro = AnalisadorRegiao().analisar(
      quadroColuna(papel: 60),
      360,
      640,
      EtapaGuiada.colunaDireita,
      girar90: false,
    );
    expect(escuro.pronto, isFalse);
    final semTexto = AnalisadorRegiao().analisar(
      quadroColuna(tinta: false),
      360,
      640,
      EtapaGuiada.cabecalho,
      girar90: false,
    );
    expect(semTexto.mensagem, 'Enquadra o texto da região');
  });

  test('sessão coleta, funde, monta e indica clareza', () async {
    var chamadas = 0;
    final sessao = SessaoEscaneamentoFicha(
      tituloFallback: 'Canto de exemplo',
      lerCaptura: (etapa, bytes, cantos) async {
        chamadas++;
        if (etapa == EtapaGuiada.fichaInteira) return leituraInteira();
        // Aproximação confirma só as linhas da sua região.
        return leituraRegiao(etapa);
      },
    );
    final bytes = Uint8List(0);
    final d0 = await sessao.conferir(EtapaGuiada.fichaInteira, bytes, null);
    expect(d0.repetir, isFalse);
    expect(d0.parcial, isNotNull);
    for (final etapa in EtapaGuiada.values.skip(1)) {
      final decisao = await sessao.conferir(etapa, bytes, null);
      expect(decisao.repetir, isFalse, reason: etapa.rotulo);
      expect(decisao.clarezas[etapa], greaterThan(0.5));
    }
    expect(chamadas, 4);
    final resultado = sessao.resultadoFinal();
    expect(resultado.digital.titulo, 'CANTO DE EXEMPLO');
    expect(resultado.digital.totalVersos, 16);
    // Origem manda: esquerdo só na esquerda, direito só na direita.
    final esquerda = resultado.digital.colunas[0]
        .expand((b) => b.linhas)
        .map((l) => l.texto)
        .join(' ');
    final direita = resultado.digital.colunas[1]
        .expand((b) => b.linhas)
        .map((l) => l.texto)
        .join(' ');
    expect(esquerda, contains('esquerdo'));
    expect(esquerda, isNot(contains('direito')));
    expect(direita, contains('direito'));
    expect(direita, isNot(contains('esquerdo')));
    expect(resultado.transcricao, contains('Verso esquerdo'));
    expect(
      resultado.transcricao.indexOf('Verso esquerdo numero 7'),
      lessThan(resultado.transcricao.indexOf('Verso direito numero 0')),
    );
    expect(resultado.transcricao, isNot(contains('Mi-')));
  });

  test('captura contaminada é rejeitada e não vota', () async {
    final sessao = SessaoEscaneamentoFicha(
      tituloFallback: 'Canto de exemplo',
      lerCaptura: (etapa, bytes, cantos) async {
        if (etapa == EtapaGuiada.fichaInteira) return leituraInteira();
        // O bug do aparelho real: a aproximação devolve a ficha
        // inteira (título + as duas colunas) para qualquer etapa.
        return leituraInteira();
      },
    );
    final bytes = Uint8List(0);
    await sessao.conferir(EtapaGuiada.fichaInteira, bytes, null);
    final votosAntes = sessao.leituras.length;
    for (final etapa in EtapaGuiada.values.skip(1)) {
      final decisao = await sessao.conferir(etapa, bytes, null);
      expect(decisao.repetir, isTrue, reason: etapa.rotulo);
      expect(decisao.mensagem, contains('Aproxime'), reason: etapa.rotulo);
    }
    // Nenhum voto contaminado entrou na fusão.
    expect(sessao.leituras.length, votosAntes);
    // E o título montado continua sendo só o título.
    expect(sessao.montarDigital().titulo, 'CANTO DE EXEMPLO');
  });

  test('ficha inteira sem as duas colunas repassa', () async {
    final sessao = SessaoEscaneamentoFicha(
      tituloFallback: 'Canto',
      lerCaptura: (etapa, bytes, cantos) async => LeituraCapturaFicha(
        linhas: [linha('CANTO DE EXEMPLO', 0.3, 0.03)],
        elementos: const [],
      ),
    );
    final decisao = await sessao.conferir(
      EtapaGuiada.fichaInteira,
      Uint8List(0),
      null,
    );
    expect(decisao.repetir, isTrue);
    expect(sessao.leituras, isEmpty);
  });

  test('sessão pede repassar onde falta clareza', () async {
    final sessao = SessaoEscaneamentoFicha(
      tituloFallback: 'Canto',
      lerCaptura: (etapa, bytes, cantos) async => LeituraCapturaFicha(
        linhas: [linha('x9# borrado', 0.05, 0.2, conf: 0.2)],
        elementos: const [],
      ),
    );
    final decisao = await sessao.conferir(
      EtapaGuiada.colunaEsquerda,
      Uint8List(0),
      null,
    );
    expect(decisao.repetir, isTrue);
    expect(decisao.mensagem, isNotEmpty);
  });

  testWidgets('câmera guiada mostra etapas, clareza e montagem', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: CameraFichaScreen(
          previaTeste: Container(color: const Color(0xFF3A3428)),
          etapasGuiadas: EtapaGuiada.values,
          conferirEtapa: (etapa, bytes, cantos, {recorte}) async =>
              const DecisaoEtapa(repetir: false, mensagem: 'Guardei'),
          etapaTeste: EtapaGuiada.colunaEsquerda,
          clarezasTeste: const {
            EtapaGuiada.cabecalho: 0.92,
            EtapaGuiada.colunaEsquerda: 0.4,
          },
          recadoTeste: 'Aproxime da coluna esquerda',
          parcialTeste: const FichaDigital(
            titulo: 'CANTO DE EXEMPLO',
            colunas: [
              [
                BlocoDigital(
                  indicacao: 'S.',
                  linhas: [LinhaDigital(texto: 'Verso um da ficha')],
                ),
              ],
              [],
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('3/4 · Coluna esquerda'), findsOneWidget);
    expect(find.text('Título'), findsOneWidget);
    expect(find.text('Direita'), findsOneWidget);
    expect(find.text('Aproxime da coluna esquerda'), findsOneWidget);
    expect(find.text('Terminar aqui'), findsOneWidget);
  });

  test(
    'sem confiança do OCR e título garatujado, sessão ainda clareia',
    () async {
      // Aparelho real: ML Kit pode não informar confiança e o
      // título saiu colado, sem espaço. A sessão usa confiança
      // neutra, a concordância decide, e o nome do canto (do
      // catálogo) corrige o título garatujado.
      LinhaFichaOcr semConf(String texto, double x, double y) =>
          LinhaFichaOcr(texto, caixa: Rect.fromLTWH(x, y, 0.34, 0.03));
      final sessao = SessaoEscaneamentoFicha(
        tituloFallback: 'Canto de exemplo',
        lerCaptura: (etapa, bytes, cantos) async {
          if (etapa == EtapaGuiada.fichaInteira) {
            return LeituraCapturaFicha(
              divisoria: 0.46,
              fimCabecalho: 0.12,
              nitidez: 0.7,
              brilho: 0.6,
              linhas: [
                semConf('CANTODE EXEMPLO', 0.30, 0.03),
                semConf('Mateus 1, 18ss', 0.38, 0.08),
                semConf('23', 0.90, 0.03),
                for (var i = 0; i < 8; i++)
                  semConf(
                    'Verso esquerdo numero $i da ficha',
                    0.05,
                    0.16 + i * 0.09,
                  ),
                for (var i = 0; i < 8; i++)
                  semConf(
                    'Verso direito numero $i da ficha',
                    0.52,
                    0.16 + i * 0.09,
                  ),
              ],
              elementos: const [],
            );
          }
          final base = leituraRegiao(etapa);
          return LeituraCapturaFicha(
            nitidez: 0.7,
            brilho: 0.6,
            linhas: [
              for (final l in base.linhas)
                LinhaFichaOcr(
                  etapa == EtapaGuiada.cabecalho && l.texto.contains('CANTO')
                      ? 'CANTODE EXEMPLO'
                      : l.texto,
                  caixa: l.caixa,
                ),
            ],
            elementos: const [],
          );
        },
      );
      final bytes = Uint8List(0);
      expect(
        (await sessao.conferir(EtapaGuiada.fichaInteira, bytes, null)).repetir,
        isFalse,
      );
      for (final etapa in EtapaGuiada.values.skip(1)) {
        final decisao = await sessao.conferir(etapa, bytes, null);
        expect(
          decisao.repetir,
          isFalse,
          reason: '${etapa.rotulo}: ${decisao.mensagem}',
        );
      }
      expect(sessao.montarDigital().titulo, 'CANTO DE EXEMPLO');
      expect(sessao.diagnostico, isNotEmpty);
    },
  );
}
