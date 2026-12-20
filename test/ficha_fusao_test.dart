import 'package:flutter_test/flutter_test.dart';
import 'package:shema/ficha_fusao.dart';

final _agora = DateTime(2026, 12, 20, 6);

/// Leitura sintética: linhas espaçadas na vertical, x conforme
/// a região, como o OCR entregaria de uma captura guiada.
LeituraRegiao leitura(
  RegiaoFicha regiao,
  List<String> textos, {
  double confianca = 0.92,
  double nitidez = 0.9,
  double brilho = 0.62,
  List<AcordeLeitura> acordes = const [],
  double yInicio = 0.22,
  double yPasso = 0.094,
  bool aproximacao = false,
}) {
  final centroX = switch (regiao) {
    RegiaoFicha.cabecalho => 0.5,
    RegiaoFicha.colunaEsquerda => 0.25,
    RegiaoFicha.colunaDireita => 0.75,
    RegiaoFicha.fichaInteira => 0.5,
  };
  return LeituraRegiao(
    regiao: regiao,
    linhas: [
      for (var i = 0; i < textos.length; i++)
        LinhaLeitura(
          textos[i],
          confianca: confianca,
          caixa: CaixaNormalizada.deCentro(
            centroX: centroX,
            centroY: yInicio + i * yPasso,
          ),
        ),
    ],
    acordes: acordes,
    nitidez: nitidez,
    brilho: brilho,
    aproximacao: aproximacao,
    timestamp: _agora,
  );
}

ClarezaRegiao clareza(
  RegiaoFicha regiao,
  EstadoClareza estado, {
  int leituras = 2,
}) => ClarezaRegiao(
  regiao: regiao,
  pontuacao: switch (estado) {
    EstadoClareza.clara => 0.9,
    EstadoClareza.quase => 0.7,
    EstadoClareza.faltaClareza => 0.3,
  },
  estado: estado,
  motivo: 'motivo',
  acao: AcaoEscaneamento.nenhuma,
  totalLeituras: leituras,
);

void main() {
  group('normalização e semelhança pt-BR', () {
    test('acentos, caixa e pontuação não separam a mesma linha', () {
      expect(
        normalizarTextoComparacao('  Louvai o Senhor! '),
        normalizarTextoComparacao('louvai o senhor'),
      );
      expect(normalizarTextoComparacao('Coração, alma'), 'coracao alma');
      expect(semelhancaTextos('Louvai o Senhor!', 'louvai o senhor'), 1);
    });

    test('tropeço de OCR continua parecido; verso diferente, não', () {
      expect(
        semelhancaTextos(
          'Louvai o Senhor com alegria',
          'Louvai o Senor com alegria',
        ),
        greaterThan(0.8),
      );
      expect(
        semelhancaTextos(
          'Louvai o Senhor com alegria',
          'A terra inteira canta',
        ),
        lessThan(0.5),
      );
    });
  });

  group('acordes plausíveis', () {
    test('solfejo com e sem sufixo', () {
      for (final acorde in [
        'Mi-',
        'La-',
        'Do',
        'Si7',
        'Ré',
        'Sol',
        'Fá#',
        'Dó/Sol',
        'mi—',
      ]) {
        expect(ehAcordePlausivel(acorde), isTrue, reason: acorde);
      }
      for (final acorde in ['Xq9', 'Senhor', 'mim', '', 'H7']) {
        expect(ehAcordePlausivel(acorde), isFalse, reason: acorde);
      }
    });

    test('grafia canônica casa leituras do mesmo acorde', () {
      expect(normalizarAcordeComparacao('mi—'), 'Mi-');
      expect(normalizarAcordeComparacao('SI7'), 'Si7');
      expect(normalizarAcordeComparacao(' lá- '), 'Lá-');
    });
  });

  group('fusão por votação', () {
    test('concordância unânime aumenta a confiança fundida', () {
      final uma = fundirLeiturasRegiao(RegiaoFicha.colunaEsquerda, [
        leitura(RegiaoFicha.colunaEsquerda, [
          'Louvai o Senhor',
        ], confianca: 0.8),
      ]);
      final tres = fundirLeiturasRegiao(RegiaoFicha.colunaEsquerda, [
        for (var i = 0; i < 3; i++)
          leitura(RegiaoFicha.colunaEsquerda, [
            'Louvai o Senhor',
          ], confianca: 0.8),
      ]);
      expect(uma.linhas.single.confiancaFundida, closeTo(0.8, 0.001));
      expect(tres.linhas.single.confiancaFundida, greaterThan(0.9));
      expect(tres.linhas.single.concordancia, 1);
      expect(tres.linhas.single.divergente, isFalse);
    });

    test('maioria vence e divergência fica registrada', () {
      final fusao = fundirLeiturasRegiao(RegiaoFicha.colunaEsquerda, [
        leitura(RegiaoFicha.colunaEsquerda, [
          'Louvai o Senhor com alegria',
        ], confianca: 0.85),
        leitura(RegiaoFicha.colunaEsquerda, [
          'Louvai o Senhor com alegria',
        ], confianca: 0.9),
        leitura(RegiaoFicha.colunaEsquerda, [
          'Louvai o Senor com alegria',
        ], confianca: 0.7),
      ]);
      final linha = fusao.linhas.single;
      expect(linha.texto, 'Louvai o Senhor com alegria');
      expect(linha.concordancia, closeTo(2 / 3, 0.001));
      expect(linha.alternativas, ['Louvai o Senor com alegria']);
      expect(linha.divergente, isTrue);
      expect(fusao.divergencias.single.alternativas, linha.alternativas);
      expect(fusao.divergencias.single.caixa, isNotNull);
    });

    test('forma com acento vence a sem acento de confiança parecida', () {
      final fusao = fundirLeiturasRegiao(RegiaoFicha.colunaDireita, [
        leitura(RegiaoFicha.colunaDireita, [
          'Cantai de coração aberto',
        ], confianca: 0.86),
        leitura(RegiaoFicha.colunaDireita, [
          'Cantai de coracao aberto',
        ], confianca: 0.88),
      ]);
      expect(fusao.linhas.single.texto, 'Cantai de coração aberto');
      expect(fusao.linhas.single.concordancia, 1);
    });

    test('ruído de uma leitura só não vira verso', () {
      final fusao = fundirLeiturasRegiao(RegiaoFicha.colunaEsquerda, [
        leitura(RegiaoFicha.colunaEsquerda, [
          'Verso de verdade aqui',
          'xyzzy plugh',
        ], confianca: 0.9),
        leitura(RegiaoFicha.colunaEsquerda, [
          'Verso de verdade aqui',
        ], confianca: 0.9),
        leitura(RegiaoFicha.colunaEsquerda, [
          'Verso de verdade aqui',
        ], confianca: 0.9),
      ]);
      // A linha de ruído tinha confiança alta na leitura dela;
      // com confiança baixa ela some (caso abaixo).
      expect(
        fusao.linhas.map((l) => l.texto),
        contains('Verso de verdade aqui'),
      );

      final comRuidoFraco = fundirLeiturasRegiao(RegiaoFicha.colunaEsquerda, [
        LeituraRegiao(
          regiao: RegiaoFicha.colunaEsquerda,
          linhas: const [
            LinhaLeitura('Verso de verdade aqui', confianca: 0.9),
            LinhaLeitura('xyzzy plugh', confianca: 0.4),
          ],
          timestamp: _agora,
        ),
        leitura(RegiaoFicha.colunaEsquerda, ['Verso de verdade aqui']),
        leitura(RegiaoFicha.colunaEsquerda, ['Verso de verdade aqui']),
      ]);
      expect(comRuidoFraco.linhas.map((l) => l.texto), [
        'Verso de verdade aqui',
      ]);
    });

    test('refrão repetido continua sendo duas linhas', () {
      final fusao = fundirLeiturasRegiao(RegiaoFicha.colunaEsquerda, [
        leitura(RegiaoFicha.colunaEsquerda, [
          'Aleluia, aleluia',
          'Aleluia, aleluia',
        ], yPasso: 0.3),
        leitura(RegiaoFicha.colunaEsquerda, [
          'Aleluia, aleluia',
          'Aleluia, aleluia',
        ], yPasso: 0.3),
      ]);
      expect(fusao.linhas, hasLength(2));
      expect(fusao.linhas.every((l) => l.concordancia == 1), isTrue);
    });

    test('acordes fundem por grafia e posição', () {
      LeituraRegiao comAcordes(String mi) => leitura(
        RegiaoFicha.colunaEsquerda,
        ['Louvai o Senhor'],
        acordes: [
          AcordeLeitura(mi, confianca: 0.9, posicao: 0),
          const AcordeLeitura('Si7', confianca: 0.88, posicao: 0.6),
        ],
      );
      final fusao = fundirLeiturasRegiao(RegiaoFicha.colunaEsquerda, [
        comAcordes('Mi-'),
        comAcordes('mi—'),
      ]);
      expect(fusao.acordes.map((a) => a.texto), ['Mi-', 'Si7']);
      expect(fusao.acordes.first.concordancia, 1);
      expect(fusao.acordes.first.plausivel, isTrue);
    });

    test('leitura de outra região é erro de quem chama', () {
      expect(
        () => fundirLeiturasRegiao(RegiaoFicha.cabecalho, [
          leitura(RegiaoFicha.colunaEsquerda, ['Verso']),
        ]),
        throwsArgumentError,
      );
    });
  });

  group('clareza por região', () {
    test('sem leitura: falta clareza e pede aproximar', () {
      final resultado = avaliarClarezaRegiao(
        RegiaoFicha.colunaEsquerda,
        const [],
      );
      expect(resultado.estado, EstadoClareza.faltaClareza);
      expect(resultado.pontuacao, 0);
      expect(resultado.motivo, 'Aproxime da coluna esquerda');
      expect(resultado.acao, AcaoEscaneamento.aproximar);
    });

    test('duas leituras boas e concordantes: clara', () {
      final versos = [
        for (var i = 0; i < 8; i++) 'Verso número ${'abcdefgh'[i]} da coluna',
      ];
      final resultado = avaliarClarezaRegiao(RegiaoFicha.colunaDireita, [
        leitura(RegiaoFicha.colunaDireita, versos, aproximacao: true),
        leitura(RegiaoFicha.colunaDireita, versos, aproximacao: true),
      ]);
      expect(resultado.estado, EstadoClareza.clara);
      expect(resultado.acao, AcaoEscaneamento.nenhuma);
      expect(resultado.pontuacao, greaterThan(0.85));
    });

    test('uma leitura só, mesmo boa, fica em quase', () {
      final versos = [
        for (var i = 0; i < 8; i++) 'Verso número ${'abcdefgh'[i]} da coluna',
      ];
      final resultado = avaliarClarezaRegiao(RegiaoFicha.colunaEsquerda, [
        leitura(
          RegiaoFicha.colunaEsquerda,
          versos,
          confianca: 0.85,
          aproximacao: true,
        ),
      ]);
      expect(resultado.estado, EstadoClareza.quase);
    });

    test('escuro pede mais luz; borrado pede passar devagar', () {
      final versos = [
        for (var i = 0; i < 8; i++) 'Verso número ${'abcdefgh'[i]} da coluna',
      ];
      final escura = avaliarClarezaRegiao(RegiaoFicha.colunaEsquerda, [
        leitura(
          RegiaoFicha.colunaEsquerda,
          versos,
          brilho: 0.15,
          confianca: 0.6,
          aproximacao: true,
        ),
        leitura(
          RegiaoFicha.colunaEsquerda,
          versos,
          brilho: 0.18,
          confianca: 0.62,
          aproximacao: true,
        ),
      ]);
      expect(escura.motivo, 'Mais luz aqui');
      expect(escura.acao, AcaoEscaneamento.maisLuz);

      final borrada = avaliarClarezaRegiao(RegiaoFicha.colunaEsquerda, [
        leitura(
          RegiaoFicha.colunaEsquerda,
          versos,
          nitidez: 0.3,
          confianca: 0.7,
          aproximacao: true,
        ),
        leitura(
          RegiaoFicha.colunaEsquerda,
          versos,
          nitidez: 0.35,
          confianca: 0.72,
          aproximacao: true,
        ),
      ]);
      expect(borrada.motivo, 'Passe de novo devagar');
      expect(borrada.acao, AcaoEscaneamento.passarDeNovoDevagar);
      expect(borrada.estado, isNot(EstadoClareza.clara));
    });

    test('cobertura curta pede enquadrar a região inteira', () {
      final resultado = avaliarClarezaRegiao(RegiaoFicha.colunaDireita, [
        leitura(RegiaoFicha.colunaDireita, [
          'Um verso só aqui',
          'Outro verso aqui',
        ], aproximacao: true),
        leitura(RegiaoFicha.colunaDireita, [
          'Um verso só aqui',
          'Outro verso aqui',
        ], aproximacao: true),
      ]);
      expect(resultado.acao, AcaoEscaneamento.enquadrar);
      expect(resultado.motivo, 'Enquadre a coluna direita inteira');
    });
  });

  group('clareza honesta (regressão do aparelho)', () {
    // Texto sintético, sem letra de canto: frases distintas o
    // bastante para a fusão não casar uma com a outra.
    const colunaA = [
      'Rio calmo atravessa a planície verde',
      'Pedra firme sustenta a ponte antiga',
      'Vento leve balança as folhas do quintal',
      'Barco pequeno cruza o lago tranquilo',
      'Trilha estreita sobe a colina alta',
      'Fonte clara corre entre as pedras',
      'Campo aberto recebe a chuva mansa',
      'Estrada longa corta o vale seco',
    ];
    const colunaB = [
      'Torre alta vigia a praça central',
      'Janela aberta mostra o jardim florido',
      'Sino distante marca a hora calma',
      'Mercado cheio vende fruta madura',
      'Ponte de madeira liga as margens',
      'Farol aceso guia quem navega',
      'Quintal grande guarda a mangueira velha',
      'Rua quieta termina na capela branca',
    ];

    test('excesso de linhas não clareia: contaminação não é cobertura', () {
      // 15 linhas fundidas para 8 esperadas (> 1,8x): teto 0,50.
      final muitas = [...colunaA, ...colunaB.take(7)];
      final resultado = avaliarClarezaRegiao(RegiaoFicha.colunaEsquerda, [
        leitura(
          RegiaoFicha.colunaEsquerda,
          muitas,
          yInicio: 0.08,
          yPasso: 0.055,
          aproximacao: true,
        ),
        leitura(
          RegiaoFicha.colunaEsquerda,
          muitas,
          yInicio: 0.08,
          yPasso: 0.055,
          aproximacao: true,
        ),
      ], linhasEsperadas: 8);
      expect(resultado.estado, isNot(EstadoClareza.clara));
      expect(resultado.pontuacao, lessThanOrEqualTo(0.50));
      expect(resultado.motivo, 'Apareceu texto demais: aproxime mais');
      expect(resultado.acao, AcaoEscaneamento.aproximar);

      // 12 para 8 esperadas (> 1,4x, sem passar de 1,8x): teto 0,68.
      final algumas = [...colunaA, ...colunaB.take(4)];
      final intermediario = avaliarClarezaRegiao(RegiaoFicha.colunaEsquerda, [
        leitura(
          RegiaoFicha.colunaEsquerda,
          algumas,
          yInicio: 0.08,
          yPasso: 0.07,
          aproximacao: true,
        ),
        leitura(
          RegiaoFicha.colunaEsquerda,
          algumas,
          yInicio: 0.08,
          yPasso: 0.07,
          aproximacao: true,
        ),
      ], linhasEsperadas: 8);
      expect(intermediario.estado, isNot(EstadoClareza.clara));
      expect(intermediario.pontuacao, lessThanOrEqualTo(0.68));
      expect(intermediario.motivo, 'Apareceu texto demais: aproxime mais');
    });

    test('cabeçalho com versos infiltrados não clareia', () {
      final misturado = [
        'TÍTULO SINTÉTICO',
        'Sl 1, 1',
        'verso infiltrado começa em minúscula',
        'outro verso infiltrado também minúsculo',
      ];
      final resultado = avaliarClarezaRegiao(RegiaoFicha.cabecalho, [
        leitura(
          RegiaoFicha.cabecalho,
          misturado,
          yInicio: 0.06,
          yPasso: 0.05,
          aproximacao: true,
        ),
        leitura(
          RegiaoFicha.cabecalho,
          misturado,
          yInicio: 0.06,
          yPasso: 0.05,
          aproximacao: true,
        ),
      ], linhasEsperadas: 2);
      expect(resultado.estado, isNot(EstadoClareza.clara));
      expect(resultado.pontuacao, lessThanOrEqualTo(0.55));
      expect(resultado.motivo, 'Aproxime só do título, sem os versos');
      expect(resultado.acao, AcaoEscaneamento.aproximar);

      // Marcador S./A. sozinho já invalida, mesmo sem excesso.
      final comMarcador = ['TÍTULO SINTÉTICO', 'S. verso infiltrado aqui'];
      final marcador = avaliarClarezaRegiao(RegiaoFicha.cabecalho, [
        leitura(
          RegiaoFicha.cabecalho,
          comMarcador,
          yInicio: 0.06,
          yPasso: 0.05,
          aproximacao: true,
        ),
        leitura(
          RegiaoFicha.cabecalho,
          comMarcador,
          yInicio: 0.06,
          yPasso: 0.05,
          aproximacao: true,
        ),
      ], linhasEsperadas: 2);
      expect(marcador.estado, isNot(EstadoClareza.clara));
      expect(marcador.pontuacao, lessThanOrEqualTo(0.55));
      expect(marcador.motivo, 'Aproxime só do título, sem os versos');

      // Cabeçalho bom: título + referência curta ("Sl 1, 1" tem
      // 2 letras e não é fragmento) com aproximação clareia.
      final bom = ['TÍTULO SINTÉTICO', 'Sl 1, 1'];
      final cabecalhoBom = avaliarClarezaRegiao(RegiaoFicha.cabecalho, [
        leitura(
          RegiaoFicha.cabecalho,
          bom,
          yInicio: 0.06,
          yPasso: 0.05,
          aproximacao: true,
        ),
        leitura(
          RegiaoFicha.cabecalho,
          bom,
          yInicio: 0.06,
          yPasso: 0.05,
          aproximacao: true,
        ),
      ], linhasEsperadas: 2);
      expect(cabecalhoBom.linhasUteis, 2);
      expect(cabecalhoBom.estado, EstadoClareza.clara);
    });

    test('sem aproximação não clareia; com aproximação + ficha inteira, '
        'clareia', () {
      // Só votos derivados da ficha inteira (aproximacao=false,
      // o padrão): por mais nítidos, no máximo "quase".
      final derivada = leitura(RegiaoFicha.colunaDireita, colunaB);
      expect(derivada.aproximacao, isFalse);
      final semAproximacao = avaliarClarezaRegiao(RegiaoFicha.colunaDireita, [
        derivada,
        leitura(RegiaoFicha.colunaDireita, colunaB),
      ], linhasEsperadas: 8);
      expect(semAproximacao.estado, EstadoClareza.quase);
      expect(semAproximacao.pontuacao, lessThan(0.82));
      expect(semAproximacao.motivo, 'Aproxime da coluna direita');
      expect(semAproximacao.acao, AcaoEscaneamento.aproximar);

      // Um voto derivado + uma captura aproximada boa: clara.
      final comAproximacao = avaliarClarezaRegiao(RegiaoFicha.colunaDireita, [
        derivada,
        leitura(RegiaoFicha.colunaDireita, colunaB, aproximacao: true),
      ], linhasEsperadas: 8);
      expect(comAproximacao.estado, EstadoClareza.clara);
      expect(comAproximacao.pontuacao, greaterThanOrEqualTo(0.82));
      expect(comAproximacao.acao, AcaoEscaneamento.nenhuma);
    });

    test('ficha inteira é isenta de aproximação', () {
      final inteira = [...colunaA, ...colunaB];
      final resultado = avaliarClarezaRegiao(RegiaoFicha.fichaInteira, [
        leitura(
          RegiaoFicha.fichaInteira,
          inteira,
          yInicio: 0.05,
          yPasso: 0.055,
        ),
        leitura(
          RegiaoFicha.fichaInteira,
          inteira,
          yInicio: 0.05,
          yPasso: 0.055,
        ),
      ], linhasEsperadas: 16);
      expect(resultado.estado, EstadoClareza.clara);
    });

    test('colunas espelhadas não clareiam; refrão pouco repetido, sim', () {
      List<LeituraRegiao> leiturasColunas(List<String> direita) => [
        leitura(RegiaoFicha.colunaEsquerda, colunaA, aproximacao: true),
        leitura(RegiaoFicha.colunaEsquerda, colunaA, aproximacao: true),
        leitura(RegiaoFicha.colunaDireita, direita, aproximacao: true),
        leitura(RegiaoFicha.colunaDireita, direita, aproximacao: true),
      ];
      const esperadas = {
        RegiaoFicha.colunaEsquerda: 8,
        RegiaoFicha.colunaDireita: 8,
      };

      // Direita é cópia da esquerda: contaminação total.
      final espelhadas = avaliarClarezas(
        leiturasColunas(colunaA),
        linhasEsperadas: esperadas,
      );
      for (final regiao in const [
        RegiaoFicha.colunaEsquerda,
        RegiaoFicha.colunaDireita,
      ]) {
        expect(
          espelhadas[regiao]!.estado,
          isNot(EstadoClareza.clara),
          reason: regiao.rotulo,
        );
        expect(espelhadas[regiao]!.pontuacao, lessThanOrEqualTo(0.55));
        expect(
          espelhadas[regiao]!.motivo,
          'As colunas se misturaram: passe uma de cada vez',
        );
      }

      // Uma linha compartilhada em 8 (refrão) não segura ninguém.
      final comRefrao = avaliarClarezas(
        leiturasColunas([colunaA.first, ...colunaB.skip(1)]),
        linhasEsperadas: esperadas,
      );
      expect(
        comRefrao[RegiaoFicha.colunaEsquerda]!.estado,
        EstadoClareza.clara,
      );
      expect(comRefrao[RegiaoFicha.colunaDireita]!.estado, EstadoClareza.clara);
    });

    test('fragmentos não inflam cobertura e seguram a região', () {
      final quebrada = [...colunaA.take(5), 'a', 'b.', '—'];
      final resultado = avaliarClarezaRegiao(RegiaoFicha.colunaEsquerda, [
        leitura(RegiaoFicha.colunaEsquerda, quebrada, aproximacao: true),
        leitura(RegiaoFicha.colunaEsquerda, quebrada, aproximacao: true),
      ], linhasEsperadas: 8);
      expect(resultado.linhasUteis, 5);
      expect(resultado.cobertura, lessThan(0.65));
      expect(resultado.estado, isNot(EstadoClareza.clara));
      expect(resultado.pontuacao, lessThanOrEqualTo(0.55));
      expect(resultado.motivo, 'Texto quebrado: passe de novo devagar');
      expect(resultado.acao, AcaoEscaneamento.passarDeNovoDevagar);
    });

    test('linhas suspeitas em proporção alta seguram a região', () {
      final estranha = [...colunaA.take(6), 'bcdfg hjklmnp', 'qrstv wxzbcdf'];
      final resultado = avaliarClarezaRegiao(RegiaoFicha.colunaEsquerda, [
        leitura(RegiaoFicha.colunaEsquerda, estranha, aproximacao: true),
        leitura(RegiaoFicha.colunaEsquerda, estranha, aproximacao: true),
      ], linhasEsperadas: 8);
      expect(resultado.estado, isNot(EstadoClareza.clara));
      expect(resultado.pontuacao, lessThanOrEqualTo(0.60));
      expect(resultado.motivo, 'Texto estranho: passe de novo devagar');
    });
  });

  group('plano de escaneamento', () {
    test('ordem guiada: cabeçalho, esquerda, direita', () {
      var plano = planejarEscaneamento({
        for (final regiao in RegiaoFicha.values)
          regiao: clareza(regiao, EstadoClareza.faltaClareza, leituras: 0),
      });
      expect(plano.proximaRegiao, RegiaoFicha.cabecalho);
      expect(plano.podeMontar, isFalse);
      expect(plano.regioesRepassar, isEmpty);

      plano = planejarEscaneamento({
        RegiaoFicha.cabecalho: clareza(
          RegiaoFicha.cabecalho,
          EstadoClareza.clara,
        ),
        RegiaoFicha.colunaEsquerda: clareza(
          RegiaoFicha.colunaEsquerda,
          EstadoClareza.quase,
        ),
        RegiaoFicha.colunaDireita: clareza(
          RegiaoFicha.colunaDireita,
          EstadoClareza.faltaClareza,
          leituras: 0,
        ),
      });
      expect(plano.proximaRegiao, RegiaoFicha.colunaEsquerda);
      expect(plano.regioesPendentes, [
        RegiaoFicha.colunaEsquerda,
        RegiaoFicha.colunaDireita,
      ]);
      // Só a esquerda já foi tentada: ela repassa, a direita falta.
      expect(plano.regioesRepassar, [RegiaoFicha.colunaEsquerda]);
    });

    test('nunca pede repassar região já clara; tudo claro monta', () {
      final plano = planejarEscaneamento({
        RegiaoFicha.cabecalho: clareza(
          RegiaoFicha.cabecalho,
          EstadoClareza.clara,
        ),
        RegiaoFicha.colunaEsquerda: clareza(
          RegiaoFicha.colunaEsquerda,
          EstadoClareza.clara,
        ),
        RegiaoFicha.colunaDireita: clareza(
          RegiaoFicha.colunaDireita,
          EstadoClareza.clara,
        ),
      });
      expect(plano.podeMontar, isTrue);
      expect(plano.proximaRegiao, isNull);
      expect(plano.regioesPendentes, isEmpty);
      expect(plano.regioesRepassar, isEmpty);
      expect(plano.regioesClaras, hasLength(3));
    });

    test('ficha inteira clara substitui as três regiões', () {
      final plano = planejarEscaneamento({
        RegiaoFicha.fichaInteira: clareza(
          RegiaoFicha.fichaInteira,
          EstadoClareza.clara,
        ),
        RegiaoFicha.cabecalho: clareza(
          RegiaoFicha.cabecalho,
          EstadoClareza.faltaClareza,
          leituras: 0,
        ),
      });
      expect(plano.podeMontar, isTrue);
      expect(plano.proximaRegiao, isNull);
    });

    test('permitirQuase libera montar com regiões quase', () {
      final clarezas = {
        RegiaoFicha.cabecalho: clareza(
          RegiaoFicha.cabecalho,
          EstadoClareza.quase,
        ),
        RegiaoFicha.colunaEsquerda: clareza(
          RegiaoFicha.colunaEsquerda,
          EstadoClareza.quase,
        ),
        RegiaoFicha.colunaDireita: clareza(
          RegiaoFicha.colunaDireita,
          EstadoClareza.quase,
        ),
      };
      expect(planejarEscaneamento(clarezas).podeMontar, isFalse);
      expect(
        planejarEscaneamento(clarezas, permitirQuase: true).podeMontar,
        isTrue,
      );
    });
  });

  group('conferência estrutural', () {
    test('ficha completa passa: título, referência, colunas, acordes', () {
      final conferencia = conferirEstruturaFicha({
        RegiaoFicha.cabecalho: const ResultadoFusaoRegiao(
          regiao: RegiaoFicha.cabecalho,
          totalLeituras: 2,
          linhas: [
            LinhaConsensual(
              texto: 'LOUVAI O SENHOR',
              confiancaFundida: 0.95,
              concordancia: 1,
              leiturasSuporte: 2,
              totalLeituras: 2,
            ),
            LinhaConsensual(
              texto: 'Sl 148, 1-2',
              confiancaFundida: 0.9,
              concordancia: 1,
              leiturasSuporte: 2,
              totalLeituras: 2,
            ),
          ],
        ),
        RegiaoFicha.colunaEsquerda: const ResultadoFusaoRegiao(
          regiao: RegiaoFicha.colunaEsquerda,
          totalLeituras: 2,
          linhas: [
            LinhaConsensual(
              texto: 'Louvai o Senhor dos céus',
              confiancaFundida: 0.95,
              concordancia: 1,
              leiturasSuporte: 2,
              totalLeituras: 2,
            ),
            LinhaConsensual(
              texto: 'Louvai nas alturas',
              confiancaFundida: 0.94,
              concordancia: 1,
              leiturasSuporte: 2,
              totalLeituras: 2,
            ),
            LinhaConsensual(
              texto: 'Louvai todos os anjos',
              confiancaFundida: 0.93,
              concordancia: 1,
              leiturasSuporte: 2,
              totalLeituras: 2,
            ),
          ],
          acordes: [
            AcordeConsensual(
              texto: 'Mi-',
              confiancaFundida: 0.9,
              concordancia: 1,
              leiturasSuporte: 2,
              totalLeituras: 2,
            ),
            AcordeConsensual(
              texto: 'Si7',
              confiancaFundida: 0.9,
              concordancia: 1,
              leiturasSuporte: 2,
              totalLeituras: 2,
            ),
          ],
        ),
        RegiaoFicha.colunaDireita: const ResultadoFusaoRegiao(
          regiao: RegiaoFicha.colunaDireita,
          totalLeituras: 2,
          linhas: [
            LinhaConsensual(
              texto: 'Sol e lua louvai',
              confiancaFundida: 0.95,
              concordancia: 1,
              leiturasSuporte: 2,
              totalLeituras: 2,
            ),
            LinhaConsensual(
              texto: 'Estrelas de luz louvai',
              confiancaFundida: 0.94,
              concordancia: 1,
              leiturasSuporte: 2,
              totalLeituras: 2,
            ),
            LinhaConsensual(
              texto: 'Céus dos céus louvai',
              confiancaFundida: 0.93,
              concordancia: 1,
              leiturasSuporte: 2,
              totalLeituras: 2,
            ),
          ],
          acordes: [
            AcordeConsensual(
              texto: 'La-',
              confiancaFundida: 0.9,
              concordancia: 1,
              leiturasSuporte: 2,
              totalLeituras: 2,
            ),
            AcordeConsensual(
              texto: 'Do',
              confiancaFundida: 0.9,
              concordancia: 1,
              leiturasSuporte: 2,
              totalLeituras: 2,
            ),
          ],
        ),
      });
      expect(conferencia.titulo, 'LOUVAI O SENHOR');
      expect(conferencia.referencia, 'Sl 148, 1-2');
      expect(conferencia.versosColunaEsquerda, 3);
      expect(conferencia.versosColunaDireita, 3);
      expect(conferencia.acordesPlausiveis, 4);
      expect(conferencia.acordesImplausiveis, 0);
      expect(conferencia.problemas, isEmpty);
      expect(conferencia.estruturalmenteOk, isTrue);
    });

    test('problemas vêm com região, posição e gravidade', () {
      LinhaConsensual linha(String texto, double confianca, double y) =>
          LinhaConsensual(
            texto: texto,
            confiancaFundida: confianca,
            concordancia: 1,
            leiturasSuporte: 1,
            totalLeituras: 1,
            caixa: CaixaNormalizada.deCentro(centroX: 0.25, centroY: y),
          );
      final conferencia = conferirEstruturaFicha({
        // Cabeçalho só com referência: falta o título.
        RegiaoFicha.cabecalho: const ResultadoFusaoRegiao(
          regiao: RegiaoFicha.cabecalho,
          totalLeituras: 1,
          linhas: [
            LinhaConsensual(
              texto: 'Sl 148, 1-2',
              confiancaFundida: 0.9,
              concordancia: 1,
              leiturasSuporte: 1,
              totalLeituras: 1,
            ),
          ],
        ),
        RegiaoFicha.colunaEsquerda: ResultadoFusaoRegiao(
          regiao: RegiaoFicha.colunaEsquerda,
          totalLeituras: 1,
          linhas: [
            linha('Cantai ao Senhor sempre', 0.9, 0.25),
            linha('Cantai ao Senhor sempre', 0.9, 0.33),
            linha('Cantai ao Sen-', 0.9, 0.41),
            linha('### @@ \$\$ verso', 0.9, 0.49),
            linha('Verso mal lido aqui', 0.3, 0.57),
          ],
          acordes: const [
            AcordeConsensual(
              texto: 'Xq9',
              confiancaFundida: 0.6,
              concordancia: 1,
              leiturasSuporte: 1,
              totalLeituras: 1,
            ),
          ],
        ),
        // Coluna direita vazia.
        RegiaoFicha.colunaDireita: const ResultadoFusaoRegiao(
          regiao: RegiaoFicha.colunaDireita,
          totalLeituras: 1,
        ),
      });
      final tipos = conferencia.problemas.map((p) => p.tipo).toSet();
      expect(
        tipos,
        containsAll(<TipoProblemaFicha>{
          TipoProblemaFicha.tituloAusente,
          TipoProblemaFicha.colunaVazia,
          TipoProblemaFicha.acordeImplausivel,
          TipoProblemaFicha.versoDuplicado,
          TipoProblemaFicha.versoQuebrado,
          TipoProblemaFicha.linhaSuspeita,
          TipoProblemaFicha.confiancaBaixa,
        }),
      );
      expect(conferencia.estruturalmenteOk, isFalse);
      expect(conferencia.temReferencia, isTrue);
      final suspeita = conferencia.linhasSuspeitas.first;
      expect(suspeita.regiao, RegiaoFicha.colunaEsquerda);
      expect(suspeita.caixa, isNotNull);
      expect(suspeita.indiceLinha, isNotNull);
    });
  });

  group('ficha sintética de duas colunas, divergindo e convergindo', () {
    const esquerda = [
      'Louvai o Senhor com alegria',
      'Cantai um cântico novo',
      'A terra inteira o aclame',
      'Com harpa e com trombeta',
      'Os rios batam palmas',
      'Os montes cantem juntos',
      'Diante do Senhor que vem',
      'Ele julga com justiça',
    ];
    const direita = [
      'Sol e lua o louvem',
      'Estrelas de luz o louvem',
      'Céus dos céus o louvem',
      'Águas sobre os céus',
      'Fogo e granizo o louvem',
      'Neve e neblina o louvem',
      'Vento forte o louve',
      'Montes e colinas o louvem',
    ];
    List<LeituraRegiao> rodada({required bool comErros}) => [
      leitura(
        RegiaoFicha.cabecalho,
        ['LOUVAI O SENHOR', 'Sl 148, 1-2'],
        confianca: 0.9,
        yInicio: 0.06,
        yPasso: 0.05,
        aproximacao: true,
      ),
      leitura(
        RegiaoFicha.colunaEsquerda,
        comErros
            ? [
                'Louvai o Senor com alegria',
                'Cantai um cantico novo',
                ...esquerda.skip(2),
              ]
            : esquerda,
        confianca: comErros ? 0.78 : 0.92,
        aproximacao: true,
        acordes: const [
          AcordeLeitura('Mi-', confianca: 0.9, posicao: 0),
          AcordeLeitura('La-', confianca: 0.9, posicao: 0.5),
        ],
      ),
      leitura(
        RegiaoFicha.colunaDireita,
        comErros
            ? [
                'Sol e lua o louvem',
                'Estrelas de luz o louvem',
                ...direita.skip(2).map((v) => v.replaceAll('louvem', 'louvem')),
              ]
            : direita,
        confianca: comErros ? 0.8 : 0.92,
        aproximacao: true,
        acordes: const [
          AcordeLeitura('Do', confianca: 0.9, posicao: 0),
          AcordeLeitura('Si7', confianca: 0.88, posicao: 0.6),
        ],
      ),
    ];

    test('uma rodada com erros não monta; três rodadas convergem', () {
      final primeira = rodada(comErros: true);
      final planoInicial = planejarDeLeituras(primeira);
      expect(planoInicial.podeMontar, isFalse);
      expect(planoInicial.proximaRegiao, RegiaoFicha.cabecalho);
      expect(planoInicial.regioesClaras, isEmpty);

      final todas = [
        ...primeira,
        ...rodada(comErros: false),
        ...rodada(comErros: false),
      ];
      final plano = planejarDeLeituras(todas);
      expect(plano.podeMontar, isTrue, reason: plano.mensagem);
      expect(plano.proximaRegiao, isNull);
      expect(plano.regioesRepassar, isEmpty);
      expect(plano.regioesClaras, hasLength(3));

      final fusoes = fundirLeituras(todas);
      // A votação corrigiu os tropeços da primeira leitura.
      expect(
        fusoes[RegiaoFicha.colunaEsquerda]!.linhas.first.texto,
        'Louvai o Senhor com alegria',
      );
      expect(
        fusoes[RegiaoFicha.colunaEsquerda]!.linhas[1].texto,
        'Cantai um cântico novo',
      );
      expect(fusoes[RegiaoFicha.colunaEsquerda]!.divergencias, isNotEmpty);

      final conferencia = conferirEstruturaFicha(fusoes);
      expect(conferencia.titulo, 'LOUVAI O SENHOR');
      expect(conferencia.referencia, 'Sl 148, 1-2');
      expect(conferencia.versosColunaEsquerda, 8);
      expect(conferencia.versosColunaDireita, 8);
      expect(conferencia.acordesPlausiveis, 4);
      expect(conferencia.estruturalmenteOk, isTrue);
    });
  });

  group('clareza com leitura realista do aparelho', () {
    // ML Kit sem confiança informada vira neutra (0,70) na
    // sessão; a ficha inteira e a aproximação divergem numa
    // minoria das linhas. Isso TEM de clarear: antes exigia
    // concordância quase perfeita e pedia repassar para sempre.
    test('confiança neutra e 80% de concordância clareia', () {
      const versos = [
        'Rio calmo atravessa a planície verde',
        'Pedra firme sustenta a ponte antiga',
        'Vento leve balança as folhas do quintal',
        'Barco pequeno cruza o lago tranquilo',
        'Trilha estreita sobe a colina alta',
        'Fonte clara corre entre as pedras',
        'Campo aberto recebe a chuva mansa',
        'Estrada longa corta o vale seco',
        'Torre alta vigia a praça central',
        'Janela aberta mostra o jardim florido',
      ];
      final aproximacao = [...versos];
      aproximacao[3] = 'Barco pequeno cruza o lago tranqüilo';
      aproximacao[7] = 'Estrada longa corta o vale secco';
      final resultado = avaliarClarezaRegiao(RegiaoFicha.colunaEsquerda, [
        leitura(
          RegiaoFicha.colunaEsquerda,
          versos,
          confianca: 0.70,
          nitidez: 0.7,
          yInicio: 0.16,
          yPasso: 0.08,
        ),
        leitura(
          RegiaoFicha.colunaEsquerda,
          aproximacao,
          confianca: 0.70,
          nitidez: 0.7,
          yInicio: 0.16,
          yPasso: 0.08,
          aproximacao: true,
        ),
      ], linhasEsperadas: 10);
      expect(resultado.estado, EstadoClareza.clara, reason: resultado.motivo);
    });

    test('cabeçalho legítimo com página e título duplicado clareia', () {
      // Título + referência + título vermelho agrupado + página:
      // 4 linhas fundidas para 2 esperadas. A regra antiga de
      // excesso contava todas e o título nunca clareava.
      const cabecalho = [
        'CANTO SINTÉTICO',
        'Mateus 1, 18ss',
        'CANTO SINTETICO',
        '23',
      ];
      final resultado = avaliarClarezaRegiao(RegiaoFicha.cabecalho, [
        leitura(
          RegiaoFicha.cabecalho,
          cabecalho,
          confianca: 0.70,
          nitidez: 0.7,
          yInicio: 0.04,
          yPasso: 0.035,
        ),
        leitura(
          RegiaoFicha.cabecalho,
          cabecalho,
          confianca: 0.70,
          nitidez: 0.7,
          yInicio: 0.04,
          yPasso: 0.035,
          aproximacao: true,
        ),
      ], linhasEsperadas: 2);
      expect(resultado.estado, EstadoClareza.clara, reason: resultado.motivo);
    });

    test('linha e nota só da aproximação não são descartadas', () {
      final fusao = fundirLeiturasRegiao(RegiaoFicha.colunaDireita, [
        leitura(RegiaoFicha.colunaDireita, [
          'Verso um da coluna direita',
          'Verso dois da coluna direita',
        ], confianca: 0.70),
        leitura(
          RegiaoFicha.colunaDireita,
          [
            'Verso um da coluna direita',
            'Verso dois da coluna direita',
            'Verso três que só o perto leu',
          ],
          confianca: 0.70,
          acordes: [
            AcordeLeitura(
              'Mi-',
              confianca: 0.70,
              caixa: CaixaNormalizada.deCentro(centroX: 0.7, centroY: 0.4),
            ),
          ],
          aproximacao: true,
        ),
      ]);
      expect(
        fusao.linhas.map((l) => l.texto),
        contains('Verso três que só o perto leu'),
      );
      expect(fusao.acordes.map((a) => a.texto), contains('Mi-'));
    });
  });
}
